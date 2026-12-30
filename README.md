# Linux Kernel 5.10 (SuiKernel / KernelSU-Next) - TECNO POVA 5 Pro 5G (LH8n, MT6833)

<p align="center">
  <img
    src="./IMG_20261230_155226_713.jpg"
    alt="SuiKernel — Android 12, Linux 5.10, Kali NetHunter and KernelSU Next"
    width="100%"
  >
</p>

Kernel source for **TECNO POVA 5 Pro 5G** (`LH8n`, MediaTek `MT6833GP`, Android 12 vendor base), based on the 5.10 SuiKernel/ZoyaKernel lineage with **KernelSU-Next** and NetHunter-oriented fixes.

This repository is published to comply with **GPL-2.0** source availability requirements for distributed kernel binaries.

## Device / build target

- Device: TECNO POVA 5 Pro 5G (LH8n)
- SoC: MediaTek MT6833GP
- Kernel: Linux 5.10.252 (`5.10.252-SuiKernel-master-KSUN+`)
- KernelSU: KernelSU-Next (integrated in tree)
- Boot slot: A/B (`boot_a` / `boot_b`)

## What's included / changes in this tree

- **RTL8812AU/RTL8821AU (88XXau) CFI/tasklet fix** for Linux 5.10 tasklet API + Clang CFI kernels:
  - `drivers/net/wireless/rtl8821au/hal/rtl8812a/usb/usb_ops_linux.c`
  - `drivers/net/wireless/rtl8821au/hal/rtl8814a/usb/usb_ops_linux.c`
  - `drivers/net/wireless/rtl8821au/include/rtl8812a_xmit.h`
  - `drivers/net/wireless/rtl8821au/include/rtl8814a_xmit.h`
  - Fixes `__cfi_check_fail` panic in `rtl8812au_xmit_tasklet` during scan/TX on CFI-enabled builds.
- **88XXau cfg80211 ioctl compatibility adjustment** for vendor cfg80211 stack (LH8n/MT6833):
  - `drivers/net/wireless/rtl8821au/os_dep/linux/ioctl_cfg80211.c`
- NetHunter-oriented kernel config/features used in build (HID gadget configfs, USB gadget, Wi-Fi cfg80211/mac80211, etc.).

## Base / upstream sources & credits

- Linux kernel: https://www.kernel.org/ (GPL-2.0)
- Base kernel tree / lineage used for this build: https://github.com/LoggingNewMemory/ZoyaKernel-android12-5.10 (origin used by this source tree)
- KernelSU-Next: https://github.com/KernelSU-Next/KernelSU-Next
- RTL8812AU/88XXau driver lineage (upstream project reference): https://github.com/aircrack-ng/rtl8812au
- MediaTek/vendor kernel/platform code and firmware blobs remain property of their respective owners; see file headers and upstream notices.

If you are an upstream author and need attribution/license text adjusted, please open an issue.

## License

The Linux kernel is licensed under **GPL-2.0**. See [`COPYING`](./COPYING) and SPDX identifiers in source files.

All modifications in this repository are published under GPL-2.0 (or the original license of the modified file, where applicable).

## Disclaimer

Flashing custom kernels/boot images can brick devices or cause data loss. Use at your own risk. Verify AVB/bootloader state and keep a working backup boot image before flashing.
