# Skyscope OpenCore AIO Tool (Gen-X)

![Skyscope GUI Mockup](https://github.com/skyscope-research/Skyscope-OpenCore-AIO-Tool/raw/main/skyscope_aio_gui_mockup.png)

## Overview
**Skyscope OpenCore AIO Tool** is an autonomous, self-healing, and enterprise-grade utility designed to simplify the creation of tailored OpenCore EFI configurations for macOS. Developed specifically for high-performance systems like the Intel B760/Alder Lake series, this tool provides a seamless, "one-click" experience for both novice and advanced users.

## Developer
**Miss Casey Jay Topojani**

## Key Features
- **Hardware Pulse Dashboard**: Real-time detection of CPU, GPU, and Audio subsystems.
- **Autonomous Build Engine**: Automatically fetches the latest OpenCore bits, essential kexts, and applies precise hardware quirks.
- **SSDT/ACPI Automation**: Generates system-specific power management and peripheral patches.
- **USB Mapping Intelligence**: Seamlessly maps ports for the B760 chipset and beyond.
- **Silent Boot Optimization**: Pre-configured for a premium, logo-only boot experience.

## Installation

### CLI Version (One-Liner)
Run this command in your terminal to install the Skyscope AIO Tool globally:
```bash
curl -sL https://raw.githubusercontent.com/skyscope-research/Skyscope-OpenCore-AIO-Tool/main/install.sh | bash
```

### GUI Version
1. Download the latest `Skyscope-OpenCore-AIO.dmg` from the [Releases](https://github.com/skyscope-research/Skyscope-OpenCore-AIO-Tool/releases) page.
2. Open the DMG and drag the tool to your Applications folder.

## Usage
Launch the tool and follow the on-screen instructions. For the CLI, simply run:
```bash
skyscope-aio
```

## Credits & Special Thanks
- **Olarila.com**: For the continuous support and community feedback.
- **Acidanthera**: For the OpenCore project and essential kexts.

---
*Dedicated to the Hackintosh community. For assistance, visit Olarila.com.*
