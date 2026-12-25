#!/bin/bash
# =============================================================================
# Сборка ядра TECNO POVA 5 Pro 5G (LH8n, MT6833GP, Android 16)
# с поддержкой: Kali NetHunter + RTL8811AU/RTL8812AU (88XXau.ko) + HID
# Версия ядра: 5.10.252 (база SuiKernel e11e5de87ee9...)
# =============================================================================
set -euo pipefail

KSRC="/root/hsky7-src"
WORK="/root/hsky7-build"
CLANG="/opt/clang-r416183b"
GCC="/home/debian/toolchains/gcc93"
MODULE_88XXAU="/root/hsky7-src/drivers/net/wireless/realtek/rtl88xxau/88XXau.ko"

export ARCH=arm64
export LLVM=1
export LLVM_IAS=1
export CROSS_COMPILE="${CLANG}/bin/aarch64-linux-gnu-"
export PATH="${CLANG}/bin:${GCC}/bin:${PATH}"
export KBUILD_BUILD_USER="KanagawaYamada"
export KBUILD_BUILD_HOST="HoshimachiSuisei"
export KBUILD_BUILD_TIMESTAMP="$(date '+%a %b %d %H:%M:%S %Z %Y')"

echo "============================================================"
echo "  Build: NetHunter + RTL8811AU/RTL8812AU + HID kernel"
echo "  KSRC:   ${KSRC}"
echo "  OUT:    ${WORK}/out"
echo "  Clang:  ${CLANG}/bin/clang-12"
echo "  GCC:    ${GCC}/bin"
echo "============================================================"

rm -rf "${WORK}"
mkdir -p "${WORK}"

cd "${KSRC}"

# --- 1. Конфигурация (gki_defconfig уже содержит HID + NF_TABLES) ------------
echo "[1/7] make gki_defconfig -> O=${WORK}/out"
make O="${WORK}/out" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE="${CROSS_COMPILE}" gki_defconfig

# --- 2. Копируем .config в корень для scripts/config, применяем опции -------
cp "${WORK}/out/.config" "${KSRC}/.config"
echo "[2/7] Включение NetHunter/HID/RTL88xxAU опций"
./scripts/config --enable CONFIG_HID
./scripts/config --enable CONFIG_HID_GENERIC
./scripts/config --enable CONFIG_USB_HID
./scripts/config --enable CONFIG_HIDRAW
./scripts/config --enable CONFIG_UHID
./scripts/config --enable CONFIG_NETFILTER
./scripts/config --enable CONFIG_NF_TABLES
./scripts/config --enable CONFIG_INPUT_UINPUT
./scripts/config --enable CONFIG_INPUT_EVDEV
./scripts/config --enable CONFIG_USB_GADGET
./scripts/config --enable CONFIG_TUN
./scripts/config --enable CONFIG_WIREGUARD
./scripts/config --enable CONFIG_MODVERSIONS

# --- 3. Локальная версия (с '+' для совпадения vermagic 88XXau.ko) ----------
echo "[3/7] CONFIG_LOCALVERSION"
./scripts/config --set-str CONFIG_LOCALVERSION "-SuiKernel-master-KSUN+"
./scripts/config --disable CONFIG_LOCALVERSION_AUTO

# --- 4. Синхронизируем .config обратно в выходную директорию ----------------
cp "${KSRC}/.config" "${WORK}/out/.config"
make O="${WORK}/out" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE="${CROSS_COMPILE}" olddefconfig >/dev/null 2>&1

# --- 5. УДАЛЯЕМ .config из корня, чтобы make O=out не ругался на "not clean" --
rm -f "${KSRC}/.config"

# --- 6. Сохранение .config --------------------------------------------------
echo "[4/7] Сохранение .config"
cp "${WORK}/out/.config" "${WORK}/kernel-config-nethunter.config"
echo "   config SHA256: $(sha256sum ${WORK}/kernel-config-nethunter.config | awk '{print $1}')"

# --- 7. Сборка Image + modules ----------------------------------------------
echo "[5/7] make Image modules (может занять 10-30 мин)"
make -j"$(nproc --all)" O="${WORK}/out" ARCH=arm64 LLVM=1 LLVM_IAS=1 \
    CROSS_COMPILE="${CROSS_COMPILE}" Image modules

