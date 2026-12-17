# Seguridad de servidores

Proyecto escolar en español, 100 % defensivo y autorizado: recuperación legítima de acceso a un servidor cuando el dueño olvidó usuario y contraseña tras formatear su computadora por un virus, endurecimiento (hardening) de Windows Server y solución del error de unidad de red Z: («ya se está utilizando el nombre del dispositivo local»).

Ejemplo genérico en todo el material: `\\SERVIDOR\CARPETA`. Sin nombres reales, cuentas ni datos personales.

## Qué incluye

- **GUIA.md**: documento completo con planteamiento, autorización, inventario, respaldo, recuperación oficial (administrador del dominio, consola física o proveedor), cambio de contraseñas, revisión de malware, hardening (actualizaciones, firewall, SMB, RDP, cuentas privilegiadas, MFA, auditoría), respaldos 3-2-1, monitoreo, respuesta a incidentes y checklist.
- **Error de unidad Z:** paso a paso con `net use`, credenciales guardadas, DNS/SMB y permisos compartir + NTFS.
- **Diagramas** genéricos en `diagramas/`.

## Regla de oro

Nada de bypass, cracking ni acceso sin permiso. Primero autorización escrita del dueño; la identidad se verifica por vías oficiales.

## Repositorios de apoyo

Lee el código antes de ejecutar scripts de terceros y pruébalos en laboratorio.

- https://github.com/cosasregistrosvarios/windows-hardening-kit
- https://github.com/Rogilio/Hardening

Herramientas OSINT solo para laboratorio autorizado, datos propios o con permiso:

- https://github.com/sherlock-project/sherlock
- https://github.com/laramies/theHarvester
- https://github.com/smicallef/spiderfoot

## Licencia

MIT. Ver `LICENSE`.
