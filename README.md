# Pocket Heist

Tiny thieves. Big loot. Bigger trouble.

A landscape, single-player arcade heist in **Godot 4.8** (standard, not .NET). Start with two raccoons and $200. Swipe up valuables, keep the crew supplied, and decide when to leave. Extract with the Royal Diamond to unlock the Casino, where stopping a patrol drops a time-limited jackpot chip. There's no real-money play, online account or cloud save.

## Run it

Open `project.godot` in [Godot 4.8](https://godotengine.org/download/archive/) and press F5, or use `make playtest` for a **silent** desktop session. `make play` uses the player's normal audio settings. `make test` runs both heists and the input, save and progression checks headlessly.

The Makefile uses `build/engine/Godot.app/Contents/MacOS/Godot` if present, then `godot` on PATH. On a new checkout, install the same version's export templates in **Editor > Manage Export Templates**. To select a specific executable, set `GODOT`, e.g. `make ios GODOT=/Applications/Godot.app/Contents/MacOS/Godot`.

## On your iPhone or iPad

Use **Heist Lab** for testing. The app icon has a yellow PLAYTEST band. It has its own explicit bundle ID, iOS sandbox, and `user://playtest.save`. The other app uses `user://production.save`. There are no shared app groups, keychain groups or iCloud containers. The editor uses `user://editor.save`.

| Channel | Apple bundle ID | App Store Connect name / suggested SKU | Xcode project |
| --- | --- | --- | --- |
| Playtest | `com.callmegreg.pocketheist.playtest` | Pocket Heist Playtest / `PH-LAB-IOS` | `build/ios/playtest/PocketHeistLab.xcodeproj` |
| Production | `com.callmegreg.pocketheist` | Pocket Heist / `PH-IOS` | `build/ios/production/PocketHeist.xcodeproj` |

**Fastest device install, no App Store Connect record required:**

1. On a Mac with Xcode, Python 3 and the Godot templates, run `make ios` and `open build/ios/playtest/PocketHeistLab.xcodeproj`. `make ios-production` generates the independent production project. These commands generate projects, not signed IPAs, and never upload anything.
2. Select the **PocketHeistLab** target, **Signing & Capabilities**, automatic signing and your team. Check the `.playtest` suffix. If desired, set `APPLE_TEAM_ID` locally before export to apply the team automatically. The projects are regenerated on export; don't keep manual changes there.
3. Connect your iPhone or iPad, trust the Mac, enable [Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device) if prompted, choose the device as the destination and press Run. The minimum OS is 15.0. Use **Pause > Save & exit** between sessions. The game also checkpoints on backgrounding and during play.

**Apple account steps** (requires the Apple Developer Program for TestFlight):

1. Verify name and identifier availability with your Apple team. [Register explicit App IDs](https://developer.apple.com/help/account/identifiers/register-an-app-id) for the identities above in Certificates, Identifiers & Profiles. If the namespace is taken, change it consistently in `export_presets.cfg` and `tools/prepare_ios.py` before uploading. Never swap IDs on an existing installation.
2. In [App Store Connect > Apps](https://appstoreconnect.apple.com/apps), use **+ > New App** for each approved record, select iOS (also covers iPadOS), and use the corresponding bundle ID, distinct name and SKU. [Creating app records](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app) is a manual account action. Check [Apple's duplicate-app rule](https://developer.apple.com/app-store/review/guidelines/#spam) with Apple before creating a second record. Do not publish two public listings. If a second record isn't appropriate, keep Lab on Xcode device installs instead.
3. Archive **PocketHeistLab** for a generic iOS device and distribute as **TestFlight Internal Only**. Add your Apple account to an [internal testing group](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers). For each later upload, increase that preset's `application/version` (build number). Do not install a TestFlight build from the production record over your App Store app. A different version, icon, or TestFlight group alone does **not** provide isolation.

For Apple Silicon simulators, some templates advertise arm64 but only contain an x86_64 simulator library. The iOS targets check this and can merge a matching arm64 **simulator** library supplied as `GODOT_SIMULATOR_LIB`. From the matching Godot source tree, build it with `scons platform=ios target=template_release arch=arm64 simulator=yes metal=no vulkan=no opengl3=yes accesskit=no optimize=size disable_3d=yes debug_symbols=no`. Use `bin/libgodot.ios.template_release.arm64.simulator.a`; the physical-device library is never replaced.

## Play

| Action | Touch or mouse | Keyboard |
| --- | --- | --- |
| Collect | Tap or sweep loot; hovering works on desktop | |
| Supplies | Tap the floor, or Supply for the neediest thief | `1` |
| Recruit | Rookie or Recruit; duplicate hires cost more | `2` / `3`, then `1`–`6` in Recruit |
| Defend | Tap a guard, pop a bubble, or stall patrols with Smoke | `4` / Space for Smoke |
| Prize | Tap the centerpiece or Vault to inspect and buy locks | `5`, Enter |
| Extract | Extract, then confirm | `E`, Enter |
| Pause / go back | Pause or the close button | Esc |
| Choose gadget | Tap one of the three offers | `1`–`3` |

The blue meter under cash tracks your next gadget. Rank stars multiply a thief's income. At 80% suspicion the lockdown timer starts. Extract in time to bank 35% of unspent earnings, or lose the cash if the clock or your crew runs out. Spend Infamy in **Hideout > Helpers** and take up to three accomplices on the next job. The Handbook records discovered crew combinations.

## Other builds

| Target | Command | Output and release steps |
| --- | --- | --- |
| macOS | `make mac` | `build/mac/PocketHeist.zip`, universal and ad hoc signed for local use. For public distribution sign with Developer ID, enable hardened runtime, notarize and staple. |
| Steam desktop | `make steam` | `build/windows/PocketHeist.exe`, `build/linux/PocketHeist.x86_64` and the Mac archive. Keep each `.pck` next to its executable, preserve Linux execute permission, and unpack the Mac `.app`. Configure one [SteamPipe depot and launch option](https://partner.steamgames.com/doc/sdk/uploading) per OS in your own Steamworks app. No Steam account or SDK is required to run locally. |
| Android test | `make android` | `build/android/PocketHeistLab.apk`, separate package and debug signing. Set up JDK 17, Android SDK platform 36, build-tools 36.1.0, platform-tools, command-line tools and a debug keystore in Godot. |
| Google Play | `make android-production` | Install the matching Android build template in Godot, configure a private release keystore, increment `version/code` and export `build/android/PocketHeist.aab`. Keep signing keys and passwords outside Git. |
| Browser | `make web` | `python3 -m http.server 8361 --bind 127.0.0.1 --directory build/web` then open `http://127.0.0.1:8361/`. This local preview is single-threaded and always silent. |

For automated sessions **mute music and effects**: use `make playtest`, the web preview, or set `POCKET_HEIST_SILENT=1` in the launched process (for `simctl launch`, `SIMCTL_CHILD_POCKET_HEIST_SILENT=1`). Session mute does not change saved audio preferences or normal device builds.

## Source and assets

`game/heist.gd` is the simulation; `game/catalog.gd` holds balance and descriptions. `game/main.gd` owns input and navigation, `board.gd` and `interface.gd` render the game, and `profile.gd` stores local progress. All runtime assets are included. To re-render the original art, run `python3` on `tools/art/render.py`, `tools/art/city.py`, `tools/cast/render.py` or `tools/store/render.py` with Pillow and `rsvg-convert` installed. `tools/audio/render.py` synthesizes the score and effects with Python and FFmpeg.

See [LICENSE](LICENSE) for this repository's AGPL-3.0 terms. Godot is [MIT licensed](https://godotengine.org/license/). Lilita One and Nunito are bundled under the SIL Open Font License in `assets/fonts/`. Review applicable source-distribution and store requirements before a public release.