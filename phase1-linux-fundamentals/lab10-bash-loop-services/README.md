# Lab 10 - Bash loop: checking several services

## Objectives
Write a Bash script that checks several systemd services in a loop and reports
a precise state for each one: running, stopped, or does not exist.

## Environment
- Ubuntu Server 26.04.1 LTS (VirtualBox VM)
- Bash, systemd

## Key concepts
`systemctl is-active --quiet <unit>` prints nothing and only returns an exit code:

| Code | Meaning        |
|------|----------------|
| 0    | active         |
| 3    | stopped        |
| 4    | unit not found |

- `for VAR in a b c; do ... done` repeats a block for each item.
- `STATUS=$?` saves the exit code right after the command (`$?` changes after every command).
- `[ "$STATUS" -eq 0 ]` compares two numbers; `elif` adds extra conditions.

## Script
See [check_services.sh](check_services.sh).

## Tests
| Scenario                    | Result                            |
|-----------------------------|-----------------------------------|
| ssh, cron active            | `is running`                      |
| `myservice` stopped         | `is stopped`                      |
| `nonexistent-service`       | `does not exist`                  |

## Troubleshooting
| Error message | Cause | Fix |
|---------------|-------|-----|
| `Failed to mangle name: Invalid argument` | `$SERVICE` typed in the terminal, outside the loop: the variable was empty | Put the command inside the script, between `do` and `done` |
| `sytemctl: command not found` | Typo in the command name | Read the line number in the error, fix the spelling |
| `[0: command not found` | Missing space after `[`: `[` is a command and needs spaces around it | Write `[ "$STATUS" -eq 0 ]` |

## Lessons learned
- Exit codes carry information: `0` means success, any other value is a failure
  with its own meaning (3 = stopped, 4 = not found). A plain `if` only sees
  "0 or not 0" and hides that difference.
- Test every branch of a script (running, stopped, missing), not only the happy path.
- Bash is strict: `echo` and `[` are commands and need a space after them.
  The error message gives the line number and the faulty word, so read it first.
- A variable only exists where it is set: `$SERVICE` is filled by the `for` loop,
  so it is empty when used outside of it.
- Save `$?` into a variable right after the command, because it changes after
  every command.

## Known limitations / next steps
- The service list is hard-coded in the script.
- No log file yet: results are only printed to the screen.
- The script reports problems but does not restart anything.
