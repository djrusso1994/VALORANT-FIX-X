<div align="center">
  <img src="assets/banner.svg" width="100%" alt="DJ RUSSO — VALORANT FIX X | Portable Repair Utility">

![Version](https://img.shields.io/badge/version-1.0.1-ff4655?style=for-the-badge) ![Windows](https://img.shields.io/badge/Windows-10%2F11%20x64-253140?style=for-the-badge) ![License](https://img.shields.io/badge/license-MIT-253140?style=for-the-badge) ![Languages](https://img.shields.io/badge/languages-EN%20%2F%20IT-ff4655?style=for-the-badge)

**Free portable repair utility / Strumento di riparazione portable gratuito**

[![Download / Scarica](https://img.shields.io/badge/DOWNLOAD-Latest%20Release-ff4655?style=for-the-badge&logo=github&logoColor=white)](https://github.com/djrusso1994/VALORANT-FIX-X/releases/latest)

[Releases](https://github.com/djrusso1994/VALORANT-FIX-X/releases) · [English](#english) · [Italiano](#italiano)

</div>

Independent, free repair utility. Not affiliated with Riot Games. This tool automates the specific registry procedure supplied by Riot support: set `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\DevOverrideEnable` to DWORD `0`, verify it, restart Windows, and launch the signed Riot Client as administrator. It does not modify Vanguard, disable security features, or alter game files. It does not fix every possible VALORANT launch error.

## English
1. Run the portable EXE and approve the Windows administrator prompt. The application automatically reads the targeted registry setting and shows Vanguard service status.
2. If the setting is already DWORD 0, no repair is needed. Otherwise select **Repair and verify** and confirm. Unexpected registry value types are not overwritten.
3. Save your work and restart Windows when prompted. Reopen the utility and choose **Launch Riot Client as administrator**, or launch it manually if signature validation or automatic detection fails. Press Play if necessary.
4. Optional: save a diagnostic TXT report. The **Restore** button restores only the targeted value from the latest tool-generated backup, after confirmation, and requires another restart. Restoring may bring the original problem back.

Backups and the restart marker are stored in `%LOCALAPPDATA%\DJ RUSSO\Valorant Fix X`. The tool is portable, but these safety files persist. If the boot time cannot be determined, it may ask whether you already restarted Windows. No telemetry or automatic downloads. The EXE is unsigned in this release. Do not ignore security warnings from untrusted downloads.

## Italiano
1. Avvia l'EXE portable e conferma la richiesta di amministratore. Il programma legge automaticamente il valore del registro e mostra lo stato dei servizi Vanguard.
2. Se il valore è già DWORD 0, non viene modificato. Altrimenti seleziona **Ripara e verifica** e conferma. I tipi di valore inattesi non vengono sovrascritti.
3. Salva il lavoro, riavvia Windows e riapri il programma. Seleziona **Avvia Riot Client come amministratore**, oppure avvialo manualmente se non viene rilevato o la firma non è verificabile. Premi Gioca se necessario.
4. Puoi salvare un report TXT e ripristinare il solo valore originale dall'ultimo backup creato dal tool. Il ripristino richiede conferma e riavvio e può far ricomparire il problema.

Backup e indicatore di riavvio: `%LOCALAPPDATA%\DJ RUSSO\Valorant Fix X`. Il programma non si installa, ma conserva questi file di sicurezza. Se non riesce a verificare l'ultimo avvio di Windows, può chiedere conferma del riavvio. Nessuna telemetria o download automatico. L’EXE non è firmato digitalmente.

## Build / Compilazione
The single EXE uses a Go Windows launcher with an embedded PowerShell 5.1/WPF interface (Windows built-in components). No .NET SDK or Go installation is needed to run it. To compile, use Go 1.22+ and `GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -H windowsgui" -o VALORANT_FIX_X_v1.0.1.exe .` in a POSIX shell, or the supplied GitHub Actions workflow on Windows. The workflow validates the PowerShell source, builds the executable and creates a checksum. The initial GitHub Release uses the exact v1.0.1 executable tested by the developer, with its SHA256 checksum. The build workflow is available for independent builds. The icon resource is included; to regenerate it, run `python tools/make_resource.py` from the repository root.

**Validation status / Stato dei test:** The original BAT resolved the launch issue on one Windows PC; the first graphical EXE opened successfully on that PC. The first icon-enabled build exceeded the Windows command-line limit. v1.0.1 streams the embedded UI to PowerShell over standard input instead. Cross-compilation succeeds, and the updated launcher was confirmed to open on Windows by the developer. The registry fix was previously verified on the same PC. No broad compatibility testing has been performed. This utility is not a universal fix.
