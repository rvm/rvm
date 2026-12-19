source "$rvm_path/scripts/rvm"
source "$rvm_path/scripts/patches"
rvm_patches_path="$rvm_path/patches"

: ruby 3.1.x default patchset
rvm_ruby_string=ruby-3.1.0 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.1 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.2 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.3 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.4 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.5 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.6 lookup_patchset default # status=0; match=/^openssl3_6$/
rvm_ruby_string=ruby-3.1.7 lookup_patchset default # status=0; match=/^openssl3_6$/

: ruby 3.1.x patch path
rvm_ruby_string=ruby-3.1.0 __rvm_lookup_full_patch_path openssl3_6 # status=0; match=/patches\/ruby\/3.1.0\/openssl3_6.patch$/
rvm_ruby_string=ruby-3.1.6 __rvm_lookup_full_patch_path openssl3_6 # status=0; match=/patches\/ruby\/3.1.6\/openssl3_6.patch$/
rvm_ruby_string=ruby-3.1.7 __rvm_lookup_full_patch_path openssl3_6 # status=0; match=/patches\/ruby\/3.1.7\/openssl3_6.patch$/

: other rubies
rvm_ruby_string=ruby-3.0.7 lookup_patchset default # status=1
rvm_ruby_string=ruby-3.2.0 lookup_patchset default # status=1
