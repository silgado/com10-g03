#!/bin/bash
# /usr/local/sbin/supervision.sh · grupo 03
{
  echo "=================================================="
  echo "FECHA Y HORA: $(date '+%Y-%m-%d %H:%M:%S') | EQUIPO: $(hostname)"
  echo "--- [1] CARGA DEL SISTEMA Y NUCLEOS ---"
  uptime; nproc
  echo "--- [2] MEMORIA RAM E INTERCAMBIO ---"
  free -h
  echo "--- [3] USO DE SISTEMAS DE ARCHIVOS ---"
  df -hT
  echo "--- [4] OCUPACION DE /srv/datos ---"
  du -sh /srv/datos/* 2>/dev/null
  echo "--- [5] TOP 5 PROCESOS POR CPU ---"
  ps -eo pid,user,ni,%cpu,%mem,comm --sort=-%cpu | head -n 6
  echo "--- [6] SERVICIOS CRITICOS Y UNIDADES FALLIDAS ---"
  systemctl --failed; systemctl is-active ssh; systemctl is-active named
  echo "--- [7] PUERTOS EN ESCUCHA Y ERRORES DEL JOURNAL ---"
  ss -tuln
  journalctl -p err -b --no-pager | tail -n 5
  echo ""
} >> /var/log/supervision.log
