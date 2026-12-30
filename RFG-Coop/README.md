# RFG Co-op for Red Faction Guerrilla Re-Mars-tered

Close the game and back up your save. Download the [co-op DLL](https://raw.githubusercontent.com/amooose/misc-files-random/main/RFG-Coop/dinput8.dll) and [Windows updater](https://raw.githubusercontent.com/amooose/misc-files-random/main/RFG-Coop/Update-Coop.bat). If the browser displays the script, save it as `Update-Coop.bat` with no `.txt` extension.

Put both files beside `rfg.exe`. Back up any other mod already using `dinput8.dll` before installing. See [JOIN.txt](JOIN.txt) for guest setup. The host uses `-coop host -coopport 27015 -coopname Host` in Steam launch options. Default port is UDP 27015.

## Update

Close the game and double-click `Update-Coop.bat` on each PC. The updater trusts the DLL published to this folder on the main branch. It checks the GitHub file ID, downloads only if the DLL differs and keeps the previous DLL as `dinput8.dll.rfgcoop.bak`. It leaves settings and saves alone. It does not start the game or run in the background.

From a command prompt in the game folder, use `Update-Coop.bat --check` to compare without installing, or `Update-Coop.bat --restore` to swap back to the previous copy. Add `--quiet` as the last argument to skip the final keypress.

The mod includes [MinHook](MinHook-LICENSE.txt).
