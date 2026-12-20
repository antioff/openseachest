# openseachest: gear-репозиторий для AltLinux (p11)

Пакет `openseachest`: утилиты Seagate `openSeaChest_*` для дисков SATA,
SAS и NVMe любых производителей (сведения, SMART, самотесты DST,
прошивка, питание, стирание sanitize и secure erase, дефекты, формат,
ZBD). Подходят для дисков за SAS2008 в IT-режиме и для Seagate SSHD.

Примеры:

```bash
openSeaChest_Basics --scan
openSeaChest_Info -d /dev/sg0 --SATInfo
openSeaChest_SMART -d /dev/sg0 --smartCheck --shortDST
openSeaChest_Firmware -d /dev/sg0 --downloadFW файл.bin
```

Upstream: https://github.com/Seagate/openSeaChest, лицензия MPL-2.0.
Зеркало на GitHub: `antioff/openseachest` (публичный).

## Что в репозитории

| Путь | Что это |
|---|---|
| `openseachest.spec` | spec, подробности в комментариях |
| `openSeaChest/` | исходники как есть из `SourceCode_With_Submodules.tar.xz` релиза (вместе с подмодулями) |
| `SOURCES` | SHA256 архива, из которого распакован `openSeaChest/` |
| `update-sources.sh` | обновление до нового релиза |
| `.gear/rules` | `tar: openSeaChest`: каталог в `openseachest-<версия>.tar` |

Подмодули (opensea-common, opensea-transport, opensea-operations,
opensea-jsonformat, wingetopt) gear из git upstream не достать, поэтому
взят архив релиза, где они уже внутри.

## Сборка и выкладка

```bash
~/aflinux/git/RPM/build-gear.sh openseachest
```

Собирает закоммиченное состояние в hasher `~/hasher_p11`, кладёт rpm в
`~/aflinux/repo/x86_64/RPMS.aflinux`, src.rpm в `~/aflinux/repo/srpm`,
пересобирает индексы и пушит на GitHub.

## Обновление

```bash
cd ~/aflinux/git/RPM/openseachest
./update-sources.sh        # скачать новый релиз, заменить openSeaChest/, spec
./update-sources.sh -c     # то же, коммит, тег и сборка с выкладкой
```

Скрипт берёт последний релиз через API GitHub, скачивает
`SourceCode_With_Submodules.tar.xz`, сверяет SHA256 с полем `digest`
GitHub, пишет её в `SOURCES`, заменяет `openSeaChest/`, ставит
`Version`, `Release: alt1` и запись changelog.

Вручную: скачать архив со страницы релиза, `rm -rf openSeaChest`,
распаковать и переименовать `openSeaChest-vX.Y.Z` в `openSeaChest`,
`sha256sum` в `SOURCES`, в spec `Version`, `Release: alt1`,
`add_changelog -e "- New version X.Y.Z." openseachest.spec`,
`git add -A && git commit && gear-create-tag`, сборка.

Правка только spec при той же версии: `Release` +1, `add_changelog`,
коммит, `gear-create-tag`, сборка.

## Что встроено и почему

- json-c: системная (`libjson-c-devel` p11). meson запускается с
  `--wrap-mode=nofallback`, встроенный wrap json-c не используется.
- opensea-common, opensea-transport, opensea-operations,
  opensea-jsonformat: библиотеки самого Seagate, отдельно нигде не
  выпускаются (в p11 их нет), собираются статически внутрь утилит.
- wingetopt: только для Windows, под Linux не собирается.

Проверять при каждом обновлении: не появились ли новые wrap-файлы в
`openSeaChest/subprojects/` и нет ли их библиотек в p11.
