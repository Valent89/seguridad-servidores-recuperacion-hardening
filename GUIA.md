# Proyecto de seguridad de servidores

## Recuperación legítima de acceso, endurecimiento (hardening) y solución del error de unidad de red

Guía profesional y técnica en español. Enfoque 100 % defensivo y autorizado.
Ejemplo genérico en todo el documento: el servidor se llama `\\SERVIDOR` y la carpeta compartida `\\SERVIDOR\CARPETA`. Sustituye esos nombres por los de tu laboratorio o de tu organización solo si tienes autorización.

> **Regla de oro:** nada de bypass, cracking, robo de contraseñas ni acceso sin permiso. Si el equipo no es tuyo, primero autorización escrita del dueño. Todo lo demás viene después.

---

## Resumen ejecutivo

Caso típico de proyecto escolar y de la vida real: el dueño de un servidor formateó su computadora por un virus y olvidó el usuario y la contraseña de administración. Además, al conectar una laptop aparece el error de Windows «Restaurar conexiones de red: ya se está utilizando el nombre del dispositivo local» al reconectar la unidad Z:.

Este proyecto resuelve ambas cosas por la vía correcta:

1. **Autorización e inventario** antes de tocar nada.
2. **Respaldo** del estado actual, aunque no haya acceso completo.
3. **Recuperación legítima de acceso**: administrador del dominio, consola física, cuenta de emergencia documentada o proveedor/fabricante. Nunca herramientas de «romper» contraseñas.
4. **Cambio de todas las contraseñas** y revisión de malware.
5. **Hardening** de Windows Server: actualizaciones, firewall, SMB, RDP, cuentas privilegiadas, MFA y auditoría.
6. **Respaldos 3-2-1**, monitoreo y plan de respuesta a incidentes.
7. **Error de unidad Z:** explicado y resuelto paso a paso: letra ocupada, `net use`, credenciales guardadas, DNS/SMB y permisos.

Resultado esperado: servidor recuperado, documentado y más seguro que antes del incidente, con evidencia para entregar al maestro o al cliente.

---

## 1. Planteamiento del problema

### 1.1 Situación

- Un servidor guarda carpetas compartidas que varias computadoras usan como unidad de red (por ejemplo, Z:).
- La computadora del dueño se formateó por un virus.
- Se perdió el usuario y la contraseña de administración del servidor.
- Al conectar otra laptop, Windows no restaura la unidad Z: y muestra que el nombre del dispositivo local ya está en uso.

### 1.2 Riesgos si se actúa mal

- Perder datos por formatear o «reparar» sin respaldo.
- Bloquear cuentas por intentos repetidos de contraseña.
- Dejar el servidor expuesto a internet (RDP/SMB abiertos) y sufrir ransomware.
- Problemas legales o escolares por acceder a un equipo sin autorización.

### 1.3 Objetivos del proyecto

| Objetivo | Cómo se demuestra |
|---|---|
| Recuperar acceso de forma legítima | Acta de autorización + registro de cambios |
| Dejar el servidor seguro | Checklist de hardening firmado |
| Que no se repita | Respaldos 3-2-1 + cuenta de emergencia en sobre cerrado/gestor |
| Resolver la unidad Z: | Captura de la unidad conectada y comandos usados |
| Documentar para el maestro | Este documento + bitácora de evidencias |

---

## 2. Autorización: el paso que no se salta

Antes de cualquier comando, consigue por escrito (correo o formato firmado):

- Nombre del dueño y del responsable técnico.
- Qué equipo es (nombre genérico, ubicación, número de serie si aplica).
- Alcance: qué se puede hacer (recuperar acceso, cambiar contraseñas, actualizar, respaldar) y qué no.
- Ventana de trabajo: día y hora, para no interrumpir a los usuarios.
- Qué hacer si se encuentra malware o datos sensibles: detener y avisar.

