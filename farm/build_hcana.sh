#!/bin/bash
# Build a personal hcana identical to the one used on cdaq for pion CT (hcana 1.5 git fcef8e2, Podd 1.7.19 = Release-1719 39fd3be9),
# against the Hall A ROOT module root/6.36.08 (cdaq: ROOT 6.36.04) with the system gcc 11.5 (cdaq: gcc 11.5.0, RHEL 9.8).
# Run on ifarm (any shell; this script runs in bash). It takes about 15-20 min:
#   bash farm/build_hcana.sh [BASE]        BASE default: /w/hallc-scshelf2102/etc/e1206107/gayoso/hcana-1.5.2
# Result: BASE/src (git clone), BASE/build, BASE/install (bin/hcana) and BASE/install/BUILD_INFO. farm/env.sh uses it automatically.
set -euo pipefail
BASE=${1:-/w/hallc-scshelf2102/etc/e1206107/gayoso/hcana-1.5.2}
HCANA_COMMIT=fcef8e2
PODD_COMMIT=39fd3be9
ROOT_MODULE=root/6.36.08
JOBS=${JOBS:-4}                     # ifarm is shared: keep it modest

type module > /dev/null 2>&1 || for f in /etc/profile.d/z00_lmod.sh /etc/profile.d/modules.sh; do [ -f "$f" ] && source "$f" && break; done
module unload root hcana analyzer > /dev/null 2>&1 || true
module use /group/halla/modulefiles
module load "$ROOT_MODULE"
echo "ROOT $(root-config --version) from $(root-config --prefix); $(gcc --version | head -1); $(cmake --version | head -1)"

[ -e "$BASE/install/bin/hcana" ] && { echo "ERROR: $BASE/install already has hcana; choose another BASE or remove it"; exit 1; }
mkdir -p "$BASE"
if [ ! -d "$BASE/src/.git" ]; then
    git clone https://github.com/JeffersonLab/hcana.git "$BASE/src"
fi
cd "$BASE/src"
git checkout -q "$HCANA_COMMIT"
git submodule update --init --recursive
got=$(git -C podd rev-parse --short=8 HEAD)
[ "$got" = "$PODD_COMMIT" ] || { echo "ERROR: podd is at $got, expected $PODD_COMMIT"; exit 1; }
echo "hcana $(git describe --tags --always) | podd $(git -C podd describe --tags --always)"

cmake -S "$BASE/src" -B "$BASE/build" -DCMAKE_INSTALL_PREFIX="$BASE/install" -DCMAKE_BUILD_TYPE=RelWithDebInfo 2>&1 | tee "$BASE/cmake.log"
cmake --build "$BASE/build" -j "$JOBS" 2>&1 | tee "$BASE/build.log" | grep -E "error|\[100%\]" || true
cmake --install "$BASE/build" > "$BASE/install.log" 2>&1
[ -x "$BASE/install/bin/hcana" ] || { echo "ERROR: no hcana installed; see $BASE/build.log"; exit 1; }

cat > "$BASE/install/BUILD_INFO" <<EOI
hcana $(git describe --tags --always) ($(git rev-parse --short HEAD)), podd $(git -C podd describe --tags --always)
ROOT_MODULE=$ROOT_MODULE ($(root-config --version)), $(gcc --version | head -1), built $(date +%F) on $(hostname) by $USER
EOI
cat "$BASE/install/BUILD_INFO"
echo 'gSystem->Exit(0);' > "$BASE/exit.C"
"$BASE/install/bin/hcana" -l -b -q "$BASE/exit.C" 2>&1 | grep -E "hcana release|PODD release|ROOT " || true
echo "DONE. farm/env.sh will now use $BASE/install (with $ROOT_MODULE)."
