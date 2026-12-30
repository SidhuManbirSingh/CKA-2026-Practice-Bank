#!/bin/bash
set -e
SCHED=$(kubectl get cronjob hourly-backup -n q05-jobs -o jsonpath='{.spec.schedule}')
HIST=$(kubectl get cronjob hourly-backup -n q05-jobs -o jsonpath='{.spec.successfulJobsHistoryLimit}')
[[ "$SCHED" == "0 * * * *" && "$HIST" == "3" ]] || { echo "Expected schedule='0 * * * *', historyLimit=3; got '$SCHED'/$HIST"; exit 1; }
echo "CronJob hourly-backup verified"
exit 0
