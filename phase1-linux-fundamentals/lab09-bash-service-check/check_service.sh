#!/bin/bash
# check_service.sh - Check a systemd service and restart it if it is down.

SERVICE="myservice"

# Is the service active? (--quiet prints nothing, only returns an exit code)
if systemctl is-active --quiet "$SERVICE"; then
    echo "$SERVICE is running"
else
    echo "$SERVICE is down, trying to restart it"
    sudo systemctl start "$SERVICE"

    # Never assume the restart worked: check again
    if systemctl is-active --quiet "$SERVICE"; then
        echo "restart succeeded"
    else
        echo "restart FAILED"
    fi
fi
