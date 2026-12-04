# Environment for the pion CT replay on the farm (sourced by farm/replay_job.sh; you can also `source farm/env.sh` on ifarm).
# hcana comes from the Hall A/C modules. A ROOT preloaded in the login environment must be unloaded first, because hcana
# has to run with the ROOT it was built against.   Override the module with:  HCANA_MODULE=hcana/<version>
HCANA_MODULE=${HCANA_MODULE:-hcana}
if ! type module > /dev/null 2>&1; then          # batch shells may not define `module`
    for f in /etc/profile.d/z00_lmod.sh /etc/profile.d/lmod.sh /etc/profile.d/modules.sh /usr/share/lmod/lmod/init/bash; do
        [ -f "$f" ] && source "$f" && break
    done
fi
if type module > /dev/null 2>&1; then
    module unload root > /dev/null 2>&1
    module use /group/halla/modulefiles
    module load "$HCANA_MODULE" || { echo "env.sh: ERROR: module load $HCANA_MODULE failed"; return 1; }
else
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
    echo "env check: ROOT  $(root-config --version) in $rlib; hcana links libCore from $hlib"
    [ "$rlib" = "$hlib" ] || { echo "env check: ERROR: hcana is linked to a different ROOT than the one in PATH (module unload root?)"; return 1; }
    type module > /dev/null 2>&1 && module list 2>&1 | tr -s ' \n' ' ' && echo
    return 0
}
