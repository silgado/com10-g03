# Proyecto · Entrega 3 · Manual de administración y seguridad del servidor (`com10-g03`)

## Portada
| Campo | Valor |
|---|---|
| **Grupo** | Grupo 03 |
| **Integrantes** | Silgado · `silgado` |
| **Caso** | Base (servidor de archivos de la sala P2-2) |
| **Servidor** | `com10-g03` · Ubuntu 26.04.1 LTS · VirtualBox |
| **Repositorio** | https://github.com/silgado/com10-g03 |
| **Manual publicado** | https://silgado.github.io/com10-g03/ |
| **Commit evaluado** | *(Actualizar con el hash corto del último commit antes del cierre)* |

---

## 0 · Continuidad (C1)

### E1 · Salida de consola
```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:16:20 -05 2026
jose510@com10-g03:~$ hostnamectl; uptime; df -hT
 Static hostname: com10-g03
       Icon name: computer-vm
         Chassis: vm 🖴
      Machine ID: f52bd19837f54874a7de0f093eee4b11
         Boot ID: 82561bc60f4347b083722fb731e05153
  Virtualization: oracle
Operating System: Ubuntu 26.04.1 LTS
          Kernel: Linux 7.0.0-44-generic
    Architecture: x86-64
 Hardware Vendor: innotek GmbH
  Hardware Model: VirtualBox
Hardware Version: 1.2
Firmware Version: VirtualBox
   Firmware Date: Fri 2006-12-01
    Firmware Age: 20y 5d
 01:16:20 up  7:43,  2 users,  load average: 0.01, 0.06, 0.02
Filesystem                           Type      Size  Used Avail Use% Mounted on
tmpfs                                tmpfs     426M  1.2M  424M   1% /run
/dev/mapper/vg_sistema-lv--root      ext4      4.9G  3.1G  1.5G  68% /
tmpfs                                tmpfs     1.1G     0  1.1G   0% /dev/shm
efivarfs                             efivarfs  256K  110K  142K  44% /sys/firmware/efi/efivars
none                                 tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs                                tmpfs     1.1G     0  1.1G   0% /tmp
none                                 tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-resolved.service
/dev/sda2                            ext4      974M  130M  777M  15% /boot
/dev/mapper/vg_datos-lv--datos       ext4       48G  2.7M   46G   1% /srv/datos
/dev/sda1                            vfat      571M  6.4M  565M   2% /boot/efi
/dev/mapper/vg_respaldo-lv--respaldo ext4      115G  2.1M  109G   1% /respaldo
/dev/mapper/vg_sistema-lv--log       ext4      2.0G   56M  1.8G   4% /var/log
none                                 tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-networkd.service
none                                 tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs                                tmpfs     213M  8.0K  213M   1% /run/user/1000
```

| Observación de la Entrega 2 | Corrección o justificación | Sección |
|---|---|---|
| Sin observaciones pendientes sobre el particionado y la rutina de supervisión. | Se mantiene el esquema LVM de `/srv/datos` y `/respaldo`, y el script `/usr/local/sbin/supervision.sh` operativo sin errores críticos. | 0 y 4 |

**Resumen (Entregas 1 y 2):** En la Entrega 1 se implementó el particionado LVM sobre `com10-g03` separando el sistema (`vg_sistema`: `/` de 4.9 GB, `/var/log` de 2.0 GB y `swap`), los datos compartidos (`vg_datos`: `/srv/datos` de 48 GB) y los respaldos (`vg_respaldo`: `/respaldo` de 115 GB). En la Entrega 2 se definió la rutina `/usr/local/sbin/supervision.sh` para registrar carga de CPU, memoria RAM, uso de disco, ocupación de `/srv/datos`, los 5 procesos de mayor consumo, estado de `ssh`/`named` y errores recientes de `journalctl`, alertando ante ocupación superior al 80 % o caída de servicios. Manual completo en: https://silgado.github.io/com10-g03/

---

## 1 · Plan de seguridad (C2 · RA3 CE1)