Sin autorización, el proyecto se queda en teoría y laboratorio. Con autorización, todo lo que sigue es administración legítima.

**Laboratorio recomendado para la escuela:** una máquina virtual con Windows Server de evaluación o Windows 10/11 Pro, red interna (host-only), una carpeta compartida de prueba y usuarios ficticios. Nunca practiques con datos reales de personas.

---

## 3. Inventario antes de tocar

Anota en una tabla (sin contraseñas):

- Nombre del servidor, sistema operativo y versión.
- ¿Está en dominio (Active Directory) o grupo de trabajo?
- Carpetas compartidas y quién las usa.
- Servicios importantes: archivos, impresión, base de datos, respaldos.
- Direcciones IP, puerta de enlace y DNS (si se conocen).
- Último respaldo conocido: fecha, medio y dónde está.
- Cuentas que se recuerdan (solo nombres, nunca claves en papel suelto).

Comandos de inventario en una computadora cliente (CMD). Qué debes ver: nombre del equipo, usuario actual y conexiones de red existentes.

```bat
hostname
whoami
ipconfig /all
net use
```

En PowerShell:

```powershell
Get-ComputerInfo | Select-Object CsName, WindowsProductName, WindowsVersion
Get-SmbMapping
Test-NetConnection SERVIDOR -Port 445
```

Qué debes ver en `Test-NetConnection`: `TcpTestSucceeded : True` si el servidor responde por SMB (puerto 445). Si es `False`, hay problema de red, firewall o el servidor está apagado: no es problema de contraseña todavía.

---

## 4. Respaldo antes de recuperar

Aunque no tengas la contraseña de administrador, protege lo que exista:

1. Si hay acceso de lectura a las carpetas compartidas, copia lo crítico a un disco externo.
2. Si el servidor es virtual, toma una instantánea (snapshot) antes de cambios.
3. Si hay discos con datos y el sistema no arranca, valora imagen de disco con autorización, sin modificar el original.
4. Etiqueta el respaldo con fecha y guárdalo desconectado (contra ransomware).

Regla: **ningún cambio irreversible sin respaldo o sin autorización expresa de asumir el riesgo.**

---

## 5. Recuperación legítima de acceso

Elige la vía que aplique. Todas son oficiales y auditables.

### 5.1 Si el servidor está en dominio (Active Directory)

- Un administrador del dominio restablece la contraseña de la cuenta o crea una cuenta administradora nueva.
- Se revisan grupos privilegiados: Domain Admins, Administrators locales.
- Se documenta quién autorizó y quién ejecutó.

Esto es lo más limpio: no se «rompe» nada, se administra.

### 5.2 Consola física y cuenta de emergencia

- Acceso físico autorizado a la consola del servidor (teclado/pantalla o iLO/iDRAC/IPMI del fabricante).
- Cuenta administradora local de emergencia (break-glass) si la organización la documentó: se usa una vez, se cambia la contraseña y se vuelve a guardar en gestor/sobre cerrado.
- Si no existe, el fabricante y el soporte oficial indican el procedimiento para ese modelo, con prueba de propiedad.

### 5.3 Proveedor o soporte oficial

- Servidor rentado o en la nube: el proveedor restablece acceso tras verificar identidad del titular.
- Equipo con garantía: soporte del fabricante con factura/prueba de propiedad.

### 5.4 Lo que NO se hace

- No usar programas de «quitar contraseña» de origen dudoso: suelen traer malware y destruyen la confianza del proyecto.
- No adivinar contraseñas ni probar listas: bloquea cuentas y puede ser delito.
- No conectar el servidor a internet «para probar» con RDP abierto.

Para el reporte escolar, esta sección es la que demuestra criterio profesional: recuperación = identidad verificada + autorización + registro.

---

## 6. Ya con acceso: cambio de contraseñas y revisión de malware

1. Cambia la contraseña de administrador y de toda cuenta privilegiada.
2. Desactiva o elimina cuentas desconocidas o que ya no se usen.
3. Revisa usuarios locales y grupos:

