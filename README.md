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