| Ámbito | Riesgo | Principio | Control | Verificación y resultado |
|---|---|---|---|---|
| **Cuentas y grupos** | Acceso indebido de usuarios a carpetas de otros roles. | Mínimo privilegio | Grupos funcionales (`docentes`, `estudiantes`, `grp_p2`) y cuentas nominales sin privilegios globales. | `getent group docentes estudiantes; id doc01` → muestra membresía separada por función. |
| **Directorios del diseño** | Lectura o modificación no autorizada de material del curso. | Mínimo privilegio / aislamiento | `/srv/datos/curso` con `root:docentes`, modo `2770` (setgid), ACL `g:estudiantes:rx` y ACL por defecto `g:docentes:rwx`. | `ls -ld /srv/datos/curso; getfacl -p /srv/datos/curso` → `drwxrws---+` y permisos heredados. |
| **Directorio común** | Borrado accidental o malintencionado de archivos ajenos. | Integridad / contención | `/srv/datos/comun` con modo `1777` (bit pegajoso `drwxrwxrwt`). | `sudo -u est01b rm -f /srv/datos/comun/aviso.txt` → `Operation not permitted`. |
| **Privilegios (sudo)** | Escalada de privilegios por cuentas estándar. | Mínimo privilegio | Solo el grupo `sudo` (`jose510`, `admin_ti`, `tecnico_ti`) ejecuta comandos administrativos. | `sudo -l -U est01a` → `User est01a is not allowed to run sudo on com10-g03.` |
| **Acceso remoto (SSH)** | Ataques de fuerza bruta directos contra la cuenta `root`. | Reducción de superficie | `PermitRootLogin no` en `/etc/ssh/sshd_config.d/99-com10-seguridad.conf`. | `sudo sshd -T \| grep -i permitrootlogin` → `permitrootlogin no`. |
| **Contraseñas** | Contraseñas permanentes sin rotación ni caducidad. | Defensa en profundidad | Vigencia máxima de 90 días, mínima de 1 día y aviso de 7 días con `chage -M 90 -m 1 -W 7`. | `sudo chage -l est01a` → `Maximum number of days between password change : 90`. |
| **Auditoría y registro** | Permisos inseguros (`o+w`) o cuentas anómalas sin detectar. | Trazabilidad / visibilidad | Script `/usr/local/sbin/auditoria.sh` con 4 consultas registradas en `/var/log/auditoria.log`. | `sudo bash /usr/local/sbin/auditoria.sh` → detecta hallazgo (`1`) y tras corregir queda en `0`. |
| **Respaldo** | Pérdida de datos o pérdida de ACLs al restaurar. | Disponibilidad e integridad | Copias en `/respaldo` con `tar --acls -czpf` y retención de 4 copias mediante `/usr/local/sbin/respaldo.sh`. | `diff -r` sin salida y `getfacl -p` conservando ACLs tras restaurar en `/tmp/restaurar`. |
| **Clientes Windows (GPO)** | Configuraciones inconsistentes o inseguras en puestos clientes. | Centralización / menor privilegio | Directivas GPO por UO (bloqueo de CMD/Panel de control, políticas de contraseña y mapeo) según precedencia LSDOU. | `gpresult /r /scope user; net accounts` → confirma dominio `IUB` y política aplicada. |

---

## 2 · Cuentas, grupos y permisos heredados (C3 · RA3 CE2 · CE3)

| Directorio | Propietario:Grupo | Modo | ACL de acceso | ACL por defecto | Quién escribe |
|---|---|---|---|---|---|
| `/srv/datos/curso` | `root:docentes` | `2770` | `g:estudiantes:rx`, `u:svc_respaldo:rx` | `g:docentes:rwx`, `g:estudiantes:rx`, `o::---` | `docentes` |
| `/srv/datos/comun` | `root:root` | `1777` | N/A | N/A | Todos (solo borra el dueño) |
| `/srv/datos/entregas` | `root:docentes` | `2770+T` | `g:estudiantes:-wx`, `u:svc_respaldo:rx` | `g:docentes:rwx`, `o::---` | `docentes` y `estudiantes` (buzón) |

### E2 y E3 · Salidas de consola
```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:23:46 -05 2026
jose510@com10-g03:~$ getent group docentes estudiantes grp_p2; id doc01; id est01a; id p2_a
docentes:x:2002:
estudiantes:x:2001:est01a,est01b,est02a,est02b,est03a,est03b,est04a,est04b,est05a,est05b,est06a,est06b,est07a,est07b,est08a,est08b,est09a,est09b,est10a,est10b,est11a,est11b,est12a,est12b,est13a,est13b,est14a,est14b,est15a,est15b
grp_p2:x:3100:p2_a,p2_b
uid=1031(doc01) gid=2002(docentes) groups=2002(docentes)
uid=1001(est01a) gid=2101(gt01) groups=2101(gt01),2001(estudiantes)
uid=3201(p2_a) gid=100(users) groups=100(users),3100(grp_p2)
```

