<h1 align="center">
  <br>
  <img src="./icon.png" alt="Godot Notch" width=512>
  <br>
  Godot Notch
  <br>
</h1>

<h4 align="center">Godot plugin to use get safe insets/ notch on Android/iOS. Support Godot 3 & 4</a>.</h4>

<p align="center">
  <a href="https://github.com/kyoz/godot-notch/releases">
    <img src="https://img.shields.io/github/v/tag/kyoz/godot-notch?label=Version&style=flat-square">
  </a>
  <span>&nbsp</span>
  <a href="https://github.com/kyoz/godot-notch/actions">
    <img src="https://img.shields.io/github/actions/workflow/status/kyoz/godot-notch/release.yml?label=Build&style=flat-square&color=00ad06">
  </a>
  <span>&nbsp</span>
  <a href="https://github.com/kyoz/godot-notch/releases">
    <img src="https://img.shields.io/github/downloads/kyoz/godot-notch/total?style=flat-square&label=Downloads&color=de3f00">
  </a>
  <span>&nbsp</span>
  <img src="https://img.shields.io/github/stars/kyoz/godot-notch?style=flat-square&color=c99e00">
  <span>&nbsp</span>
  <img src="https://img.shields.io/github/license/kyoz/godot-notch?style=flat-square&color=fc7b03">
</p>

<p align="center">
  <a href="#about">About</a> •
  <a href="#installation">Installation</a> •
  <a href="#usage">Usage</a> •
  <a href="#api">API</a> •
  <a href="#contribute">Contribute</a> •
  <a href="https://github.com/kyoz/godot-notch/releases">Downloads</a> 
</p>

# About

This plugin help you easily get the safe insets (top, bottom, left, right), help you easily layout your ui or design your game...

Was build using automation scripts combine with CI/CD to help faster the release progress and well as release hotfix which save some of our times.

Support Godot 3 & 4.

# Installation

Download the plugin from [Releases](https://github.com/kyoz/godot-notch/releases). Choose the files that match your Godot version:

- `android-template-<godot version>.zip` for Android
- `ios-template-<godot version>.zip` for iOS

Then follow the guide for your version: [Godot 4.2+](#godot-42) or [Godot 3.x, 4.0, 4.1](#godot-3x-40-41).

## Godot 4.2+

### Android

1. Extract the Android zip to the root folder of your project (where `project.godot` is).
2. Open `Project > Project Settings > Plugins` and enable `Notch`.
3. Open `Project > Install Android Build Template...` and install it, if you haven't yet.
4. Open `Project > Export...`, select your Android preset and enable `Use Gradle Build`.

> **Upgrading from an old version?** Remove `Notch.gdap` and `notch-release.aar` from `android/plugins` first, or the build can fail because of duplicate classes. Your code stays the same.

### iOS

1. Extract the iOS zip to `ios/plugins` in your project.
2. Open `Project > Export...`, select your iOS preset and enable `Notch` in the `Plugins` section.

### Autoload

1. Download [Notch.gd](./autoload/godot_4/Notch.gd) and put it in your project, for example `autoload/Notch.gd`.
2. Open `Project > Project Settings > Globals > Autoload` (or the `Autoload` tab on older versions) and add it with the name `Notch`.

Your project should look like this:

```
your_project/
├── addons/
│   └── notch/
│       ├── notch-release.aar
│       ├── notch_export_plugin.gd
│       └── plugin.cfg
├── autoload/
│   └── Notch.gd
├── ios/
│   └── plugins/
│       └── notch/
│           ├── notch.debug.a
│           ├── notch.gdip
│           └── notch.release.a
└── project.godot
```

Now go to [Usage](#usage).

## Godot 3.x, 4.0, 4.1

### Android

1. Install the Android build template, and enable the [custom/Gradle build](https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html) in your Android export preset.
2. Extract the Android zip to `android/plugins` in your project.
3. In your Android export preset, enable the `Notch` plugin.

### iOS

1. Extract the iOS zip to `ios/plugins` in your project.
2. Enable the `Notch` plugin in your iOS export preset.

### Autoload

Download the autoload file for [Godot 3](./autoload/godot_3/Notch.gd) or [Godot 4](./autoload/godot_4/Notch.gd), then add it to your project's Autoload list with the name `Notch`.

# Usage

Call `init()` once, before using the others:

```gdscript
func _ready() -> void:
	Notch.init()

	var insets: Dictionary = Notch.get_safe_insets()
	print(insets.top, insets.bottom, insets.left, insets.right)
```

Why do you have to call `init()`? From my experience when using many plugins, initializing all of them on `_ready()` is not a good idea, so you can choose when to do it (while showing a loading scene, for example). If you don't want to call it yourself, rename `init()` to `_ready()` in the autoload file.

For more detail, see [examples](./example/).

# API

## Methods

```gdscript
Dictionary get_safe_insets() # Get safe inset {top, bottom, left, right}
```

_Note_: The values are in pixels on Android, and in points on iOS (multiply them by `DisplayServer.screen_get_scale()` on Godot 4 to get pixels).

## Signals

These are emitted by the plugin itself, you can connect to them with `Notch.notch` after calling `init()`.

```gdscript
signal screen_orientation_changed(orientation: String) # "Portrait", "Landscape", "Reverse Portrait" or "Reverse Landscape"
```

_Note_: It's emitted one time for each rotation. Some devices update the safe insets a moment after that, so call `get_safe_insets()` again after a short delay.

# Contribute

I want to help contribute to Godot community so i create these plugins. I've prepared almost everything to help the development and release progress faster and easier.

Only one command and you'll build, release this plugin. Read [DEVELOP.md](./DEVELOP.md) for more information.

If you found bug of the plugin, please open issues.

If you have time to fix bugs or improve the plugins. Please open PR, it's always welcome.

# License

MIT © [Kyoz](mailto:banminkyoz@gmail.com)