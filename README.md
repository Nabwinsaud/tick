# Tick

A tiny floating clock for macOS that stays on top of your apps.

![Tick at six times of day](preview.png)

- The icon and colours follow the time of day: sunrise, day, sunset, night.
- The glowing line fills up as the hour passes.
- Each new minute sends a light once around the edge.
- No Dock icon, no network access, no permissions needed.

Needs an Apple silicon Mac with macOS 14 or newer.

## Install

```sh
brew install --cask nabwinsaud/tap/tick
```

If Homebrew says the tap isn't trusted, run `brew trust nabwinsaud/tap` first.

Tick isn't notarized by Apple yet. The Homebrew install clears the download quarantine for you, so it
opens normally. If you download `Tick.zip` from [Releases](https://github.com/Nabwinsaud/tick/releases)
instead, macOS blocks the first launch: go to System Settings > Privacy & Security and click **Open Anyway**.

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
