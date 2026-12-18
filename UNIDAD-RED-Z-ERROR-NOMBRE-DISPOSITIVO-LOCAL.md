# Unidad de red Z: «Ya se está utilizando el nombre del dispositivo local»

> Guía práctica en español, con un ejemplo de la vida real, diagnóstico y solución en Windows (CMD y PowerShell) y el equivalente en Linux.
>
> **Privacidad:** todos los nombres de esta guía son genéricos (`SERVIDOR`, `CARPETA`, `DOMINIO`, `usuario`). Nunca publiques el nombre real de un servidor de tu trabajo, una IP interna, un usuario ni una contraseña en GitHub, en una captura de pantalla o en un foro.

## 1. Ejemplo de la vida real

Es lunes por la mañana. Entras a la oficina, enciendes tu equipo, abres el Explorador de archivos y haces doble clic en la unidad **Z:**, donde normalmente están los documentos compartidos. Windows tarda unos segundos y muestra una X roja. Intentas reconectarla y aparece:

```text
Error de sistema 85.
Ya se está utilizando el nombre del dispositivo local.
```

En inglés el mismo error se ve como:

```text
System error 85 has occurred.
The local device name is already in use.
```

Lo curioso es que a tus compañeros sí les abre la misma carpeta. Eso ya es una pista importante: probablemente el servidor está bien y el problema está **en tu equipo**, en la letra `Z:` que quedó «ocupada» por una conexión anterior.

## 2. Explicación simple

Piensa en la letra `Z:` como el número de un casillero. Windows solo permite **una** cosa en cada casillero:

- una unidad de red (por ejemplo `\\SERVIDOR\CARPETA`),
- una memoria USB o un disco externo,
- una unidad virtual creada con `subst` o con una herramienta similar,
- o una conexión vieja que Windows todavía recuerda, aunque ya no responda.

Si el casillero `Z:` ya está apartado, Windows no puede guardar otra conexión ahí y por eso dice que «el nombre del dispositivo local ya se está utilizando». No significa que la carpeta se haya borrado ni que el servidor se haya caído: significa que **la letra está ocupada**.

Causas frecuentes:

1. Quedó una conexión de red anterior, desconectada o «fantasma», usando `Z:`.
2. Una memoria USB, un disco externo o un lector de tarjetas tomó la letra `Z:`.
3. Un programa creó una unidad virtual `Z:` con `subst`.
4. La conexión se creó en otra sesión (por ejemplo, como administrador) y tu sesión normal no la puede reutilizar.
5. Una política de grupo (GPO) o un script de inicio de sesión mapea `Z:` a otra ruta.
6. Cambiaste de red (casa, VPN, otra oficina) y la conexión guardada apunta a un servidor que ya no se alcanza.

## 3. Antes de tocar nada

- Cierra los documentos que tengas abiertos desde `Z:`. Al desconectar la unidad, un archivo abierto puede quedar sin guardar.
- Anota a qué ruta apuntaba `Z:` si lo sabes. Si no lo sabes, el diagnóstico del paso siguiente te lo dice.
- No escribas tu contraseña dentro de un comando. Windows te la puede pedir de forma interactiva, y así no queda guardada en el historial de la consola ni en una captura.

## 4. Diagnóstico en Windows

Abre **CMD** o **PowerShell** como tu usuario normal (no hace falta ser administrador para diagnosticar tu propia unidad de red).

### 4.1 Ver qué conexiones de red existen

```bat
net use
```

Esto lista las unidades de red y a qué ruta UNC apunta cada una. Busca la fila de `Z:`: puede decir `OK`, `Desconectado` o `No disponible`. Si `Z:` aparece apuntando a una ruta vieja, ya encontraste al ocupante del casillero.

Para ver el detalle de una sola unidad:

```bat
net use Z:
```

### 4.2 Lo mismo en PowerShell

```powershell
Get-SmbMapping
Get-PSDrive -Name Z
```

`Get-SmbMapping` muestra las unidades SMB de tu sesión y su ruta remota. Si `Z:` no aparece ahí pero el error continúa, sospecha de una unidad virtual (`subst`) o de un dispositivo local.

### 4.3 Revisar si es una unidad virtual con subst

```bat
subst
```

Si la salida muestra algo como `Z:\: => C:\alguna\carpeta`, entonces `Z:` no es una unidad de red: es una carpeta local disfrazada de unidad, y por eso choca con el mapeo de red.

### 4.4 Comprobar si el servidor responde (puerto 445)

SMB, el protocolo de las carpetas compartidas de Windows, usa el puerto **445/TCP**. En PowerShell:

```powershell
Test-NetConnection SERVIDOR -Port 445
```

Interpreta el resultado:

