# 4. Limpiar después del incidente

> Si un atacante o un virus llegó a tener permisos de administrador, lo confiable es **reinstalar desde un medio limpio** y restaurar solo los datos, no programas ni ejecutables. Limpiar «por encima» no garantiza nada.

## Contraseñas

Cámbialas **desde un equipo limpio**: administradores, usuarios, cuentas de servicio, router, Wi-Fi, NAS, correo y paneles del proveedor.

## Busca lo que el atacante pudo dejar

Ejecuta como administrador. Los comandos usan el identificador (SID) del grupo, así funcionan en Windows en español o en inglés.

```powershell
# Cuentas y administradores
Get-LocalUser | Select-Object Name, Enabled, LastLogon, PasswordLastSet
Get-LocalGroupMember -SID S-1-5-32-544

# Carpetas compartidas
Get-SmbShare

# Tareas programadas y servicios que arrancan solos
Get-ScheduledTask | Where-Object TaskPath -notlike '\Microsoft\*'
Get-CimInstance Win32_Service | Where-Object StartMode -eq 'Auto' | Select-Object Name, PathName

# Programas que arrancan con la sesión
Get-CimInstance Win32_StartupCommand | Select-Object Name, Command, User

# Reglas de firewall que permiten entrada
Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True | Select-Object DisplayName
```

Antes de borrar algo desconocido, documéntalo: puede ser evidencia, o puede ser de un servicio legítimo.

## Antivirus

```powershell
Update-MpSignature
Start-MpScan -ScanType FullScan
Get-MpThreatDetection
```

Para malware que se esconde con Windows encendido existe el análisis sin conexión. **Reinicia el equipo de inmediato**, así que avisa antes:

```powershell
Start-MpWDOScan
```

Siguiente: [Endurecer Windows Server](05-endurecer.md)
