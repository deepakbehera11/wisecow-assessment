#!/bin/bash

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=85
PROC_THRESHOLD=500

LOG_FILE="system_health.log"

CPU=$(top -bn1 | awk '/Cpu/ {print int(100-$8)}')
MEM=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}')
DISK=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
PROCS=$(ps -e --no-headers | wc -l)

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

STATUS="$TIMESTAMP | CPU:${CPU}% MEM:${MEM}% DISK:${DISK}% PROCS:${PROCS}"

echo "$STATUS"
echo "$STATUS" >> "$LOG_FILE"

[ "$CPU" -gt "$CPU_THRESHOLD" ] && \
echo "$TIMESTAMP ALERT: High CPU usage (${CPU}%)" | tee -a "$LOG_FILE"

[ "$MEM" -gt "$MEM_THRESHOLD" ] && \
echo "$TIMESTAMP ALERT: High Memory usage (${MEM}%)" | tee -a "$LOG_FILE"

[ "$DISK" -gt "$DISK_THRESHOLD" ] && \
echo "$TIMESTAMP ALERT: High Disk usage (${DISK}%)" | tee -a "$LOG_FILE"

[ "$PROCS" -gt "$PROC_THRESHOLD" ] && \
echo "$TIMESTAMP ALERT: High Process count (${PROCS})" | tee -a "$LOG_FILE"