| Resultado | Qué significa | Qué sigue |
|---|---|---|
| `TcpTestSucceeded : True` | El servidor responde en el puerto 445. La red y el servicio SMB están bien. | El problema es local: libera la letra `Z:` y reconecta (sección 5). |
| `TcpTestSucceeded : False` | No se alcanza el servidor o el puerto está filtrado. | Revisa VPN, Wi-Fi/cable, DNS y que estés en la red correcta. No es un problema de la letra. |
| No resuelve el nombre | El nombre `SERVIDOR` no se traduce a una IP. | Prueba `Resolve-DnsName SERVIDOR` y confirma el nombre correcto con tu área de sistemas. |

Comandos de apoyo:

```powershell
Resolve-DnsName SERVIDOR
Test-Path "\\SERVIDOR\CARPETA"
```

`Test-Path` devuelve `True` si la carpeta compartida se alcanza con tus credenciales actuales, sin necesidad de mapear ninguna letra. Si `Test-Path` da `True` pero `Z:` falla, queda confirmado que el problema es solo la letra ocupada.

> Nota: que `ping SERVIDOR` falle no prueba que el servidor esté caído; muchos servidores bloquean ICMP. La prueba que importa para carpetas compartidas es el puerto 445.

## 5. Solución en Windows: liberar Z: y reconectar

### 5.1 Desconectar la conexión que ocupa la letra

En CMD:

```bat
net use Z: /delete /y
```

- `/delete` elimina la conexión de red asociada a `Z:`.
- `/y` responde «sí» automáticamente a la confirmación.

Esto **no borra** ningún archivo del servidor: solo quita el acceso directo (la letra) de tu equipo.

Verifica que la letra quedó libre:

```bat
net use
```

`Z:` ya no debe aparecer en la lista.

### 5.2 Reconectar la unidad

```bat
net use Z: \\SERVIDOR\CARPETA /persistent:yes
```

- `\\SERVIDOR\CARPETA` es la ruta UNC genérica: sustitúyela por la ruta real que te haya dado tu área de sistemas, pero no la publiques.
- `/persistent:yes` hace que Windows recuerde la conexión en los próximos inicios de sesión.

Si necesitas conectarte con otro usuario, indícalo sin escribir la contraseña en el comando; Windows te la pedirá:

```bat
net use Z: \\SERVIDOR\CARPETA /user:DOMINIO\usuario /persistent:yes
```

### 5.3 Equivalente en PowerShell

```powershell
Remove-SmbMapping -LocalPath Z: -Force
New-PSDrive -Name Z -PSProvider FileSystem -Root "\\SERVIDOR\CARPETA" -Persist
```

`-Persist` equivale a `/persistent:yes`. Para comprobar el resultado:

```powershell
Get-SmbMapping -LocalPath Z:
Get-ChildItem Z:\
```

### 5.4 Si el ocupante era una unidad virtual subst

Solo si el paso 4.3 mostró que `Z:` venía de `subst`, elimínala así y después reconecta la unidad de red:

```bat
subst Z: /D
```

### 5.5 Si aun así no se libera

1. Cierra sesión y vuelve a entrar, o reinicia el equipo. Muchas conexiones «fantasma» desaparecen con un inicio limpio.
2. Como prueba temporal, mapea la carpeta en otra letra libre, por ejemplo `Y:`, para seguir trabajando mientras se resuelve `Z:`:

   ```bat
   net use Y: \\SERVIDOR\CARPETA /persistent:no
   ```

3. Revisa el **Administrador de credenciales** de Windows: una credencial vieja o incorrecta para ese servidor puede provocar reconexiones fallidas. Puedes listar los destinos guardados con `cmdkey /list` (no muestra contraseñas, pero aun así no compartas la salida: revela nombres de servidores).
4. Si la unidad se recrea sola con otra ruta al iniciar sesión, probablemente la mapea una GPO o un script de tu organización. En ese caso no pelees con el síntoma: repórtalo a sistemas con la salida de `net use` (tapando nombres reales si la compartes fuera de la empresa).

## 6. Equivalente en Linux

En Linux no hay letras de unidad: la carpeta compartida se monta en una carpeta local (punto de montaje). El «casillero ocupado» equivalente sería un punto de montaje que ya tiene algo montado encima.

### 6.1 Probar la conexión con smbclient

```bash
smbclient //SERVIDOR/CARPETA -U usuario
```

Te pedirá la contraseña de forma interactiva. Para listar los recursos compartidos de un servidor:

```bash
smbclient -L SERVIDOR -U usuario
```

### 6.2 Comprobar el puerto 445

```bash
nc -vz SERVIDOR 445
```

Si `nc` no está instalado, en el propio servidor puedes ver si el servicio SMB escucha con:

```bash
ss -tlnp | grep 445
```

