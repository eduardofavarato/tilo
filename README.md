# Tilo

Menu bar window manager for macOS, a smaller take on [Rectangle](https://github.com/rxhanson/Rectangle). Swift 6, no dependencies, universal binary, macOS 13+.

- 22 actions: halves, thirds, fourths, maximize, almost maximize, next/previous display
- Global shortcuts, recorded in Settings
- Double-click a title bar to maximize/restore
- Keeps windows maximized when they change displays
- Launch on login

On portrait displays, center half, thirds and fourths become rows.

## Build

Requires Xcode.

```sh
./scripts/create-certificate.sh   # once per Mac
./scripts/build.sh
cp -R build/Tilo.app /Applications/
```

The first script creates a self-signed identity in the login keychain. Unlike an ad-hoc signature, it stays the same across builds, so macOS keeps the Accessibility permission. If macOS asks to let `codesign` use the key, choose Always Allow. Set `TILO_SIGNING_IDENTITY` to sign with another identity.

On first launch, grant Accessibility permission when Settings asks for it.

## Default shortcuts

| Action | Shortcut |
| --- | --- |
| Maximize | ⇧⌘↑ |
| Almost Maximize | ⌃⌥⌘↑ |
| Next Display | ⌃⌥⌘] |
| Previous Display | ⌃⌥⌘[ |

Quit Rectangle first: both apps would react to the same shortcuts.

## Development

- `Sources/TiloCore`: placement math, display navigation and shortcut storage, with no UI
- `Sources/Tilo`: Accessibility, hot keys, menu and settings

```sh
swift test
```

## License

[MIT](LICENSE)
