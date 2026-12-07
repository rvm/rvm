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

: cd hook under nounset into a project with an installed Ruby and a new .ruby-gemset
rvm try_install 3.3.13
mkdir -p $d/managed
echo "3.3.13" > $d/managed/.ruby-version
echo "nounset-test" > $d/managed/.ruby-gemset
rvm 3.3.13 do rvm --force gemset delete nounset-test
bash -c 'source "$rvm_path/scripts/rvm"; set -u; cd "$1"; rvm current; echo "GEM_HOME=$GEM_HOME"; echo "GEM_PATH=$GEM_PATH"; [[ $- == *u* ]] && echo "nounset=on"' _ $d/managed 2>&1 # status=0; match=/^ruby-3.3.13@nounset-test$/; match=/^GEM_HOME=.*\/gems\/ruby-3.3.13@nounset-test$/; match=/^GEM_PATH=.*\/gems\/ruby-3.3.13@nounset-test:.*\/gems\/ruby-3.3.13@global$/; match=/^nounset=on$/; match!=/unbound variable/
rvm 3.3.13 do rvm --force gemset delete nounset-test
bash -u -c 'source "$rvm_path/scripts/rvm"; cd "$1"; rvm current; echo "GEM_HOME=$GEM_HOME"; echo "GEM_PATH=$GEM_PATH"; [[ $- == *u* ]] && echo "nounset=on"' _ $d/managed 2>&1 # status=0; match=/^ruby-3.3.13@nounset-test$/; match=/^GEM_HOME=.*\/gems\/ruby-3.3.13@nounset-test$/; match=/^GEM_PATH=.*\/gems\/ruby-3.3.13@nounset-test:.*\/gems\/ruby-3.3.13@global$/; match=/^nounset=on$/; match!=/unbound variable/
rvm 3.3.13 do rvm --force gemset delete nounset-test

: zsh, loading and running RVM commands with nounset enabled
zsh -f -u -c 'source "$rvm_path/scripts/rvm" && rvm current' 2>&1 # status=0; match!=/parameter not set/
zsh -f -c 'source "$rvm_path/scripts/rvm"; setopt nounset; rvm use system && rvm current; [[ -o nounset ]] && echo "nounset=on"' 2>&1 # status=0; match=/^system$/; match=/^nounset=on$/; match!=/parameter not set/
zsh -f -c 'source "$rvm_path/scripts/rvm"; rvm use system >/dev/null; [[ -o nounset ]] || echo "nounset=off"' 2>&1 # status=0; match=/^nounset=off$/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; rvm' 2>&1 # status=0; match=/Usage/; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; rvm info' 2>&1 # status=0; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; rvm debug' 2>&1 # status=0; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; rvm use 9.9.9; [[ -o nounset ]] && echo "nounset=on"' 2>&1 # status=0; match=/is not installed/; match=/^nounset=on$/; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; source "$rvm_path/scripts/initialize"; __rvm_teardown_final; [[ -o nounset ]] && echo "nounset=on"' 2>&1 # status=0; match=/^nounset=on$/; match!=/parameter not set/

: zsh, cd hook under nounset into projects with .ruby-version and .rvmrc
zsh -f -c 'source "$rvm_path/scripts/rvm"; setopt nounset; cd "$1"; rvm current' _ $d/system 2>&1 # status=0; match=/^system$/; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; cd "$1"; rvm current' _ $d/system 2>&1 # status=0; match=/^system$/; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; cd "$1"' _ $d/missing 2>&1 # status=0; match=/3.3.99 is not installed/; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; rvm_trust_rvmrcs_flag=1; cd "$1"; rvm current; [[ -o nounset ]] && echo "nounset=on"' _ $d/rvmrc 2>&1 # status=0; match=/^system$/; match=/^nounset=on$/; match!=/parameter not set/
zsh -f -u -c 'source "$rvm_path/scripts/rvm"; cd "$1"; rvm current; echo "GEM_HOME=$GEM_HOME"; [[ -o nounset ]] && echo "nounset=on"' _ $d/managed 2>&1 # status=0; match=/^ruby-3.3.13@nounset-test$/; match=/^GEM_HOME=.*\/gems\/ruby-3.3.13@nounset-test$/; match=/^nounset=on$/; match!=/parameter not set/
rvm 3.3.13 do rvm --force gemset delete nounset-test
rm -rf $d