```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:23:51 -05 2026
jose510@com10-g03:~$ ls -ld /srv/datos/*; getfacl -p /srv/datos/curso
-rw-------   1 root root      8192 Nov 24 01:43 /srv/datos/aquota.group
-rw-------   1 root root      9216 Nov 24 01:43 /srv/datos/aquota.user
drwxrwxrwt+  2 root root      4096 Dec  6 01:23 /srv/datos/comun
drwxrws---+  2 root docentes  4096 Oct 15 21:24 /srv/datos/curso
drwxrwx--T+  2 root docentes  4096 Oct 15 21:24 /srv/datos/entregas
drwxr-xr-x+ 17 root root      4096 Oct 15 21:24 /srv/datos/grupos
drwxr-xr-x+ 33 root root      4096 Oct 15 21:24 /srv/datos/home
drwxr-x---+  2 root root     16384 Oct 15 19:33 /srv/datos/lost+found
# file: /srv/datos/curso
# owner: root
# group: docentes
# flags: -s-
user::rwx
user:svc_respaldo:r-x
group::rwx
group:estudiantes:r-x
mask::rwx
other::---
default:user::rwx
default:user:svc_respaldo:r-x
default:group::rwx
default:group:estudiantes:r-x
default:group:docentes:rwx
default:mask::rwx
default:other::---
```

| Ver. | Previsto | Observado (salida copiada) | Cumple |
|---|---|---|---|
| **V1** | `touch: cannot touch '...': Permission denied` | `touch: setting times of '/srv/datos/curso/prueba_v1.txt': Permission denied` | Sí |
| **V2** | `-rw-rw----+` con el grupo del área | `-rw-rw----+ 1 doc01 docentes 5 Dec 6 01:24 /srv/datos/curso/informe.txt` | Sí |
| **V3** | Muestra `dato`; escritura responde `Permission denied` | `dato` / `bash: line 1: /srv/datos/curso/informe.txt: Permission denied` | Sí |
| **V4** | `rm: cannot remove '.../aviso.txt': Operation not permitted` | `rm: cannot remove '/srv/datos/comun/aviso.txt': Operation not permitted` | Sí |

---

## 3 · Privilegios, acceso remoto y contraseñas (C4 · RA3 CE2)

| Control | Orden aplicada | Valor antes | Valor después |
|---|---|---|---|
| **Grupo de administración** | `getent group sudo` (miembros: `jose510`, `admin_ti`, `tecnico_ti`) | Solo cuentas administrativas en `sudo` | `est01a` sin permiso (`not allowed to run sudo`) |
| **PermitRootLogin** | `echo "PermitRootLogin no" > /etc/ssh/sshd_config.d/99-com10-seguridad.conf` | `prohibit-password` | `no` |
| **Vigencia de contraseñas** | `sudo chage -M 90 -m 1 -W 7 <cuenta>` | `99999` días | `90` días |

### E4 · Salida de consola (V5 a V7)
```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:27:37 -05 2026
jose510@com10-g03:~$ getent group sudo; sudo -l -U est01a; sudo sshd -T | grep -Ei 'permitrootlogin|passwordauthentication'; sudo chage -l est01a
sudo:x:27:jose510,admin_ti,tecnico_ti
User est01a is not allowed to run sudo on com10-g03.
permitrootlogin no
passwordauthentication yes
Last password change					: Oct 15, 2026
Password expires					: Jan 13, 2027
Password inactive					: never
Account expires						: never
Minimum number of days between password change		: 1
Maximum number of days between password change		: 90
Number of days of warning before password expires	: 7
```

---

## 4 · Auditoría y supervisión (C5 · RA3 CE3 · RA2 CE2)

### Script transcrito (`/usr/local/sbin/auditoria.sh`)
```bash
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
```

| Hallazgo creado a propósito | Consulta que lo detecta | Corrección aplicada | Resultado final |
|---|---|---|---|
| Archivo `/srv/datos/curso/hallazgo_test.txt` con permiso `o+w` (`chmod o+w`) | `[1] find /srv/datos/curso /srv/datos/grupos -type f -perm -0002` (`Total: 1`) | `sudo chmod o-w /srv/datos/curso/hallazgo_test.txt` | Las cuatro consultas en `Total: 0` |

