# RFG Co-op for Red Faction Guerrilla Re-Mars-tered

## Co-op 1.5.7 for friend testing

[Download the 1.5.7 guest package](https://github.com/amooose/misc-files-random/raw/main/RFG-Coop/RFG-Coop-Guest-1.5.7.zip) for the DLL, updater and guest instructions. If you already have the updater, run it on every PC before playing together. Back up your save before joining.

Version 1.5.7 improves how vehicles, NPCs and building damage sync when players regroup. It starts loading models on approach when space is available and reduces distant traffic updates. To test, drive 400–500 m away while a teammate damages a building, then return and compare the wreckage, vehicles and riders on both screens.

Version 1.5.6 addresses a guest spawn issue seen in Parker. If the game suddenly sends a guest back to their original loading spot after they joined the host, the mod can try once to place them beside the host again. This still needs in-game testing.

Version 1.5.5 adds shared passenger seat reservations and checks for passengers who appear stuck outside a vehicle. Press E near a teammate's car or truck to board at up to 22 mph (36 km/h). If a passenger looks stuck, slow down for a couple of seconds to allow a seat correction. These changes still need in-game testing.

The Handbook is temporarily disabled while teammates are connected because opening it could freeze the picture.

Version 1.5 adds Steam display names and teammate labels. Remove old `-coopname` options or use `-coopname Steam`. A custom name in `rfgcoop.ini` still works. Set `nameplates=0` under `[coop]` to hide labels locally.

This development build also changes dialogue timing, House Arrest acceptance and mission vehicle selection. A busy vehicle model can still require another variant. The latest changes for mission retries and vehicle reservations need more live testing.

## Install individual files

Close the game and back up your save. Download the [co-op DLL](https://raw.githubusercontent.com/amooose/misc-files-random/main/RFG-Coop/dinput8.dll) and [Windows updater](https://raw.githubusercontent.com/amooose/misc-files-random/main/RFG-Coop/Update-Coop.bat). If the browser displays the script, save it as `Update-Coop.bat` with no `.txt` extension.

Put both files beside `rfg.exe`. Back up any other mod already using `dinput8.dll` before installing. See [JOIN.txt](JOIN.txt) for guest setup. The host uses `-coop host -coopport 27015` in Steam launch options. Default port is UDP 27015.

## Update

Close the game and double-click `Update-Coop.bat` on each PC. The updater trusts the DLL published to this folder on the main branch. It checks the GitHub file ID, downloads only if the DLL differs and keeps the previous DLL as `dinput8.dll.rfgcoop.bak`. It leaves settings and saves alone. It does not start the game or run in the background.

From a command prompt in the game folder, use `Update-Coop.bat --check` to compare without installing, or `Update-Coop.bat --restore` to swap back to the previous copy. Add `--quiet` as the last argument to skip the final keypress.

The mod includes [MinHook](MinHook-LICENSE.txt).