```bat
net user
net localgroup Administradores
```

Qué debes ver: solo cuentas conocidas. Toda cuenta extraña se investiga antes de borrarla (puede ser de un servicio).

4. Escaneo completo con el antivirus actualizado (Microsoft Defender u otro corporativo). En PowerShell, como administrador:

```powershell
Update-MpSignature
Start-MpScan -ScanType FullScan
Get-MpThreatDetection
```

Qué debes ver: escaneo terminado y, si hubo amenazas, su estado de remediación. Si el malware tocó el servidor, trata todas las contraseñas como comprometidas y cámbialas desde un equipo limpio.

5. Revisa tareas programadas y servicios raros, inicios de sesión recientes y carpetas compartidas que no reconozcas:

```powershell
Get-SmbShare
Get-LocalUser
Get-LocalGroupMember Administradores
```

---

## 7. Hardening de Windows Server

Endurecer = reducir la superficie de ataque sin romper el trabajo diario. Aplica por capas y prueba después de cada cambio.

### 7.1 Actualizaciones

- Windows Update al día, con reinicio en ventana de mantenimiento.
- Actualiza también firmware, antivirus y aplicaciones del servidor.
- Nada de sistemas fuera de soporte expuestos a la red.

### 7.2 Firewall

- Firewall de Windows activado en todos los perfiles.
- Solo puertos necesarios, solo desde la red interna.
- SMB (445) y RDP (3389) **nunca** abiertos a internet.

```powershell
Get-NetFirewallProfile | Select-Object Name, Enabled
Get-NetFirewallRule -Enabled True | Select-Object DisplayName, Direction, Action | Sort-Object DisplayName
```

Qué debes ver: perfiles habilitados y reglas conocidas. Regla desconocida que abre puertos = se investiga.

### 7.3 SMB seguro (carpetas compartidas)

- Desactiva SMBv1 (protocolo viejo e inseguro):

```powershell
Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol, EnableSMB2Protocol, RequireSecuritySignature
```

Qué debes ver: `EnableSMB1Protocol : False`. Si está en `True`, como administrador y tras probar compatibilidad:

```powershell
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
```

- Permisos por grupos, no por personas sueltas; mínimo privilegio: lectura para quien solo consulta, escritura solo para quien la necesita.
- Nada de compartir la raíz del disco ni carpetas con «Todos: control total».

### 7.4 RDP seguro (escritorio remoto)

- Solo si se necesita; si no, desactívalo.
- Acceso solo por VPN o red interna, con autenticación a nivel de red (NLA).
- Limita qué usuarios pueden entrar por RDP; administradores con MFA si la organización lo soporta.
- Bloqueo tras intentos fallidos y contraseñas largas.

### 7.5 Cuentas privilegiadas y contraseñas

- Una cuenta administradora por persona, separada de la cuenta de uso diario.
- Contraseñas largas (frases de paso), únicas, en gestor de contraseñas.
- Cuenta de emergencia (break-glass) documentada y probada.
- Desactiva la cuenta de invitado y renombra o desactiva cuentas por defecto si la política lo indica, sin romper servicios.

### 7.6 MFA

- Segundo factor para administradores, VPN, correo y paneles del proveedor.
- Si Windows Server local no lo trae de fábrica, se apoya en la solución de la organización (dominio, VPN, proveedor de identidad).

### 7.7 Auditoría y registros

- Activa auditoría de inicios de sesión y de cambios en cuentas.
- Revisa el Visor de eventos tras el incidente: inicios fallidos, cuentas creadas, servicios instalados.
- Guarda los registros fuera del servidor si es posible.

```powershell
wevtutil qe Security /c:20 /rd:true /f:text
```

Qué debes ver: eventos recientes legibles. Útil para la bitácora del proyecto (sin datos personales en el reporte público).

---

