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

## Day 3 - Background jobs and signals

I started `sleep` in the background, checked its status, and sent it
SIGTERM to end it before the timer expired.

### Command I ran

```bash
sleep 300 &
ps -p 75069 -o pid, comm
jobs -l
kill -TERM %1
jobs -l
ps -p 75069 -o pid, comm
```

To repeat the exercise, use the PID and job number printed by your
Bash session in place of `75069` and `%1`.

### What I observed

Bash assigned job number `1` and printed PID `75069`. The `ps` command
listed `sleep` with that PID, and `jobs -l` showed it as running.
After I sent SIGTERM, `jobs -l` showed no jobs and `ps` printed
only the column headers.

### What I learned

`&` starts a command in the background and returns control to the shell.
A Bash job number identifies a job within that shell. A PID identifies
a process and can be used by tools such as `ps`. SIGTERM requests that
a process terminate.

### Pause and resume a process

Run the following commands one at a time in the same interactive Bash
session:

```bash
sleep 300 &
sleep_pid=$!
kill -STOP "$sleep_pid"
jobs -l
kill -CONT "$sleep_pid"
jobs -l
kill -TERM "$sleep_pid"
```

`$!` gives the PID of the most recent background command. I paused
`sleep` with `SIGSTOP`, resumed it with `SIGCONT`, and ended it with
`SIGTERM`. The PID stays the same when the process is paused and resumed.

### Switch between foreground and background

1. Run `sleep 300` and press **Ctrl+Z**. Run `jobs -l` to see the stopped job.
2. Run `bg` to resume the job in the background. Bash returns the prompt
   while `sleep` is still running.
3. Run `fg` to bring the job to the foreground. Press **Ctrl+C** to send
   `SIGINT` and end `sleep`.

### Control multiple jobs

Start three background jobs and check their job numbers:

```bash
sleep 300 &
sleep 310 &
sleep 320 &
jobs -l
```

If Bash lists these three jobs as `[1]`, `[2]`, and `[3]`, run the
commands below. Substitute the actual job numbers if they differ.

```bash
kill -STOP %1 %2 %3
jobs -l
bg %1 %2 %3
jobs -l
kill -TERM %1 %2 %3
```

After `SIGSTOP`, the three jobs should show as stopped. After `bg`,
they should show as running again with the same PIDs.

### What I learned

- `%1` refers to job 1 in the current Bash session. A PID identifies
  an individual process.
- `$1` expands to the first positional argument in Bash. My attempt
  to use it as a job number failed. Passing the PID worked, and `%1`
  is the correct syntax for targeting Bash job 1.

## Day 4 — Bash Arguments and Exit Codes

I updated `check.sh` to accept exactly one path and report the result
with an exit code. The script prints error messages to standard error
(`stderr`).

### How to reproduce

Run these commands from the repository directory as a regular user:

```bash
lab_dir=$(mktemp -d)
test_file="$lab_dir/test file.txt"
touch "$test_file"
chmod 600 "$test_file"

bash check.sh "$test_file"
echo "$?"

chmod u-r "$test_file"
bash check.sh "$test_file"
echo "$?"

bash check.sh
echo "$?"
```

### What I observed

| Test case                                            | Result                                           | Exit code |
| ---------------------------------------------------- | ------------------------------------------------ | --------- |
| Readable file with a space in its name               | The script reported that the file was readable   | `0`       |
| Same file after removing the owner's read permission | The script reported that the file was unreadable | `1`       |
| No argument                                          | The script printed a usage message               | `2`       |

### What I learned

- `$#` gives the number of arguments, and `$1` contains the first argument.
- Quoting a path keeps it as one argument even when it contains spaces.
- `>&2` sends a message to `stderr`.
- `$?` gives the exit code of the previous command, so I checked it
  immediately after each run.

## Day 5 — Local HTTP Service in Python

This exercise runs a small Python HTTP service on `127.0.0.1:8080`
and checks its responses with `curl`. You need Python 3 and `curl`.

### Start the server

From the repository directory, run:

```bash
python3 app.py
```

Keep the server running in this terminal.

### Check the HTTP responses

Open a second terminal and run:

```bash
curl -i http://127.0.0.1:8080/health
curl -i http://127.0.0.1:8080/unknown
```

| Request        | Expected result                                                             |
| -------------- | --------------------------------------------------------------------------- |
| `GET /health`  | `200 OK`, `Content-Type: application/json`, and the body `{"status": "ok"}` |
| `GET /unknown` | `404 Not Found`                                                             |

The `-i` flag shows the HTTP status and headers along with the response body.

### Check what happens when the server stops

Press **Ctrl+C** in the first terminal to stop the server. Then run
these commands in the second terminal:

```bash
curl -i http://127.0.0.1:8080/health
echo "$?"
```

`curl` should report a connection error and exit with code `7`.

### What I learned

An HTTP `404` means the server received the request and returned a response
for an unknown path. A connection error occurs before the client receives
an HTTP response.
