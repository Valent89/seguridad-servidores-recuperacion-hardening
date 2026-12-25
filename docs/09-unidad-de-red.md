# 9. Unidad de red: «ya se está utilizando el nombre del dispositivo local»

```text
Error de sistema 85. Ya se está utilizando el nombre del dispositivo local.
```

**En palabras simples:** la letra `Z:` es como un casillero y solo cabe una cosa. Si ya la ocupa una conexión vieja, una memoria USB o una unidad virtual, Windows no puede guardar ahí la carpeta. Si a tus compañeros sí les abre, el problema casi siempre está en tu equipo, no en el servidor.

## Solución rápida

Cierra los archivos abiertos desde `Z:` y, **como tu usuario normal**:

```bat
net use
net use Z: /delete /y
net use Z: \\SERVIDOR\CARPETA /persistent:yes
```

Borrar la letra **no borra archivos** del servidor. O usa el asistente: [`Reparar-UnidadRed.ps1`](../scripts/README.md#reparar-unidadredps1).

## Si no se arregla, diagnostica

| Comprueba | Comando | Si pasa esto |
|---|---|---|
| Quién usa la letra | `net use` y `subst` | Si es `subst`: `subst Z: /D` |
| Disco o memoria en Z: | Administración de discos | Cambia la letra del disco |
| El servidor responde | `Test-NetConnection SERVIDOR -Port 445` | `False`: red, VPN o servidor apagado |
| El nombre se resuelve | `Resolve-DnsName SERVIDOR` | Falla: revisa DNS con Sistemas |
| La carpeta abre sin letra | `Test-Path \\SERVIDOR\CARPETA` | `True`: solo falla la letra |
| Contraseña vieja guardada | `cmdkey /list` | `cmdkey /delete:SERVIDOR` |

Que `ping` falle no prueba que el servidor esté caído: muchos lo bloquean.

Si la letra vuelve a aparecer con otra ruta, probablemente la asigna una directiva de grupo o un script de inicio: repórtalo a Sistemas.

## Otros errores parecidos

| Error | Significa | Qué revisar |
|---|---|---|
| 5 | Acceso denegado | Permisos de la carpeta compartida **y** NTFS |
| 53 | No se encontró la ruta de red | Nombre, DNS, VPN, puerto 445 |
| 67 | No se encontró el nombre de red | El nombre de la carpeta compartida está mal escrito o ya no existe |
| 1219 | Ya hay una conexión con otras credenciales | `net use \\SERVIDOR\CARPETA /delete` y vuelve a conectar |
| 1272 | La directiva bloquea el acceso de invitado | El equipo remoto necesita usuario y contraseña |
| 1326 | Usuario o contraseña incorrectos | Prueba `SERVIDOR\usuario` o `DOMINIO\usuario` |
| 1909 | Cuenta bloqueada | No insistas; avisa a Sistemas |

## «La conecté como administrador y no la veo»

Las unidades de red pertenecen a cada sesión. Una conectada desde una consola de administrador no aparece en el Explorador normal, y al revés. Conéctala como tu usuario normal.

## NAS o equipos viejos tras actualizar Windows

Windows 11 24H2 (Pro y superiores) exige firma SMB y bloquea el acceso de invitado. Crea un usuario con contraseña en el NAS y actualiza su firmware. No actives SMBv1 ni el acceso de invitado.

## Cuidado con herramientas de terceros

Programas como [OpenSubst](https://github.com/acidstout/OpenSubst) crean unidades virtuales y pueden ocupar la letra. No escribas credenciales del trabajo en herramientas de terceros ni instales software no autorizado.
