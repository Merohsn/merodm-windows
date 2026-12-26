# MeroDM for Windows

MeroDM is a Windows download manager: multi-connection downloads, a browser extension, video
downloads through yt-dlp, torrents, queues and a scheduler, in English and Arabic.

MeroDM is built on [Prism](https://github.com/FortoGraphy/prism-download-manager) by Jan
Sechovec and the Prism contributors, used under the MIT License. See [NOTICE](NOTICE). This
fork keeps Prism's source as its upstream, so fixes can be merged in.

## What is here

| | |
|---|---|
| Windows 10/11 x64 | `MeroDM_<version>_x64-setup.exe` (per user, no admin), `MeroDM_<version>_x64_en-US.msi` (all users), `MeroDM-<version>-windows-x64-portable.zip` |
| Browser extension | `extension/build/chromium` (Chrome, Edge, Brave, Opera, Vivaldi, Chromium) and `extension/build/firefox` |

The installers are not code-signed: Windows asks once with "More info → Run anyway".

## Build

```bash
npm ci --prefix app && npm ci --prefix extension
npm run build --prefix extension
node scripts/build-sidecar.mjs --target x86_64-pc-windows-msvc
cd app && npx tauri build --target x86_64-pc-windows-msvc --bundles nsis,msi
```

The portable zip: `./scripts/make-portable.ps1 -Target x86_64-pc-windows-msvc`.

GitHub Actions builds all three on `windows-latest` (`.github/workflows/mero-windows.yml`).

## Differences from Prism

- Name, icon, About and installer are MeroDM's.
- Interface in English and Arabic only.
- The in-app updater and the announcements feed are removed: this build never contacts Prism
  and can never update itself into it.
- The browser extension is the one shipped in the installer's `extension` folder; there is no
  store listing for this build.

## Licence

MIT. Prism's copyright notice and permission notice are kept in [LICENSE](LICENSE) and
[NOTICE](NOTICE).
