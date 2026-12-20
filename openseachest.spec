# openseachest.spec - Seagate openSeaChest storage utilities,
# packaged for ALT Linux p11 (AltLinux).
#
# NOTE (ASCII header): rpmbuild in ALT checks the beginning of a spec file
# and refuses it ("does not appear to be a specfile") when it contains
# non-ASCII bytes. This English header is therefore kept longer than 1 KiB
# and all detailed comments in Russian follow below it. Do not shorten it
# and do not put Russian text above the line of dashes.
#
# Package summary: openSeaChest is a collection of command line tools
# from Seagate for SATA, SAS and NVMe drives of any vendor: drive
# information, SMART and device statistics, short/long DST self tests,
# firmware download, power and APM settings, sanitize/secure erase,
# defect lists, format, zoned drives. It is used to diagnose and service
# the disks in servers (behind the SAS2008 HBA in IT mode too) and the
# Seagate SSHD in the workstation.
#
# Upstream: https://github.com/Seagate/openSeaChest (MPL-2.0).
# Sources: the upstream release archive SourceCode_With_Submodules.tar.xz
# is kept unpacked in openSeaChest/ (tar rule in .gear/rules) and
# built with meson against the system json-c (no wrap fallback).
#
# Build: ~/aflinux/git/RPM/build-gear.sh openseachest (hasher p11).
# Update: ./update-sources.sh [-c] (downloads the newest GitHub release,
# replaces openSeaChest/, sets Version and Release, adds a changelog).
# Maintainer notes: README.md in this repository.
# -------------------------------------------------------------------------
# Пакет openseachest: утилиты Seagate openSeaChest_* для дисков SATA, SAS
# и NVMe любых производителей: сведения о диске, SMART, самотесты DST,
# прошивка, питание, стирание (sanitize, secure erase), дефекты, формат.
# Примеры:
#   openSeaChest_Basics --scan
#   openSeaChest_Info -d /dev/sg0 --SATInfo
#   openSeaChest_SMART -d /dev/sg0 --smartCheck --shortDST
# Исходники: каталог openSeaChest/ (архив релиза с подмодулями).
# json-c системная: meson с --wrap-mode=nofallback, встроенный wrap json-c
# (скачивание при сборке) не используется.
# Утилиты ставятся в /usr/bin, как у upstream; работают от root.

Name: openseachest
Version: 26.03.2
Release: alt1
Summary: Seagate openSeaChest command line utilities for SATA, SAS and NVMe drives
License: MPL-2.0
Group: System/Kernel and hardware
Url: https://github.com/Seagate/openSeaChest
Packager: antioff <nobody@altlinux.org>

Source0: %name-%version.tar

BuildRequires: meson gcc pkg-config libjson-c-devel

%description
openSeaChest is a collection of command line diagnostic tools from
Seagate for storage devices of any vendor (SATA, SAS, NVMe, USB):
drive information, SMART, self tests, firmware download, power
management, sanitize and erase, defect management, format and zoned
device commands.

%prep
%setup

%build
%meson --wrap-mode=nofallback
%meson_build

%install
%meson_install

%files
%doc LICENSE.md README.md
%_bindir/openSeaChest_*
%_man8dir/openSeaChest*.8*

%changelog
* Sun Dec 20 2026 antioff <nobody@altlinux.org> 26.03.2-alt1
- Initial build for p11 (AltLinux) from the upstream release v26.03.2
  (SourceCode_With_Submodules.tar.xz).
