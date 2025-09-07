#!/bin/bash

THRESHOLD=90

ALERT_FILE="/tmp/disk_alert.log"

USAGE=$(df / | grep / | awk '{ print $5 }' | sed 's/%//g')

if [ "$USAGE" -gt "$THRESHOLD" ] ; then
    echo "ВНИМАНИЕ: Диск заполнен на ${USAGE}% на сервере $(hostname) @ $(date)" >> $ALERT_FILE
    # здесь можно добавить api для отправки этой информации - допустим в телеграм.
fi
