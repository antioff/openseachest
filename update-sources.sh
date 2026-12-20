#!/bin/sh -eu
# Обновить openseachest до новейшего релиза upstream на GitHub.
#
# Что делает:
#  1) узнаёт последний релиз github.com/Seagate/openSeaChest (API GitHub);
#  2) если он не новее Version в spec: сообщает и ничего не меняет
#     (-f: заново распаковать текущую версию);
#  3) скачивает SourceCode_With_Submodules.tar.xz (исходники вместе
#     с подмодулями), сверяет SHA256 с тем, что GitHub пишет для этого
#     файла (поле digest), и записывает её в SOURCES;
#  4) заменяет каталог openSeaChest/ распакованным архивом;
#  5) Version, Release alt1, запись в changelog;
#  6) с -c: коммит, gear-create-tag, сборка и выкладка (../build-gear.sh).
#
# Запуск: ./update-sources.sh [-f] [-c]
FORCE=0; COMMIT=0
for a; do case "$a" in -f) FORCE=1 ;; -c) COMMIT=1 ;; *) echo "usage: $0 [-f] [-c]" >&2; exit 2 ;; esac; done
G="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
SPEC="$G/openseachest.spec"
cd "$G"
[ "$COMMIT" = 0 ] || [ -z "$(git status --porcelain)" ] || { echo "uncommitted changes, commit them first" >&2; exit 1; }

T="$(mktemp -d "${TMPDIR:-/tmp}/osc.XXXXXX")"
trap 'rm -rf "$T"' EXIT
curl -fsS https://api.github.com/repos/Seagate/openSeaChest/releases/latest > "$T/rel.json"
eval "$(python3 -I - "$T/rel.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
a = [x for x in d["assets"] if x["name"] == "SourceCode_With_Submodules.tar.xz"][0]
print("TAG=%s URL=%s SHA=%s" % (d["tag_name"], a["browser_download_url"], (a.get("digest") or "").replace("sha256:", "")))
PY
)"
NEW="${TAG#v}"
OLD="$(sed -n 's/^Version:[[:space:]]*//p' "$SPEC" | head -1)"
echo "openseachest: spec $OLD, upstream $NEW"
if [ "$(rpmvercmp "$NEW" "$OLD")" -le 0 ] && [ "$FORCE" = 0 ]; then
	echo "already up to date"
	exit 0
fi

curl -fsSL -o "$T/src.tar.xz" "$URL"
GOT="$(sha256sum "$T/src.tar.xz" | cut -d' ' -f1)"
if [ -n "$SHA" ] && [ "$SHA" != "$GOT" ]; then
	echo "SHA256 mismatch: GitHub $SHA, downloaded $GOT" >&2
	exit 1
fi
tar -xJf "$T/src.tar.xz" -C "$T"
rm -rf openSeaChest
mv "$T/openSeaChest-$TAG" openSeaChest
echo "$GOT  SourceCode_With_Submodules.tar.xz ($TAG)" > SOURCES

if [ "$NEW" != "$OLD" ]; then
	sed -i "0,/^Version:.*/s//Version: $NEW/; 0,/^Release:.*/s//Release: alt1/" "$SPEC"
	add_changelog -e "- New version $NEW (upstream release $TAG)." "$SPEC"
fi
echo "updated: $OLD -> $NEW"
if [ "$COMMIT" = 1 ]; then
	git add -A
	git commit -q -m "$NEW-alt1" -m "update to upstream release $TAG"
	gear-create-tag
	"$G/../build-gear.sh" openseachest
else
	echo "next: git add -A && git commit && gear-create-tag && ../build-gear.sh openseachest"
fi