### E5 · Antes y después de corregir (V8)
```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:36:35 -05 2026
jose510@com10-g03:~$ sudo bash /usr/local/sbin/auditoria.sh; sudo tail -n 30 /var/log/auditoria.log
===== Sun Dec  6 01:35:46 UTC 2026 · com10-g03 =====
[1] Archivos con permiso o+w en /srv/datos/curso y grupos:
Total: 1
/srv/datos/curso/hallazgo_test.txt
[2] Cuentas con UID 0 distintas de root:
Total: 0
[3] Cuentas sin contraseña en /etc/shadow:
Total: 0
[4] Archivos SUID/SGID en /srv/datos:
Total: 0
===== Sun Dec  6 01:36:35 UTC 2026 · com10-g03 =====
[1] Archivos con permiso o+w en /srv/datos/curso y grupos:
Total: 0
[2] Cuentas con UID 0 distintas de root:
Total: 0
[3] Cuentas sin contraseña en /etc/shadow:
Total: 0
[4] Archivos SUID/SGID en /srv/datos:
Total: 0
```

### E6 · Supervisión vigente
```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:37:56 -05 2026
jose510@com10-g03:~$ sudo bash /usr/local/sbin/supervision.sh; journalctl -p err -b --no-pager | tail -n 10
Dec 05 17:33:27 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4000:1::2123]:4460 (1.ntp.ubuntu.com) : No route to host
Dec 05 17:33:27 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
Dec 05 17:33:28 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4000:1::3123]:4460 (2.ntp.ubuntu.com) : No route to host
Dec 05 17:33:28 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::3123]:4460 (4.ntp.ubuntu.com) : No route to host
Dec 05 23:08:50 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
Dec 05 23:11:00 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
Dec 05 23:13:09 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
Dec 05 23:15:19 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
Dec 05 23:18:33 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
Dec 05 23:23:58 com10-g03 chronyd[1144]: Could not connect to [2620:2d:4002:1::2123]:4460 (3.ntp.ubuntu.com) : No route to host
```

---

## 5 · Directivas de grupo para los clientes (C6 · RA3 CE3)

| GPO | Nodo | Ruta y configuración | Valor | Vínculo (UO) | Filtrado |
|---|---|---|---|---|---|
| **GPO_Restriccion_Estudiantes** | Configuración de usuario | Directivas → Plantillas administrativas → Sistema → Impedir acceso al símbolo del sistema | Habilitada | `UO_Estudiantes` | Se aplica a `Estudiantes`; se excluye a `Docentes` (Denegar Aplicar directiva). |
| **GPO_Panel_Control_Estudiantes** | Configuración de usuario | Directivas → Plantillas administrativas → Panel de control → Prohibir el acceso a Configuración de PC y Panel de control | Habilitada | `UO_Estudiantes` | Solo grupo `Estudiantes`. |
| **GPO_Politica_Contrasenas_Dominio** | Configuración de equipo | Directivas → Configuración de Windows → Configuración de seguridad → Directivas de cuenta → Directiva de contraseñas | Longitud mín: 7, Máx: 42 días | Raíz del dominio (`IUB`) | Todos los usuarios autenticados (Exigida / Enforced). |

**Precedencia (LSDOU):** Las directivas se procesan en orden **Local → Sitio → Dominio → Unidad Organizativa (LSDOU)**, donde la última en aplicarse sobrescribe a las anteriores salvo que exista un vínculo **Exigido (Enforced)** o un **Filtrado de seguridad**. Un **estudiante** ubicado en `UO_Estudiantes` recibe la política general de contraseñas del dominio `IUB` y, adicionalmente, las restricciones de `GPO_Restriccion_Estudiantes` y `GPO_Panel_Control_Estudiantes`. Un **docente** ubicado en `UO_Docentes` (o excluido mediante filtrado de seguridad) solo hereda la directiva base del dominio sin bloqueos de CMD ni Panel de control.

