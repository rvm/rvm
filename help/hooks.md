# RVM hooks

RVM can run shell files before or after selected actions. Hooks are useful for
project-specific setup, notifications, or integrating other tools with Ruby
version changes.

## Hook locations

RVM looks for hooks in two places:

- `$rvm_path/hooks` for hooks installed with RVM or shared by all projects.
- `$PWD/.rvm/hooks` for hooks belonging to the current project.

The global directory can be changed with `rvm_hooks_path`. Project hooks go
through RVM's rvmrc trust checks before they are sourced.

A hook for the `after_use` event can be named either `after_use` or with a
descriptive prefix such as `after_use_notify`. Files are matched by the event
name and the characters following it. Prefix variants must be executable;
using `chmod +x` for every hook is recommended.

Hooks are sourced by the shell, not executed as independent programs. They can
therefore inspect RVM variables and the current shell environment. Keep them
short and avoid changing environment variables that RVM itself needs unless
that is intentional.

## Events used by RVM 1.x

The current sources invoke these events:

| Event | Runs around |
| --- | --- |
| `before_install` | Ruby installation or removal handling in the manage loop |
| `after_install` | Completion of a successful Ruby installation |
| `after_use` | Selecting and loading a Ruby and gemset |
| `after_cd` | Changing directories with RVM's `cd` integration |
| `before_do` | Running a command through `rvm do` |
| `after_do` | After a command run through `rvm do` |
| `after_update` | Updating RVM |

There is no implicit `before_use` event in the current implementation.

## Example

Create an executable hook in the global hooks directory:

```bash
mkdir -p "$rvm_path/hooks"
cat > "$rvm_path/hooks/after_use_notify" <<'EOF'
#!/usr/bin/env bash
printf 'Now using %s (%s)\n' \
  "${rvm_ruby_string:-unknown ruby}" \
  "${rvm_gemset_name:-default gemset}" >&2
EOF
chmod +x "$rvm_path/hooks/after_use_notify"
```

The next `rvm use` invocation sources the hook after selecting the Ruby. The
exact variables available depend on the event; `rvm_hook` contains the event
name while `rvm_path`, `rvm_ruby_string`, and `rvm_gemset_name` identify the
installation and selection where applicable.

For a project-only hook, place the file in `.rvm/hooks/` under the project root
and trust the project's RVM configuration when prompted. For example,
`.rvm/hooks/after_cd_setup` runs after RVM changes into that project directory.

## Troubleshooting

- Verify that the filename starts with the exact event name.
- Make prefixed hooks executable and check their shell syntax with `bash -n`.
- Remember that project hooks require a trusted project configuration.
- Enable RVM debug output to see the hook paths being sourced.
- Check that a hook does not expect variables or working-directory state that
  are unavailable for that event.