## 8. Respaldos 3-2-1

- **3** copias de los datos importantes.
- **2** medios distintos (por ejemplo, disco del servidor + disco externo/NAS).
- **1** copia fuera del sitio o desconectada (contra robo, incendio y ransomware).

Además: respaldo automático programado, prueba de restauración periódica (un respaldo no probado no existe) y versiones anteriores de archivos si aplica. Documenta qué se respalda, cuándo y quién lo verifica.

---

## 9. Monitoreo y mantenimiento

- Revisión semanal: actualizaciones, antivirus, espacio en disco, respaldos correctos.
- Alertas de inicios de sesión fallidos repetidos y de cuentas nuevas.
- Inventario vivo: cambios de hardware, software y responsables.
- Ventana de mantenimiento mensual acordada con los usuarios.

---

## 10. Plan de respuesta a incidentes (versión escolar)

1. **Detectar:** antivirus, usuarios o monitoreo avisan algo raro.
2. **Contener:** desconectar de la red el equipo afectado, sin apagarlo si se necesita evidencia y el procedimiento lo indica.
3. **Avisar:** al dueño/responsable y, si aplica, al maestro o área de sistemas.
4. **Erradicar:** eliminar malware, cambiar contraseñas desde equipo limpio.
5. **Recuperar:** restaurar desde respaldo limpio y verificar.
6. **Aprender:** bitácora de qué pasó, qué se cambió y qué se mejora.

---

## 11. El error de la unidad Z: paso a paso

### 11.1 Qué significa el mensaje

«Restaurar conexiones de red. Error al volver a conectar Z: a `\\SERVIDOR\CARPETA`. Ya se está utilizando el nombre del dispositivo local. No se restauró esta conexión.»

Traducción: Windows intentó reconectar la unidad Z: al iniciar sesión, pero la letra Z: ya está ocupada por otra conexión, un lector, una memoria USB o una conexión fantasma. **No es, de entrada, un problema de contraseña.**

### 11.2 Diagnóstico en CMD

```bat
net use
```

Qué debes ver: lista de conexiones. Busca si Z: aparece con otra ruta o como «No disponible» / «Desconectado».

### 11.3 Solución típica: liberar la letra y reconectar

```bat
net use Z: /delete /y
net use Z: \\SERVIDOR\CARPETA /persistent:yes
```

Qué debes ver: «El comando se completó correctamente.» Luego abre el Explorador y entra a Z:.

Si pide usuario y contraseña, usa **tu** cuenta autorizada. Si la cuenta es del servidor o dominio, a veces se escribe `SERVIDOR\usuario` o `DOMINIO\usuario`, según te indique Sistemas.

### 11.4 Si sigue fallando: credenciales guardadas

Windows puede guardar una contraseña vieja. Abre **Administrador de credenciales** > Credenciales de Windows y elimina solo la entrada del servidor afectado; luego reconecta y escribe la contraseña actual. No borres credenciales que no reconozcas sin preguntar.

Por comandos, para ver conexiones y credenciales de red guardadas:

```bat
cmdkey /list
```

Qué debes ver: lista de destinos guardados. Borrar una entrada concreta (solo la del servidor del problema):

```bat
cmdkey /delete:SERVIDOR
```

### 11.5 Si no llega al servidor: DNS y SMB

```bat
ping SERVIDOR
nslookup SERVIDOR
Test-NetConnection SERVIDOR -Port 445
```

La última línea es de PowerShell. Interpretación:

- `ping` falla y `nslookup` no resuelve: problema de nombre/DNS o de red. Prueba con la IP que te dé Sistemas: `\\192.168.1.10\CARPETA` (IP de ejemplo).
- Resuelve pero el puerto 445 no responde: servidor apagado, firewall o servicio SMB detenido. Lo revisa el administrador.
- Puerto responde pero pide credenciales en bucle: contraseña cambiada o cuenta bloqueada. No insistas: avisa a Sistemas.

