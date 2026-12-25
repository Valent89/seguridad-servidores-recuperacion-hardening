# 2. Inventario y respaldo

## Inventario

Anótalo en [la plantilla](../plantillas/inventario.csv), **sin contraseñas**: nombre del servidor, versión de Windows, dominio o grupo de trabajo, carpetas compartidas, servicios importantes, direcciones IP, último respaldo conocido y cuentas que se recuerdan.

Desde una computadora cliente:

```powershell
hostname; whoami; ipconfig /all
net use
Test-NetConnection SERVIDOR -Port 445
```

`TcpTestSucceeded : True` significa que el servidor responde por SMB. Si es `False`, el problema es de red, firewall o equipo apagado; todavía no es de contraseña.

## Respaldo antes de tocar

1. **Busca la clave de recuperación de BitLocker** si los discos están cifrados. Sin ella, una reparación o reinstalación puede dejar los datos inaccesibles para siempre.
2. Si hay archivos cifrados con EFS (nombres en verde en el Explorador), localiza el certificado y su clave.
3. Copia lo crítico a un disco externo, si tienes acceso de lectura.
4. Si es una máquina virtual, toma una instantánea.
5. Si el disco falla o hubo ataque, haz una imagen del disco sin modificar el original.
6. Etiqueta el respaldo con fecha y **desconéctalo**.

Ningún cambio irreversible sin respaldo, o sin que el dueño acepte el riesgo por escrito.

Siguiente: [Recuperar el acceso](03-recuperar-acceso.md)
