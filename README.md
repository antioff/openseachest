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

## Описание программы

### Что это и для чего

openSeaChest это набор утилит Seagate для обслуживания дисков SATA, SAS и NVMe
любых производителей. Заменяет сразу `hdparm`, `smartctl`, `sg_format` и
`nvme` в частых задачах.

| Утилита `openSeaChest_…` | Для чего |
|---|---|
| `Basics` | самое нужное в одной программе |
| `Info` | модель, серийный номер, скорость интерфейса, статистика |
| `SMART` | состояние, атрибуты, самотесты DST |
| `Logs` | журналы диска, FARM у Seagate |
| `GenericTests` | проверка поверхности чтением |
| `Defect` | списки дефектных секторов |
| `Firmware` | прошивка диска |
| `PowerControl` | режимы сна, EPC |
| `Configure` | кеш, упреждающее чтение и другие настройки |
| `Format` | размер сектора, форматирование SAS и NVMe |
| `Erase` | стирание: sanitize, secure erase, перезапись |
| `Security` | пароль ATA |
| `NVMe` | функции NVMe |
| `ZBD`, `Reservations`, `Raw`, `PassthroughTest` | зонные диски, резервирование SCSI, произвольные команды, проверка мостов USB |

### Установка

От root:

```bash
apt-get update && apt-get install openseachest
```

### Настройка

Настраивать нечего. Запуск от root. Диск задают ключом `-d` именем
`/dev/sgN` (его печатает `--scan`), у NVMe `/dev/nvme0`.

Общие ключи: `-s` (`--scan`) список дисков, `-d` диск, `-i` сведения,
`-h` справка.

### Как пользоваться

1. `openSeaChest_Basics --scan`: найти свой диск по модели и серийному номеру.
2. Сведения и SMART.
3. Короткий, затем длинный самотест.
4. Для опасных действий ещё раз сверить серийный номер.

Утилиты `Erase` и `Format`, а также прошивка чужим файлом **уничтожают данные или
диск**. Номера `/dev/sgN` меняются после перезагрузки, проверяйте их каждый раз.

### Примеры

Проверка диска перед вводом в работу:

```bash
openSeaChest_Info -d /dev/sg1 -i
openSeaChest_SMART -d /dev/sg1 --smartCheck
openSeaChest_SMART -d /dev/sg1 --smartAttributes hybrid
openSeaChest_SMART -d /dev/sg1 --shortDST --poll
openSeaChest_SMART -d /dev/sg1 --longDST
openSeaChest_SMART -d /dev/sg1 --progress dst
```

Обновить прошивку диска файлом производителя:

```bash
openSeaChest_Firmware -d /dev/sg1 --downloadFW fw.bin --downloadMode auto
```

Посмотреть, какие способы стирания умеет диск и сколько они займут:

```bash
openSeaChest_Erase -d /dev/sg1 --showEraseSupport
```

Стереть диск перед продажей (**данные пропадут**):

```bash
openSeaChest_Erase -d /dev/sg1 --sanitize info
openSeaChest_Erase -d /dev/sg1 --sanitize cryptoerase --poll
```

Усыпить диск и посмотреть режим питания:

```bash
openSeaChest_PowerControl -d /dev/sg1 --checkPowerMode
openSeaChest_PowerControl -d /dev/sg1 --spinDown
```

### Быстрые команды

| Задача | Команда |
|---|---|
| список дисков | `openSeaChest_Basics --scan` |
| исправен ли диск | `openSeaChest_SMART -d /dev/sg1 --smartCheck` |
| атрибуты | `openSeaChest_SMART -d /dev/sg1 --smartAttributes hybrid` |
| журнал самотестов | `openSeaChest_SMART -d /dev/sg1 --showDSTLog` |
| здоровье NVMe | `openSeaChest_SMART -d /dev/nvme0 --showNvmeHealth` |
| FARM у Seagate | `openSeaChest_SMART -d /dev/sg1 --showFARM` |
| статистика | `openSeaChest_Info -d /dev/sg1 --deviceStatistics` |
| размеры сектора | `openSeaChest_Format -d /dev/sg1 --showSupportedFormats` |
| остановить самотест | `openSeaChest_SMART -d /dev/sg1 --abortDST` |

### Что проверено

Имена утилит и ключей сверены со справкой этой сборки. Стирание, форматирование
и прошивка на дисках не проверялись.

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
