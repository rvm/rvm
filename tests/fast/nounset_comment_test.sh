source "$rvm_path/scripts/rvm"

: loading and using RVM in a shell with nounset enabled, see issue 4694
bash -u -c 'source "$rvm_path/scripts/rvm" && rvm current' 2>&1 # status=0; match!=/unbound variable/
env -u USER bash -u -c 'source "$rvm_path/scripts/rvm" && rvm current' 2>&1 # status=0; match!=/unbound variable/

: reported flow, RVM loaded first and nounset enabled afterwards
bash -c 'source "$rvm_path/scripts/rvm"; set -eu -o pipefail; rvm use system && rvm current' 2>&1 # status=0; match=/system/; match!=/unbound variable/
env -u USER bash -c 'source "$rvm_path/scripts/rvm"; set -eu -o pipefail; rvm use system && rvm current' 2>&1 # status=0; match=/system/; match!=/unbound variable/

: cd hook is registered under nounset and existing hooks are kept
bash -u -c 'unset chpwd_functions; source "$rvm_path/scripts/rvm"; echo "${chpwd_functions[*]}"' 2>&1 # status=0; match=/^__rvm_cd_functions_set$/
bash -u -c 'chpwd_functions=(my_hook); source "$rvm_path/scripts/rvm"; echo "${chpwd_functions[*]}"' 2>&1 # status=0; match=/^my_hook __rvm_cd_functions_set$/

: cd hook under nounset into projects with .ruby-version and .rvmrc
true TMPDIR:${TMPDIR:=/tmp}:
d=$TMPDIR/test-rvm-nounset
mkdir -p $d/system $d/missing $d/rvmrc
echo "system" > $d/system/.ruby-version
echo "3.3.99" > $d/missing/.ruby-version
echo "rvm use system" > $d/rvmrc/.rvmrc
bash -c 'source "$rvm_path/scripts/rvm"; set -u; cd "$1"; rvm current' _ $d/system 2>&1 # status=0; match=/^system$/; match!=/unbound variable/
bash -u -c 'source "$rvm_path/scripts/rvm"; cd "$1"; rvm current' _ $d/system 2>&1 # status=0; match=/^system$/; match!=/unbound variable/
bash -u -c 'source "$rvm_path/scripts/rvm"; cd "$1"' _ $d/missing 2>&1 # status=0; match=/3.3.99 is not installed/; match!=/unbound variable/
bash -u -c 'source "$rvm_path/scripts/rvm"; rvm_trust_rvmrcs_flag=1; cd "$1"; rvm current' _ $d/rvmrc 2>&1 # status=0; match=/^system$/; match!=/unbound variable/
rm -rf $d
