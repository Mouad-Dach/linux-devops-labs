#!/bin/bash
# check_services_log.sh - Check several systemd services and log the results.

LOG_FILE="$HOME/check_services.log"

log() {

      echo "$(date '+%Y-%m-%d %H:%M:%S' ) $1" | tee -a "$LOG_FILE"

}

PROBLEMS=0

if [ "$#" -eq 0 ]; then
   echo "Usage: $0 service1 [service2 ...]"
exit 2

fi

for  SERVICE in "$@"  ; do
    systemctl is-active  --quiet "$SERVICE"
    STATUS=$?

if [ "$STATUS" -eq 0 ]; then
    log "$SERVICE is running"




elif [ "$STATUS" -eq 3 ]; then
      log "$SERVICE is stopped"

PROBLEMS=$((PROBLEMS + 1))

   elif [ "$STATUS" -eq 4 ]; then
    log  "$SERVICE does not exist"
PROBLEMS=$((PROBLEMS + 1))
   else
   log "$SERVICE returned unexpected code $STATUS"


  fi
done


if [ "$PROBLEMS" -gt 0 ]; then
     log  "$PROBLEMS problem(s) found"
     exit 1
else
    log "all services OK"
    exit 0
fi
