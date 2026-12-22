package vn.kyoz.godot.notch;

import android.app.Activity;
import android.content.Context;
import android.graphics.Insets;
import android.hardware.SensorManager;
import android.os.Build;
import android.util.Log;
import android.view.DisplayCutout;
import android.view.OrientationEventListener;
import android.view.Surface;
import android.view.WindowInsets;
import android.view.WindowManager;

import androidx.annotation.NonNull;

import org.godotengine.godot.Dictionary;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.HashSet;
import java.util.Set;

public class Notch extends GodotPlugin {
    private static final String TAG = "GodotNotch";
    private static final String ORIENTATION_CHANGED_SIGNAL = "screen_orientation_changed";

    private OrientationEventListener orientationListener;
    private int lastRotation = -1;

    public Notch(Godot godot) {
        super(godot);
        startRotationListener();
        Log.i(TAG, "GodotNotch Plugin Initialized Successfully.");
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "Notch";
    }

    @NonNull
    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();
        signals.add(new SignalInfo(ORIENTATION_CHANGED_SIGNAL, String.class));
        return signals;
    }

    @Override
    public void onMainResume() {
        super.onMainResume();

        if (orientationListener != null && orientationListener.canDetectOrientation()) {
            orientationListener.enable();
        }
    }

    // Don't keep the sensor running (and use the battery) while the game is in the background
    @Override
    public void onMainPause() {
        super.onMainPause();

        if (orientationListener != null) {
            orientationListener.disable();
        }
    }

    @Override
    public void onMainDestroy() {
        super.onMainDestroy();

        if (orientationListener != null) {
            orientationListener.disable();
            orientationListener = null;
        }
    }

    private void startRotationListener() {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }

        lastRotation = getRotation();

        orientationListener = new OrientationEventListener(activity.getApplicationContext(), SensorManager.SENSOR_DELAY_NORMAL) {
            @Override
            public void onOrientationChanged(int orientation) {
                int rotation = getRotation();

                if (rotation == -1 || rotation == lastRotation) {
                    return;
                }

                lastRotation = rotation;
                emitSignal(ORIENTATION_CHANGED_SIGNAL, getOrientationString(rotation));
            }
        };

        if (orientationListener.canDetectOrientation()) {
            orientationListener.enable();
        }
    }

    // Returns -1 if it's not available
    @SuppressWarnings("deprecation")
    private int getRotation() {
        Activity activity = getActivity();
        if (activity == null) {
            return -1;
        }

        WindowManager windowManager = (WindowManager) activity.getSystemService(Context.WINDOW_SERVICE);
        return windowManager != null ? windowManager.getDefaultDisplay().getRotation() : -1;
    }

    private static String getOrientationString(int rotation) {
        switch (rotation) {
            case Surface.ROTATION_0: return "Portrait";
            case Surface.ROTATION_90: return "Landscape";
            case Surface.ROTATION_180: return "Reverse Portrait";
            case Surface.ROTATION_270: return "Reverse Landscape";
            default: return "Unknown";
        }
    }

    @UsedByGodot
    public String get_current_orientation_string() {
        return getOrientationString(getRotation());
    }

    @UsedByGodot
    public Dictionary get_safe_insets() {
        int[] insets = getInsets();

        Dictionary result = new Dictionary();
        result.put("top", insets[0]);
        result.put("bottom", insets[1]);
        result.put("left", insets[2]);
        result.put("right", insets[3]);
        return result;
    }

    // Returns {top, bottom, left, right}
    private int[] getInsets() {
        // Display cutouts only exist on Android 9+
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
            return new int[4];
        }

        Activity activity = getActivity();
        WindowInsets insets = activity != null ? activity.getWindow().getDecorView().getRootWindowInsets() : null;
        if (insets == null) {
            return new int[4];
        }

        // WindowInsets.getInsets() was added in Android 11, it crashes on Android 10
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Insets cutout = insets.getInsets(WindowInsets.Type.displayCutout());
            return new int[]{cutout.top, cutout.bottom, cutout.left, cutout.right};
        }

        DisplayCutout cutout = insets.getDisplayCutout();
        if (cutout == null) {
            return new int[4];
        }

        return new int[]{cutout.getSafeInsetTop(), cutout.getSafeInsetBottom(),
                cutout.getSafeInsetLeft(), cutout.getSafeInsetRight()};
    }
}
