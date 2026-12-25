# 7. Vigilar

## Activa la auditoría

Los nombres de las categorías cambian con el idioma de Windows; los identificadores no. Ejecuta como administrador (en un dominio, hazlo por directiva de grupo):

```powershell
auditpol /set /subcategory:"{0CCE9215-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable  # Inicio de sesión
auditpol /set /subcategory:"{0CCE9217-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable  # Bloqueo de cuenta
auditpol /set /subcategory:"{0CCE9235-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable  # Cuentas de usuario
auditpol /set /subcategory:"{0CCE9237-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable  # Grupos de seguridad
auditpol /set /subcategory:"{0CCE922F-69AE-11D9-BED3-505054503030}" /success:enable                  # Cambios de directiva
```

## Eventos que vale la pena mirar

| ID | Registro | Qué significa |
|---|---|---|
| 4625 | Seguridad | Inicio de sesión fallido |
| 4624 | Seguridad | Inicio de sesión correcto (mira hora y origen) |
| 4740 | Seguridad | Cuenta bloqueada |
| 4720 | Seguridad | Cuenta creada |
| 4732 / 4728 | Seguridad | Alguien agregado a un grupo local / de dominio |
| 4698 | Seguridad | Tarea programada creada (requiere auditoría de acceso a objetos) |
| 7045 | Sistema | Servicio instalado |
| 1102 | Seguridad | Se borró el registro de seguridad |

```powershell
Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=4625; StartTime=(Get-Date).AddDays(-1) } -MaxEvents 50
```

Aumenta el tamaño del registro de seguridad para que no se sobrescriba en pocas horas, y si puedes, envía copias a otro equipo:

```bat
wevtutil sl Security /ms:209715200
```

## Rutina

| Cada | Revisar |
|---|---|
| Semana | Respaldos correctos, antivirus, espacio en disco, inicios fallidos |
| Mes | Actualizaciones, restauración de prueba, cuentas y administradores |
| Trimestre | [Revisión automática](../scripts/README.md), permisos de carpetas, inventario |
| Año | Plan de reemplazo de equipos y versiones sin soporte |

Siguiente: [Respuesta a incidentes](08-respuesta-a-incidentes.md)
