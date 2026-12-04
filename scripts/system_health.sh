#!/usr/bin/env bash
# System health monitor: CPU, memory, disk and processes.
# Usage: CPU_MAX=80 MEM_MAX=80 DISK_MAX=80 PROC_MAX=500 LOG=health.log ./system_health.sh
set -u
export LC_ALL=C
CPU_MAX=${CPU_MAX:-80}; MEM_MAX=${MEM_MAX:-80}; DISK_MAX=${DISK_MAX:-80}
PROC_MAX=${PROC_MAX:-500}; LOG=${LOG:-health.log}
alerts=0

log()   { echo "$(date '+%F %T') $*" | tee -a "$LOG"; }
check() { # name value limit unit
  if [ "$2" -gt "$3" ]; then log "ALERT $1 is $2$4 (limit $3$4)"; alerts=$((alerts+1))
  else log "OK    $1 is $2$4"; fi
}
cpu_sample() { awk '/^cpu /{idle=$5+$6; t=0; for(i=2;i<=9;i++) t+=$i; print t, idle}' /proc/stat; }

read -r t1 i1 <<<"$(cpu_sample)"; sleep 1; read -r t2 i2 <<<"$(cpu_sample)"
dt=$((t2-t1)); [ "$dt" -gt 0 ] || dt=1
check "CPU usage" $(( 100*(dt-(i2-i1))/dt )) "$CPU_MAX" "%"
check "Memory usage" "$(awk '/^MemTotal/{t=$2}/^MemAvailable/{a=$2}END{printf "%d",(t-a)*100/t}' /proc/meminfo)" "$MEM_MAX" "%"
while read -r use mount; do
  check "Disk usage on $mount" "$use" "$DISK_MAX" "%"
done < <(df -P -x tmpfs -x devtmpfs -x squashfs -x overlay 2>/dev/null | awk 'NR>1{sub("%","",$5); print $5, $6}')
# Always check the root filesystem, even when it is an overlay
check "Root filesystem usage" "$(df -P / | awk 'NR==2{sub("%","",$5); print $5}')" "$DISK_MAX" "%"
check "Running processes" "$(ps -e --no-headers | wc -l)" "$PROC_MAX" ""
log "Top 5 processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6 | tee -a "$LOG"
log "Completed with $alerts alert(s)"
[ "$alerts" -eq 0 ]