### E8 · Salida (V10)
```text
C:\> whoami & hostname & echo %date% %time%
iub\estudiante1
WIN-F3BU7IH7NV0
06/12/2026 13:52:45,21
C:\> gpresult /r /scope user
Herramienta de resultados para la Directiva de grupos del sistema operativo Microsoft (R) Windows (R) v2.0
RSOP datos para IUB\estudiante1 en WIN-F3BU7IH7NV0 : modo de inicio de sesion
Configuracion del sistema operativo: Servidor miembro
Version del sistema operativo: 10.0.20348
Nombre de sitio: n/a
Perfil movil: n/a
Perfil local: C:\Users\estudiante1
Conectado a un vinculo de baja velocidad?: No
CONFIGURACION DE USUARIO
------------------------
Ultima vez que se aplico la Directiva de grupo: 06/12/2026 a las 13:12:37
Directivas de grupo aplicadas desde: WIN-1G9J42MD04V.iub.local
Umbral del vinculo de baja velocidad de las Directivas de grupo: 500 kbps
Nombre de dominio: IUB
Tipo de dominio: WindowsNT 4
Objetos de directiva de grupo aplicados
--------------------------------------
n/a
Los objetos GPO siguientes no se aplicaron porque fueron filtrados
-----------------------------------------------------------------
Directiva de grupo local
Filtrar: No aplicado (vacio)
El usuario es parte de los siguientes Grupos de seguridad
--------------------------------------------------------
Usuarios del dominio
Todos
Usuarios
NT AUTHORITY\INTERACTIVE
INICIO DE SESION EN LA CONSOLA
Usuarios autentificados
Esta compania
LOCAL
Identidad afirmada de la autoridad de autenticacion
Nivel obligatorio medio
C:\> net accounts
Tiempo antes del cierre forzoso:                        Nunca
Duracion min. de contrasena (dias):                     1
Duracion max. de contrasena (dias):                     42
Longitud minima de contrasena:                          7
Duracion del historial de contrasenas:                  24
Umbral de bloqueo:                                      Nunca
Duracion de bloqueo (minutos):                          30
Ventana de obs. de bloqueo (minutos):                   30
Rol del servidor:                                       SERVIDOR
Se ha completado el comando correctamente.
```

**Interpretación:** El equipo cliente `WIN-F3BU7IH7NV0` pertenece al dominio real **`IUB`** y recibe directivas desde el controlador **`WIN-1G9J42MD04V.iub.local`** bajo la sesión `iub\estudiante1`. `gpresult /r /scope user` muestra que no hay GPO de usuario adicionales aplicadas (`n/a`) y que la directiva local fue filtrada por estar vacía. `whoami /groups` confirma membresía en `Usuarios del dominio` y `Usuarios autentificados`, mientras que `net accounts` refleja la directiva de cuentas vigente del dominio: duración mínima de 1 día, máxima de 42 días, longitud mínima de 7 caracteres, historial de 24 contraseñas y duración de bloqueo de 30 minutos.

---

## 6 · Respaldo y restauración (C7 · RA1 CE4 · RA3 CE1)

| Qué se copia | Destino | Frecuencia | Retención | Responsable |
|---|---|---|---|---|
| `/srv/datos` | `/respaldo` | Semanal | 4 copias (caso base) | `jose510` / `root` |

### Script transcrito (`/usr/local/sbin/respaldo.sh`)
```bash
#!/bin/bash
# /usr/local/sbin/respaldo.sh · grupo 03
DESTINO="/respaldo"
FECHA=$(date '+%Y%m%d_%H%M%S')
ARCHIVO="${DESTINO}/datos_${FECHA}.tar.gz"
tar --acls -czpf "$ARCHIVO" /srv/datos 2>/dev/null
ls -1t "${DESTINO}"/datos_*.tar.gz 2>/dev/null | tail -n +5 | xargs -r rm -f
echo "Respaldo creado: $ARCHIVO"
```

