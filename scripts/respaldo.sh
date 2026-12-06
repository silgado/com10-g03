#!/bin/bash
# /usr/local/sbin/respaldo.sh · grupo 03
DESTINO="/respaldo"
FECHA=$(date '+%Y%m%d_%H%M%S')
ARCHIVO="${DESTINO}/datos_${FECHA}.tar.gz"
tar --acls -czpf "$ARCHIVO" /srv/datos 2>/dev/null
ls -1t "${DESTINO}"/datos_*.tar.gz 2>/dev/null | tail -n +5 | xargs -r rm -f
echo "Respaldo creado: $ARCHIVO"
