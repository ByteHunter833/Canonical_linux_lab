# Canocical Linux Lab

## Day 1 - Identifying PID 1 and checking system health

I checked which process has PID 1 and found that it was `systemd`, the service manager on my Ubuntu system.

### How to reproduce

```bash
ps -p 1 -o pid, comm
systemctl is-system-running
systemctl --failed
```

## What I observed

Checking PID 1 tells me which process is running as the service manager on my system. Checking system health tells me whether any units have failed. The service manager can be running while induvidual services fail

## Day 2 - File Permissions

I wrote a Bash script, `check.sh`, that uses `[[ -r "$1" ]]` to
check whether the current user can read a file.

## Run the exercise

From the repository directory, run these commands as a regular user:

```bash
lab_dir=$(mktemp -d)
printf 'Linux permissions lab\n' > "$lab_dir/test.txt"
chmod u+r "$lab_dir/test.txt"
bash check.sh "$lab_dir/test.txt"

chmod u-r "$lab_dir/test.txt"
bash check.sh "$lab_dir/test.txt"
```

## Result

The first run printed `The file is readable`.
After I removed the owner's read permission with `chmod u-r`, the
second run printed `The file is not readable`.

I learned how to pass a file path to a Bash script, change the owner's
read permission, and verify the effect with `[[ -r ]]`.
