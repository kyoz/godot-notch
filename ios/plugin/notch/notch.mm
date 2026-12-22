//
//  notch.mm (đổi từ .m sang .mm để sử dụng Objective-C++)
//  notch
//
//  Created by Kyoz on 30/08/2024.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

#ifdef VERSION_4_0
#include "core/object/class_db.h"
#else
#include "core/class_db.h"
#endif

#include "notch.h"

// "statusBarOrientation" always returns Unknown when the app is built with the
// iOS 27 SDK, so take the orientation from the window scene on iOS 13+
static UIInterfaceOrientation get_interface_orientation() {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    if (@available(iOS 13.0, *)) {
        UIInterfaceOrientation orientation = UIInterfaceOrientationUnknown;

        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) {
                continue;
            }

            orientation = ((UIWindowScene *)scene).interfaceOrientation;
            if (scene.activationState == UISceneActivationStateForegroundActive) {
                break;
            }
        }

        return orientation;
    }

    return [UIApplication sharedApplication].statusBarOrientation;
#pragma clang diagnostic pop
}

static NSString *get_orientation_string(UIInterfaceOrientation orientation) {
    switch (orientation) {
        case UIInterfaceOrientationPortrait:
            return @"Portrait";
        case UIInterfaceOrientationPortraitUpsideDown:
            return @"Reverse Portrait";
        // Same as Android: "Landscape" is when the top of the device is on the left
        case UIInterfaceOrientationLandscapeRight:
            return @"Landscape";
        case UIInterfaceOrientationLandscapeLeft:
            return @"Reverse Landscape";
        default:
            return @"Unknown";
    }
}

static UIWindow *find_window() {
    UIWindow *window = nil;

    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            // Other kinds of scene (CarPlay...) don't have windows
            if (![scene isKindOfClass:[UIWindowScene class]]) {
                continue;
            }

            UIWindow *sceneWindow = ((UIWindowScene *)scene).windows.firstObject;
            if (sceneWindow == nil) {
                continue;
            }

            window = sceneWindow;

            // Prefer the active scene. It may not be active yet when the game is starting.
            if (scene.activationState == UISceneActivationStateForegroundActive) {
                break;
            }
        }
    } else {
        window = [UIApplication sharedApplication].keyWindow;
    }

    return window;
}

static UIEdgeInsets get_window_insets() {
    if (@available(iOS 11.0, *)) {
        UIWindow *window = find_window();
        if (window != nil) {
            return window.safeAreaInsets;
        }
    }

    return UIEdgeInsetsZero;
}

// Observer for orientation changes
@interface NotchOrientationObserver : NSObject
@property (nonatomic, assign) UIInterfaceOrientation lastOrientation;
- (void)startObserving;
- (void)stopObserving;
@end

@implementation NotchOrientationObserver

- (void)startObserving {
    self.lastOrientation = get_interface_orientation();

    [[UIDevice currentDevice] beginGeneratingDeviceOrientationNotifications];

    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(orientationMayChange:) name:UIDeviceOrientationDidChangeNotification object:nil];
    [center addObserver:self selector:@selector(orientationMayChange:) name:UIApplicationDidBecomeActiveNotification object:nil];
}

- (void)stopObserving {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [[UIDevice currentDevice] endGeneratingDeviceOrientationNotifications];
}

// This is called when the device rotates, the UI rotates a moment later (or never,
// if the rotation is locked). So check it a few times, the signal is emitted only
// one time for each change. Games can use it for the gameplay, don't emit it twice.
- (void)orientationMayChange:(NSNotification *)notification {
    for (NSNumber *delay in @[@0.0, @0.3, @1.0]) {
        __weak NotchOrientationObserver *weakSelf = self;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay.doubleValue * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [weakSelf checkOrientation];
        });
    }
}

- (void)checkOrientation {
    UIInterfaceOrientation orientation = get_interface_orientation();
    if (orientation == UIInterfaceOrientationUnknown || orientation == self.lastOrientation) {
        return;
    }

    // The scene wasn't ready when the plugin started, it's not a change
    BOOL isFirstTime = self.lastOrientation == UIInterfaceOrientationUnknown;
    self.lastOrientation = orientation;

    if (isFirstTime) {
        return;
    }

    Notch *plugin = Notch::get_singleton();
    if (plugin) {
        plugin->on_orientation_changed(String([get_orientation_string(orientation) UTF8String]));
    }
}

@end

// Global observer instance
static NotchOrientationObserver *orientationObserver = nil;

Notch *Notch::instance = NULL;

Notch::Notch() {
    instance = this;
    NSLog(@"[NotchPlugin] Initialize notch");
    
    // Create and start orientation observer
    orientationObserver = [[NotchOrientationObserver alloc] init];
    [orientationObserver startObserving];
}

Notch::~Notch() {
    NSLog(@"[NotchPlugin] Deinitialize notch");
    
    // Stop and cleanup observer
    if (orientationObserver) {
        [orientationObserver stopObserving];
        orientationObserver = nil;
    }
    
    if (instance == this) {
        instance = NULL;
    }
}

Notch *Notch::get_singleton() {
    return instance;
}

void Notch::_bind_methods() {
    ClassDB::bind_method("get_safe_insets", &Notch::get_safe_insets);
    ClassDB::bind_method("get_current_orientation_string", &Notch::get_current_orientation_string);
    
    // Register signal
    ADD_SIGNAL(MethodInfo("screen_orientation_changed", PropertyInfo(Variant::STRING, "orientation")));
}

void Notch::on_orientation_changed(const String &orientation) {
    // Emit the signal to Godot
    emit_signal("screen_orientation_changed", orientation);
}

String Notch::get_current_orientation_string() {
    return String([get_orientation_string(get_interface_orientation()) UTF8String]);
}

Dictionary Notch::get_safe_insets() {
    UIEdgeInsets insets = get_window_insets();

    Dictionary result;
    result["top"] = (int)insets.top;
    result["bottom"] = (int)insets.bottom;
    result["left"] = (int)insets.left;
    result["right"] = (int)insets.right;

    return result;
}