### 11.6 Permisos: compartir vs NTFS

Dos candados deben abrir: permiso de la carpeta compartida **y** permiso NTFS de la carpeta. Si uno dice «sin acceso», no entras aunque la contraseña sea correcta. El administrador revisa ambos y aplica mínimo privilegio por grupos.

### 11.7 Buenas prácticas con unidades de red

- Una letra por carpeta, documentada (Z: = carpeta de trabajo, por ejemplo).
- No mapear con la cuenta de administrador para uso diario.
- Si cambias de laptop, desconecta conexiones viejas antes de mapear de nuevo.
- En la escuela, practica con `\\SERVIDOR\CARPETA` de laboratorio y usuarios ficticios.

---

## 12. Repositorios de apoyo (verificar antes de ejecutar)

Material de estudio y listas de hardening. **Regla:** lee el código antes de ejecutar cualquier script de terceros, pruébalo en laboratorio y nunca lo corras a ciegas en un servidor real.

- Windows Hardening Kit: https://github.com/cosasregistrosvarios/windows-hardening-kit
- Hardening (colección de guías): https://github.com/Rogilio/Hardening

Herramientas OSINT del video que originó este tema, **solo laboratorio autorizado y datos propios o con permiso**:

- Sherlock (nombres de usuario públicos): https://github.com/sherlock-project/sherlock
- theHarvester (fuentes públicas de un dominio): https://github.com/laramies/theHarvester
- SpiderFoot (automatización OSINT): https://github.com/smicallef/spiderfoot

Instalación de ejemplo en laboratorio con pipx:

```bat
py -m pip install --user pipx
py -m pipx ensurepath
pipx install sherlock-project
pipx install theHarvester
pipx install spiderfoot
```

Uso seguro de ejemplo (tu propio usuario y dominios de prueba):

```bat
sherlock tu_usuario
theHarvester -d example.com -b crtsh
spiderfoot -l 127.0.0.1:5001
```

Qué debes ver: resultados solo de fuentes públicas y, en SpiderFoot, su panel local en `http://127.0.0.1:5001`. Si una herramienta pide claves API, usa las tuyas de niveles gratuitos y no las compartas en capturas.

---

## 13. Checklist final del proyecto

- [ ] Autorización escrita del dueño archivada.
- [ ] Inventario del servidor y carpetas compartidas.
- [ ] Respaldo previo y respaldo 3-2-1 funcionando, con prueba de restauración.
- [ ] Acceso recuperado por vía legítima y registrado.
- [ ] Contraseñas privilegiadas cambiadas; cuentas desconocidas resueltas.
- [ ] Escaneo antivirus completo sin amenazas activas.
- [ ] Windows y aplicaciones actualizados.
- [ ] Firewall activo; SMB/RDP no expuestos a internet; SMBv1 desactivado.
- [ ] Permisos por grupos con mínimo privilegio.
- [ ] MFA donde aplique y cuenta de emergencia documentada.
- [ ] Auditoría activada y registros revisados.
- [ ] Unidad Z: conectada y documentada; error explicado en el reporte.
- [ ] Bitácora de cambios y evidencias sin datos personales.
- [ ] Plan de mantenimiento y respuesta a incidentes entregado.

---

## 14. Conclusión

La lección del proyecto no es «cómo entrar sin contraseña», sino cómo un profesional recupera un servidor sin perder datos ni romper la ley: autorización, respaldo, recuperación legítima, endurecimiento y documentación. El error de la unidad Z: enseña lo mismo a pequeña escala: diagnosticar antes de adivinar contraseñas. Con respaldos 3-2-1, MFA y una cuenta de emergencia bien guardada, el próximo formateo por virus será un trámite, no una crisis.

---

*Documento de estudio con ejemplos genéricos. No contiene nombres reales de servidores, cuentas ni datos personales. Adapta cada paso a la política de tu escuela u organización.*