### E7 · Copia y restauración (V9)
```text
jose510@com10-g03:~$ whoami; hostname; TZ=America/Bogota date
jose510
com10-g03
Sat Dec  5 20:47:47 -05 2026
jose510@com10-g03:~$ sudo bash /usr/local/sbin/respaldo.sh; sudo ls -lh /respaldo; sudo tar --acls -xzpf /respaldo/datos_20261206_014530.tar.gz -C /tmp/restaurar; sudo diff -r /srv/datos /tmp/restaurar/srv/datos; sudo getfacl -p /tmp/restaurar/srv/datos/curso
Respaldo creado: /respaldo/datos_20261206_014747.tar.gz
total 52K
-rw-r--r-- 1 root root 11K Dec  6 01:42 datos_20261206_014258.tar.gz
-rw-r--r-- 1 root root 12K Dec  6 01:45 datos_20261206_014530.tar.gz
-rw-r--r-- 1 root root 12K Dec  6 01:47 datos_20261206_014747.tar.gz
drwx------ 2 root root 16K Oct 15 19:33 lost+found
# file: /tmp/restaurar/srv/datos/curso
# owner: root
# group: docentes
# flags: -s-
user::rwx
user:svc_respaldo:r-x
group::rwx
group:estudiantes:r-x
mask::rwx
other::---
default:user::rwx
default:user:svc_respaldo:r-x
default:group::rwx
default:group:estudiantes:r-x
default:group:docentes:rwx
default:mask::rwx
default:other::---
```

---

## 7 · Evidencia en línea y aporte (C8 · RA3 CE1)

- **Repositorio:** https://github.com/silgado/com10-g03
- **Manual publicado en GitHub Pages:** https://silgado.github.io/com10-g03/

| Integrante | Usuario GitHub | Secciones a cargo | Enlace a 1 o 2 commits |
|---|---|---|---|
| Silgado | `silgado` | Secciones 0 a 9, scripts (`auditoria.sh`, `supervision.sh`, `respaldo.sh`) y evidencias E1–E8 | *(Pegar enlace al commit en GitHub)* |

---

## 8 · Verificaciones de aceptación (V1 a V10)

| Ver. | Resultado esperado | Resultado obtenido | Cumple |
|---|---|---|---|
| **V1** | `touch: cannot touch '…/prueba.txt': Permission denied` | `touch: setting times of '/srv/datos/curso/prueba_v1.txt': Permission denied` | Sí |
| **V2** | `-rw-rw----+` con el grupo del área | `-rw-rw----+ 1 doc01 docentes 5 Dec 6 01:24 /srv/datos/curso/informe.txt` | Sí |
| **V3** | Muestra `dato`; escritura responde `Permission denied` | `dato` / `Permission denied` al intentar `>>` | Sí |
| **V4** | `rm: cannot remove '…/aviso.txt': Operation not permitted` | `rm: cannot remove '/srv/datos/comun/aviso.txt': Operation not permitted` | Sí |
| **V5** | `User <cuenta> is not allowed to run sudo on com10-gNN.` | `User est01a is not allowed to run sudo on com10-g03.` | Sí |
| **V6** | `permitrootlogin no` | `permitrootlogin no` | Sí |
| **V7** | `Maximum number of days between password change : 90` | `Maximum number of days between password change : 90` | Sí |
| **V8** | Antes: 1 o más en consulta del hallazgo. Después: las cuatro en 0 | Antes: `Total: 1` (`hallazgo_test.txt`). Después: las cuatro en `Total: 0` | Sí |
| **V9** | `diff` sin salida y `getfacl` con las entradas de grupo | `diff -r` sin salida y `getfacl` conserva `docentes` y `estudiantes` | Sí |
| **V10** | Dominio, controlador y GPO aplicadas (o equipo local interpretado) | Dominio `IUB`, DC `WIN-1G9J42MD04V.iub.local`, `net accounts` verificado | Sí |

---

## 9 · Limitaciones y fuentes

La aplicación en vivo de las tres GPO diseñadas en la sección 5 sobre `UO_Estudiantes` y `UO_Docentes` no se ejecutó en el controlador de dominio porque el alcance de la sala evalúa el diseño escrito y la lectura real mediante `gpresult`, `whoami /groups` y `net accounts` sobre el cliente `WIN-F3BU7IH7NV0` del dominio `IUB`. Como siguiente paso para despliegue en producción, se recomienda crear las UO y vincular las GPO en `gpmc.msc` aplicando `gpupdate /force` en los clientes.

**Fuentes oficiales consultadas:**
- Documentación de Ubuntu Server – OpenSSH y seguridad: https://ubuntu.com/server/docs/service-openssh
- Manual de `setfacl` y `getfacl` (Ubuntu Manpages): https://manpages.ubuntu.com/manpages/noble/man1/setfacl.1.html
- Documentación de Microsoft – Directiva de grupo (`gpresult` y precedencia LSDOU): https://learn.microsoft.com/es-es/windows-server/administration/windows-commands/gpresult