Recuerda: `ss` en tu equipo cliente solo muestra tus conexiones y puertos locales; para saber si el servidor responde, la prueba es `nc` contra el puerto 445.

### 6.3 Montar la carpeta con mount -t cifs

```bash
sudo mkdir -p /mnt/carpeta
sudo mount -t cifs //SERVIDOR/CARPETA /mnt/carpeta -o username=usuario,vers=3.0
```

Te pedirá la contraseña. Comprueba el montaje y desmóntalo cuando termines:

```bash
findmnt /mnt/carpeta
df -h /mnt/carpeta
sudo umount /mnt/carpeta
```

Si el punto de montaje ya estaba ocupado, `findmnt` te dice qué hay montado ahí: es el equivalente linuxero del error 85.

### 6.4 Montaje permanente con fstab (genérico)

Para no escribir la contraseña en `/etc/fstab`, guárdala en un archivo de credenciales protegido:

```bash
sudo nano /etc/samba/credenciales
```

Contenido genérico de ese archivo:

```ini
username=usuario
password=TU_CONTRASENA
```

Protégelo para que solo root lo lea:

```bash
sudo chmod 600 /etc/samba/credenciales
```

Y en `/etc/fstab` agrega una línea genérica como esta:

```fstab
//SERVIDOR/CARPETA /mnt/carpeta cifs credentials=/etc/samba/credenciales,vers=3.0,iocharset=utf8 0 0
```

Prueba sin reiniciar:

```bash
sudo mount -a
```

> Nunca subas a GitHub tu `/etc/fstab` real ni tu archivo de credenciales: ahí sí irían el servidor real y tu contraseña.

## 7. Herramientas tipo Helix y OpenSubst: advertencia

Existen herramientas de terceros que crean unidades virtuales en Windows, del estilo de `subst`, como **OpenSubst** (repositorio en GitHub: <https://github.com/acidstout/OpenSubst>) y otras utilidades conocidas con nombres como **Helix**. Pueden ser útiles en un equipo personal, pero ten en cuenta:

- ⚠️ **No metas credenciales de tu trabajo en herramientas de terceros.** Si una herramienta te pide tu usuario y contraseña de la empresa para mapear una unidad, no se los des: usa las funciones integradas de Windows (`net use`, Explorador de archivos) o lo que indique tu área de sistemas.
- Una unidad virtual creada por estas herramientas puede ser justamente la que ocupa la letra `Z:` y provoca el error 85.
- Descarga solo desde el repositorio oficial del proyecto, revisa qué hace el código o las notas de la versión, y desconfía de copias o «forks» desconocidos que prometan lo mismo.
- En un equipo de trabajo, instalar software no autorizado puede violar las políticas de tu organización, aunque la herramienta sea legítima.

## 8. Seguridad: lo que no debes hacer

- **No expongas el puerto 445 a internet.** SMB es para la red local o para una VPN; publicado en internet es una puerta de entrada clásica para ransomware y ataques de fuerza bruta.
- **No actives SMBv1** para «que conecte». Es un protocolo obsoleto e inseguro; si un servidor solo habla SMBv1, repórtalo y pide que se actualice. Usa SMB 3.x (`vers=3.0` en Linux).
- **No escribas contraseñas en comandos, scripts ni en fstab.** Quedan en el historial, en registros y en copias de seguridad. Deja que el sistema te la pida o usa un archivo de credenciales con permisos `600`.
- **No compartas capturas con nombres reales** de servidores, rutas internas, usuarios o IPs. Para pedir ayuda basta el mensaje de error y la salida de los comandos con los nombres tapados, como en esta guía.
- **No desactives el firewall ni el antivirus** para «probar». Si el puerto 445 está filtrado en la red de la empresa, es una decisión de seguridad: habla con sistemas.
- Aplica el principio de mínimo privilegio: cada usuario debería ver solo las carpetas que necesita, y las cuentas invitadas (guest) en recursos compartidos deben estar deshabilitadas.

## 9. Resumen rápido

```bat
:: 1. Diagnóstico: ¿quién ocupa Z: y responde el servidor?
net use
subst
```

```powershell
Test-NetConnection SERVIDOR -Port 445
```

```bat
:: 2. Solución: liberar la letra y reconectar
net use Z: /delete /y
net use Z: \\SERVIDOR\CARPETA /persistent:yes
```

```bash
# 3. Equivalente en Linux
nc -vz SERVIDOR 445
smbclient //SERVIDOR/CARPETA -U usuario
sudo mount -t cifs //SERVIDOR/CARPETA /mnt/carpeta -o username=usuario,vers=3.0
```

Si el puerto 445 responde y `Test-Path "\\SERVIDOR\CARPETA"` devuelve `True`, el servidor está bien: el error 85 casi siempre se resuelve liberando la letra ocupada y volviendo a mapear la unidad.
