<p align="center">
  <img src="assets/banner.svg" alt="VALORANT FIX X banner" width="100%" />
</p>

<p align="center">
  <a href="../../releases"><img alt="Download" src="https://img.shields.io/badge/Download-Latest%20Release-ff4655?style=for-the-badge"></a>
  <img alt="Windows" src="https://img.shields.io/badge/Windows-10%2F11%20x64-253140?style=for-the-badge">
  <img alt="License" src="https://img.shields.io/badge/License-MIT-253140?style=for-the-badge">
  <img alt="Languages" src="https://img.shields.io/badge/Languages-EN%20%2F%20IT-ff4655?style=for-the-badge">
</p>

<p align="center">
  <strong>Free portable repair utility for a specific VALORANT launch issue.</strong><br/>
  Independent project by <strong>DJ RUSSO</strong>, not affiliated with Riot Games.
</p>

---

## Overview

**VALORANT FIX X** automates the specific registry correction provided by Riot support for systems affected by the `DevOverrideEnable` issue.

It does **not** bypass Vanguard, does **not** patch game files, and does **not** disable anti-cheat protections.

### What it does

- Detects the `DevOverrideEnable` registry value
- Creates it if missing
- Sets it to `DWORD 0` when needed
- Creates a backup before changes
- Offers restore support
- Generates a simple diagnostics report
- Lets you launch Riot Client as administrator
- Supports **English** and **Italiano**

---

## Why this tool exists

Some users keep encountering the same VALORANT startup issue, and the official fix is often buried in support instructions. This utility makes that repair faster, clearer, and easier to repeat.

---

## Safety

This tool only automates the registry correction documented by Riot support:

`HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\DevOverrideEnable = 0`

### It does **not**:

- modify VALORANT game files
- disable Riot Vanguard
- inject anything into the game
- bypass anti-cheat systems
- install background services
- send telemetry

---

## Validation status

- The original BAT fix resolved the issue on one real Windows PC
- The graphical launcher **v1.0.1** was tested and confirmed to open correctly
- Broader compatibility testing has **not** been completed yet

---

## Download

Go to the **[Releases](../../releases)** page and download the latest portable EXE.

---

## English

### How to use

1. Run **VALORANT FIX X** as administrator
2. Let the app analyze your system
3. If needed, click **Repair and verify**
4. Restart Windows when requested
5. Launch Riot Client as administrator
6. Start VALORANT

### Notes

- Backups and restart markers are stored in **LocalAppData**
- Diagnostics are read-only
- The executable is currently **unsigned**

---

## Italiano

### Come si usa

1. Avvia **VALORANT FIX X** come amministratore
2. Lascia che il programma analizzi il sistema
3. Se necessario, clicca **Ripara e verifica**
4. Riavvia Windows quando richiesto
5. Avvia Riot Client come amministratore
6. Avvia VALORANT

### Note

- I backup e i marker di riavvio vengono salvati in **LocalAppData**
- La diagnostica è in sola lettura
- L'eseguibile al momento **non è firmato digitalmente**

---

## Disclaimer

This project is an **independent community utility**.
VALORANT and Riot Vanguard are trademarks of Riot Games, Inc.

