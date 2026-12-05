# Environment for the pion CT replay on the farm (sourced by farm/replay_job.sh; you can also `source farm/env.sh` on ifarm).
# Preferred: the personal hcana built with farm/build_hcana.sh (same version as cdaq: hcana 1.5 fcef8e2 / Podd 1.7.19),
#   installed in HCANA_PREFIX, used with the ROOT module recorded in its BUILD_INFO.
# Fallback (with a warning): the Hall A/C module hcana/1.1 (Podd 1.7.12; older than cdaq).
# A ROOT preloaded in the login environment is unloaded first: hcana must run with the ROOT it was built against.
HCANA_PREFIX=${HCANA_PREFIX:-/w/hallc-scshelf2102/etc/e1206107/gayoso/hcana-1.5.2/install}
# Off the farm (desktop): export PIONCT_NO_MODULES=1 to skip all module handling; ROOT is taken from PATH as it is.
#   With HCANA_PREFIX pointing to a local install (e.g. ~/Builds/hcana-1.5-pionct/install) that hcana is put first in PATH.
if [ -n "${PIONCT_NO_MODULES:-}" ]; then
    if [ -x "$HCANA_PREFIX/bin/hcana" ]; then
        export PATH=$HCANA_PREFIX/bin:$PATH
        export LD_LIBRARY_PATH=$HCANA_PREFIX/lib64:$HCANA_PREFIX/lib:${LD_LIBRARY_PATH:-}
        echo "env.sh: PIONCT_NO_MODULES set: hcana from $HCANA_PREFIX, ROOT from PATH"
    else
        echo "env.sh: PIONCT_NO_MODULES set: using hcana/ROOT from PATH as they are"
    fi
elif ! type module > /dev/null 2>&1; then          # batch shells may not define `module`
    for f in /etc/profile.d/z00_lmod.sh /etc/profile.d/lmod.sh /etc/profile.d/modules.sh /usr/share/lmod/lmod/init/bash; do
        [ -f "$f" ] && source "$f" && break
    done
fi
if [ -z "${PIONCT_NO_MODULES:-}" ] && type module > /dev/null 2>&1; then
    module unload root hcana analyzer > /dev/null 2>&1
    module use /group/halla/modulefiles
    if [ -x "$HCANA_PREFIX/bin/hcana" ]; then
        _rm=$(sed -n 's/.*ROOT_MODULE=\([^ ]*\).*/\1/p' "$HCANA_PREFIX/BUILD_INFO" 2> /dev/null)
        module load "${_rm:-root/6.36.08}" || { echo "env.sh: ERROR: module load ${_rm:-root/6.36.08} failed"; return 1; }
        export PATH=$HCANA_PREFIX/bin:$PATH
        export LD_LIBRARY_PATH=$HCANA_PREFIX/lib64:$HCANA_PREFIX/lib:${LD_LIBRARY_PATH:-}
    else
        echo "env.sh: WARNING: no personal hcana in $HCANA_PREFIX; using module ${HCANA_MODULE:-hcana} (hcana 1.1, older than cdaq)"
        module load "${HCANA_MODULE:-hcana}" || { echo "env.sh: ERROR: module load ${HCANA_MODULE:-hcana} failed"; return 1; }
    fi
elif [ -z "${PIONCT_NO_MODULES:-}" ]; then
    echo "env.sh: WARNING: no 'module' command; using hcana/ROOT from PATH as they are"
fi

# Check: hcana must use the same ROOT as root-config in PATH (a leftover preloaded ROOT gives crashes or odd errors)
pionct_env_check() {
    command -v hcana > /dev/null || { echo "env check: hcana not found"; return 1; }
    command -v root-config > /dev/null || { echo "env check: no root-config in PATH"; return 1; }
    local rlib hlib
    rlib=$(readlink -f "$(root-config --libdir)")
    hlib=$(ldd "$(command -v hcana)" 2> /dev/null | awk '/libCore\.so/{print $3}')
    hlib=$(dirname "$(readlink -f "${hlib:-/nonexistent/x}")")
    echo "env check: hcana $(command -v hcana)"
    [ -f "$HCANA_PREFIX/BUILD_INFO" ] && [ "$(command -v hcana)" = "$HCANA_PREFIX/bin/hcana" ] && sed 's/^/env check: /' "$HCANA_PREFIX/BUILD_INFO"
    echo "env check: ROOT  $(root-config --version) in $rlib; hcana links libCore from $hlib"
    [ "$rlib" = "$hlib" ] || { echo "env check: ERROR: hcana is linked to a different ROOT than the one in PATH (module unload root?)"; return 1; }
    type module > /dev/null 2>&1 && module list 2>&1 | tr -s ' \n' ' ' && echo
    return 0
}