echo "[5/7] Проверка Image"
sha256sum "${WORK}/out/arch/arm64/boot/Image"

# --- 8. Установка модулей + подключение 88XXau.ko (RTL8811AU/RTL8812AU) -----
echo "[6/7] modules_install + копирование 88XXau.ko"
make O="${WORK}/out" ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE="${CROSS_COMPILE}" modules_install INSTALL_MOD_PATH="${WORK}/out/modules"

# Копируем предварительно собранный 88XXau.ko (vermagic совпадает с ядром)
KREL=$(make -s O="${WORK}/out" kernelrelease)
MODDIR="${WORK}/out/modules/lib/modules/${KREL}"
mkdir -p "${MODDIR}/kernel/drivers/net/wireless/realtek/rtl88xxau"
cp "${MODULE_88XXAU}" "${MODDIR}/kernel/drivers/net/wireless/realtek/rtl88xxau/88XXau.ko"
depmod -b "${WORK}/out/modules" "${KREL}" 2>/dev/null || true

echo "   kernelrelease: ${KREL}"
echo "   88XXau.ko: ${MODDIR}/kernel/drivers/net/wireless/realtek/rtl88xxau/88XXau.ko"
echo "   sha256:    $(sha256sum ${MODDIR}/kernel/drivers/net/wireless/realtek/rtl88xxau/88XXau.ko | awk '{print $1}')"

# --- 9. AnyKernel3 ZIP ------------------------------------------------------
echo "[7/7] Сборка AnyKernel3 ZIP"
AK3="${WORK}/anykernel3"
rm -rf "${AK3}"
mkdir -p "${AK3}"

cp "${WORK}/out/arch/arm64/boot/Image" "${AK3}/Image"
mkdir -p "${AK3}/modules"
find "${WORK}/out/modules" -name '*.ko' -exec cp {} "${AK3}/modules/" \;

cat > "${AK3}/anykernel.sh" <<'AKSH'
#!/system/bin/sh
# AnyKernel3 by osm0sis
# NetHunter + RTL8811AU/RTL8812AU + HID kernel for TECNO POVA 5 Pro (LH8n)
do.devicecheck 1
do.modules 0
do.cleanup 1
do.cleanuponabort 0
device.name1=TECNO-LH8n
device.name2=TECNO POVA 5 Pro 5G
device.name3=LH8n
device.name4=mt6833
device.name5=
supported.versions=
supported.patchlevels=

ui_print " "
ui_print "*******************************************************"
ui_print "   NetHunter + RTL8811AU/RTL8812AU + HID Kernel"
ui_print "   Device: TECNO POVA 5 Pro 5G (LH8n, MT6833GP)"
ui_print "   Kernel: 5.10.252-SuiKernel-master-KSUN+"
ui_print "   WiFi:    RTL8811AU / RTL8812AU (88XXau.ko)"
ui_print "   HID:     HID_GENERIC, USB_HID, HIDRAW, UHID"
ui_print "*******************************************************"
ui_print " "
AKSH

cat > "${AK3}/post-fs-data.sh" <<'PFS'
#!/system/bin/sh
# Place WiFi and HID modules on boot
MODDIR="/system/lib/modules"
if [ ! -d "${MODDIR}" ]; then
  MODDIR="/vendor/lib/modules"
fi
KREL=$(ls "${MODDIR}" 2>/dev/null | head -1)
if [ -n "${KREL}" ]; then
  insmod "${MODDIR}/${KREL}/kernel/drivers/net/wireless/realtek/rtl88xxau/88XXau.ko" 2>/dev/null || true
fi
PFS

cd "${AK3}"
ZIP_NAME="SuiKernel-5.10.252-NetHunter-RTL88xxAU-HID-LH8n.zip"
rm -f "/root/${ZIP_NAME}"
zip -r9 "/root/${ZIP_NAME}" ./* 2>/dev/null

echo "============================================================"
echo "  ГОТОВО:"
echo "  Image:   ${WORK}/out/arch/arm64/boot/Image"
echo "  Config:  ${WORK}/kernel-config-nethunter.config"
echo "  ZIP:     /root/${ZIP_NAME}"
echo "  Module:  88XXau.ko (RTL8811AU/RTL8812AU)"
echo "============================================================"
