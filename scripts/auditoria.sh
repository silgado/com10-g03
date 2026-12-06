#!/bin/bash
# /usr/local/sbin/auditoria.sh · grupo 03
LOG="/var/log/auditoria.log"
{
echo "===== $(date) · $(hostname) ====="
echo "[1] Archivos con permiso o+w en /srv/datos/curso y grupos:"
q1=$(find /srv/datos/curso /srv/datos/grupos -type f -perm -0002 2>/dev/null)
echo "Total: $(echo "$q1" | grep -c .)"
[ -n "$q1" ] && echo "$q1"
echo "[2] Cuentas con UID 0 distintas de root:"
q2=$(awk -F: '$3 == 0 && $1 != "root" {print $1}' /etc/passwd)
echo "Total: $(echo "$q2" | grep -c .)"
[ -n "$q2" ] && echo "$q2"
echo "[3] Cuentas sin contraseña en /etc/shadow:"
q3=$(awk -F: '$2 == "" {print $1}' /etc/shadow)
echo "Total: $(echo "$q3" | grep -c .)"
[ -n "$q3" ] && echo "$q3"
echo "[4] Archivos SUID/SGID en /srv/datos:"
q4=$(find /srv/datos -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null)
echo "Total: $(echo "$q4" | grep -c .)"
[ -n "$q4" ] && echo "$q4"
} >> "$LOG"
