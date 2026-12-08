#!/bin/bash
for  SERVICE in ssh cron myservice nonexistent-service ; do
    systemctl is-active  --quiet "$SERVICE"
    STATUS=$?

if [ "$STATUS" -eq 0 ]; then
    echo "$SERVICE is running"

elif [ "$STATUS" -eq 3 ]; then
      echo "$SERVICE is stopped"

   elif [ "$STATUS" -eq 4 ]; then
    echo "$SERVICE does not exist"
   else
   echo "$SERVICE returned unexpected code $STATUS"
  fi
done
