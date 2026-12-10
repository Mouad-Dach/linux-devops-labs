# Lab 11 - Bash: logging, problem counter and exit codes

## Objectives
Extend the Lab 10 script: write timestamped results to a log file, count the
problems found, return a meaningful exit code, and take the list of services
as arguments instead of hard-coding it.

## Environment
- Ubuntu Server 26.04.1 LTS (VirtualBox VM)
- Bash, systemd

## Key concepts
- `date '+%Y-%m-%d %H:%M:%S'`: `%Y` year, `%m` month, `%d` day, `%H` hour (24h),
  `%M` minute, `%S` second. Case matters: `%h` is the month name, not the hour.
- `>>` appends to a file, `>` overwrites it.
- `$(command)` runs the command and replaces itself with its output.
- `log() { ... }` defines a function; it must be defined before it is called,
  and it does nothing until called with `log "text"`. `$1` is its first argument.
- `| tee -a file` prints to the screen and appends to the file at the same time.
- `PROBLEMS=$((PROBLEMS + 1))` is integer arithmetic; `-gt` means "greater than".
- `"$@"` = all arguments, `$#` = number of arguments, `$0` = script name.

Exit codes of the script:

| Code | Meaning |
|------|---------|
| 0    | all services are running |
| 1    | at least one service has a problem |
| 2    | wrong usage (no argument) |

## Script
See [check_services_log.sh](check_services_log.sh).

Usage: `./check_services_log.sh service1 [service2 ...]`

## Tests
| Command | Expected | Result |
|---------|----------|--------|
| no argument | usage message, exit 2 | OK |
| `ssh cron` | `all services OK`, exit 0 | OK |
| `ssh nonexistent-service` | `1 problem(s) found`, exit 1 | OK |
| `myservice` stopped + `nonexistent-service` | `2 problem(s) found`, exit 1 | OK |

## Troubleshooting
| Symptom | Cause | Fix |
|---------|-------|-----|
| `date+%h:%M:%S: command not found`, then `Dec` instead of the hour | Missing space after `date`; `%h` used instead of `%H` | Add the space, use `%H` |
| Log function written but no log file created | The function was never called (`echo` still used in the loop) | Replace `echo` with `log` |
| `[: PROBLEMS: integer expected` and a false `all services OK` | Missing `$` in `[ "PROBLEMS" -gt 0 ]`; a failing test falls into `else` | Write `"$PROBLEMS"` |
| Counter always 3, whatever the situation | Increments placed in the wrong `if` blocks (off by one), plus a stray one before the loop | Inspect with `grep -n PROBLEMS` and `cat -n file \| sed -n '10,46p'`, then move them |

The counter bugs were only found because every case was tested (all running,
one stopped, one missing), not just the first one that happened to work.

## Lessons learned
- A script must return an exit code that other tools can read: 0 = OK, non-zero = problem.
- A failing test inside an `if` silently takes the `else` branch, which can
  produce a false "OK". The worst bug in monitoring is a false OK.
- Test every branch of a script, and write the expected result before running it.
- If the output is the same for different inputs, the code is not reading its input.
- A function does nothing until it is called, and a variable needs `$` to be read.
- Use tools to inspect instead of guessing: `grep -n`, `cat -n`, `sed -n`, `bash -n`.

## Known limitations / next steps
- Not scheduled yet: run it with cron (next lab step).
- The log file grows forever: it needs logrotate.
- The script reports problems but does not restart anything.
