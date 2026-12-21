# Tick

A tiny floating clock for macOS that stays on top of your apps.

![Tick at six times of day](preview.png)

- The icon and colours follow the time of day: sunrise, day, sunset, night.
- The glowing line fills up as the hour passes.
- No Dock icon, no network access, no permissions needed.

Needs an Apple silicon Mac with macOS 14 or newer.

## Install

1. Download `Tick.zip` from the [latest release](https://github.com/Nabwinsaud/tick/releases/latest)
   and unzip it.
2. Move `Tick.app` to Applications and open it.
3. The app is not notarized by Apple, so macOS blocks it the first time. Go to
   System Settings > Privacy & Security and click **Open Anyway**.

Or build it yourself with the Xcode command line tools. This installs it in `~/Applications`:

```sh
git clone https://github.com/Nabwinsaud/tick.git
cd tick
./build.sh
```

## Use

| Action | Result |
| --- | --- |
| Drag | Move the clock. It remembers the place. |
| `ctrl-opt-T` | Show or hide it |
| Right-click | Size, seconds, start at login, quit |

## Code

`ClockView.swift` is the look and the options. `main.swift` is the window and the hotkey.

## License

[MIT](LICENSE)
