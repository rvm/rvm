source "$rvm_path/scripts/rvm"
source "$rvm_path/scripts/functions/detect/system_name/lsb_release"

true TMPDIR:${TMPDIR:=/tmp}:
d=$TMPDIR/test-rvm-detect-system-lsb-release
mkdir -p $d
printf '%s\n' DISTRIB_ID=LinuxMint DISTRIB_RELEASE=21.2 DISTRIB_CODENAME=victoria 'DISTRIB_DESCRIPTION="Linux Mint 21.2 Victoria"' > $d/lsb-release
printf '%s\n' DISTRIB_ID=Ubuntu DISTRIB_RELEASE=22.04 DISTRIB_CODENAME=jammy 'DISTRIB_DESCRIPTION="Ubuntu Jammy Jellyfish"' > $d/upstream-lsb-release
printf '%s\n' DISTRIB_ID=Debian DISTRIB_RELEASE=12 > $d/unknown-lsb-release

: a derivative is not detected from its own lsb-release
__rvm_detect_system_from_lsb_release $d/lsb-release # status=1

: the upstream-release lsb-release detects the upstream distribution
_system_name=unknown _system_version=unknown
__rvm_detect_system_from_lsb_release $d/upstream-lsb-release # status=0
echo "$_system_name $_system_version" # match=/^Ubuntu 22.04$/

: an unknown distribution falls through
__rvm_detect_system_from_lsb_release $d/unknown-lsb-release # status=1

: nounset-safe when called without a file
bash -u -c 'source "$rvm_path/scripts/functions/detect/system_name/lsb_release"; __rvm_detect_system_from_lsb_release; echo done' 2>&1 # match=/^done$/; match!=/unbound variable/

rm -rf $d
