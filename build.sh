#!/bin/bash
# Roda dentro de um container debian:bookworm (ver .github/workflows/build.yml)
set -euo pipefail
cd "$(dirname "$0")"
WORK=$PWD
mkdir -p out
exec > >(tee out/build.log) 2>&1

echo "==> Instalando ferramentas de build"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y --no-install-recommends live-build debootstrap squashfs-tools xorriso \
  isolinux syslinux syslinux-common mtools dosfstools cpio rsync curl ca-certificates \
  gnupg xz-utils apt-utils procps kmod

echo "==> Conferindo quais pacotes existem no Debian 12 i386"
dpkg --add-architecture i386
echo "deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] http://deb.debian.org/debian bookworm contrib non-free non-free-firmware" \
  > /etc/apt/sources.list.d/extra.list
apt-get update -qq

filter_list() { # $1 = lista de entrada, saída no stdout
  while read -r p; do
    case "$p" in ''|\#*) continue ;; esac
    if apt-cache show "$p:i386" >/dev/null 2>&1; then echo "$p"
    else echo "AVISO: pacote '$p' não existe no bookworm i386 - ignorado" >&2; fi
  done < "$1"
}

BUILD=/build
rm -rf "$BUILD"; mkdir -p "$BUILD"; cd "$BUILD"

lb config \
  --distribution bookworm \
  --architectures i386 \
  --linux-flavours 686 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --apt-recommends false \
  --debian-installer none \
  --memtest none \
  --chroot-squashfs-compression-type gzip \
  --iso-volume "LEVEOS" \
  --iso-application "LeveOS" \
  --iso-publisher "LeveOS" \
  --image-name "leveos" \
  --bootappend-live "boot=live components nomodeset nosplash locales=pt_BR.UTF-8 keyboard-layouts=br timezone=America/Sao_Paulo"

echo "==> Copiando personalizações"
cp -a "$WORK/overlay/hooks" config/
cp -a "$WORK/overlay/includes.chroot" config/
chmod +x config/hooks/live/*.hook.chroot
mkdir -p config/package-lists
filter_list "$WORK/overlay/package-lists/leveos.list.chroot" > config/package-lists/leveos.list.chroot

# Instalador gráfico (Calamares): só entra se existir para i386
if [ "${INSTALLER:-1}" = "1" ]; then
  filter_list "$WORK/overlay/package-lists/installer.list" > /tmp/inst.list
  if [ "$(wc -l < /tmp/inst.list)" = "$(grep -vc '^#\|^$' "$WORK/overlay/package-lists/installer.list")" ]; then
    cp /tmp/inst.list config/package-lists/installer.list.chroot
    echo "==> Instalador Calamares incluído"
  else
    echo "AVISO: Calamares indisponível para i386 - ISO só terá o modo live"
  fi
fi

echo "==> Compilando a ISO (demora)"
lb build

echo "==> Copiando resultado"
cp -v ./*.iso "$WORK/out/"
cd "$WORK/out" && for f in *.iso; do sha256sum "$f" > "$f.sha256"; done
ls -lh "$WORK/out"
