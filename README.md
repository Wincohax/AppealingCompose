<h1 align="center">
<img width="64" height="64" alt="image" src="https://github.com/user-attachments/assets/56e1ba24-b3f7-4560-8b04-1805e2268f2b" /></img>
<p style="text-align: center;">AppealingCompose</p>
</h1>

An implementation of the Compose Key (as seen in Wayland/X11) for macOS, built using the Input Method Kit (IMK).

Press the Compose key, type a short sequence, and get the character: `'` `e` → é, `-` `>` → →, `<` `3` → ♥, `o` `o` → °.

## Status

**1.0.0 is out.** Download the installer from the [latest release](https://github.com/Wincohax/AppealingCompose/releases/latest).

## Features

- **The full X11 Compose file**: every `<Multi_key>` sequence you can type on a Mac keyboard, including Unicode `<UXXXX>` keys (2,900+ sequences).
- **Instant feedback**: sequences are stored in a trie, so typing stops on the first key that can't lead anywhere.
- **Preedit text**: what you've typed so far is shown underlined at the cursor, like on X11/Wayland.
- **Cancel anytime** with Delete or Escape. ⌘ shortcuts cancel the sequence and go through to the app.
- **Press-and-hold accents** (à á â …) keep working while AppealingCompose is the active input source.
- **Custom combinations** made in the app, which take priority over the built-in ones.
- **XCompose import**: load your own `.XCompose` file (with `include "%L"` support).
- **Any Compose key**: Option, Command, Control, Caps Lock, § or any keycode.
- **Native settings window** with Liquid Glass, living in the menu bar and hidden from the Dock.
- **Pure C++ backend** to parse and search sequences.

## Demo

<img width="580" height="458" alt="composedemo" src="https://github.com/user-attachments/assets/2f7a02c7-a281-4bf7-9fe1-a7fad815f705" />

## Installation

Requires **macOS 26.2** or later, on Apple silicon or Intel.

1. Download **AppealingCompose-1.0.0.pkg** from the [releases page](https://github.com/Wincohax/AppealingCompose/releases/latest) and open it.
   The package isn't signed with a Developer ID yet, so macOS may say it can't verify the developer. Go to **System Settings → Privacy & Security** and click **Open Anyway**.
2. Open **System Settings → Keyboard → Text Input → Edit…**. If AppealingCompose isn't listed, click **+**, choose **English** and add **AppealingCompose**.
3. Switch to AppealingCompose from the input menu in the menu bar, or with the 🌐 Fn key.

If AppealingCompose doesn't show up in the list, log out and back in once.

## Usage

1. Press the Compose key (default: **Left Option**), then type a sequence, e.g. `'` `e` → é.
2. To change the Compose key, click the AppealingCompose icon in the menu bar → **Settings…** → **Compose Key**.
3. Add your own sequences under **Combinations**, or import an XCompose file under **XCompose File**.
4. Hold a letter like `a` to get its accents, then press `1`–`9` or click one.

## Building from Source

1. Open `AppealingCompose.xcodeproj` in Xcode.
2. Build and run the `AppealingCompose` scheme.

To build the installer:

```sh
Scripts/build_installer.sh
```

The package ends up in `build/installer/`. To sign and notarize it, set `DEVELOPER_ID_APP`, `DEVELOPER_ID_INSTALLER` and `NOTARY_PROFILE` first (see the comments at the top of the script).

`AppealingCompose/src/Composer/Headers/KeysymTable.hpp` is generated from X11's `keysymdef.h` with `Scripts/generate_keysyms.py`.

## Uninstalling

```sh
sudo Scripts/uninstall.sh
```

Or delete `/Library/Input Methods/AppealingCompose.app` and log out. Your custom combinations stay in `~/Library/Containers/Wincohax.inputmethod.AppealingCompose` until you delete that folder.

## Known Limitations

- X11 dead key sequences (like `<dead_acute>`) are skipped, since macOS keyboard layouts don't have those keys.
- Imported XCompose files are copied into the app, so edits to the original need a re-import. Includes other than `%L` may not be readable because of the sandbox.
- The installer isn't notarized yet.
- When the input method restarts, an app that was already using it may need you to click away and back into its window.

## Contributing

Contributions are welcome. Please open an issue or pull request for bugs, enhancements, or documentation updates.

## License

GPL‑3.0 – see the [LICENSE](LICENSE) file.

##

> [!NOTE]
>
> | [AI:W](http://0rwx.com) | AI:W "I prototyped this piece of Software by hand reading Apple Docs and Blog Posts, it was an amazing learning experience to keep pushing myself into systems programming, AI was used to make the Swift GUI and polish the final result for daily use." |
> | ----------------------- | ------------------------------------------------------------------------------------------------ |
