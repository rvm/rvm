: bash and zsh load RVM without calling ps, see issue 5589
true TMPDIR:${TMPDIR:=/tmp}:
d=$TMPDIR/test-rvm-shell-detection
mkdir -p $d/bin
echo 'echo ps-called >&2' > $d/bin/ps
echo 'exit 1' >> $d/bin/ps
chmod +x $d/bin/ps
PATH="$d/bin:$PATH" bash -c 'source "$rvm_path/scripts/rvm" && type -t rvm' 2>&1 # status=0; match=/^function$/; match!=/ps-called/
PATH="$d/bin:$PATH" zsh -f -c 'source "$rvm_path/scripts/rvm" && whence -w rvm' 2>&1 # status=0; match=/^rvm: function$/; match!=/ps-called/

: sh does not load RVM
sh -c '. "$rvm_path/scripts/rvm"; command -v rvm; true' 2>&1 # status=0; match!=/^rvm$/
rm -rf $d
