# Seguridad en servidores: recuperación y hardening

Proyecto en español sobre recuperación legítima de acceso y endurecimiento (hardening) de servidores Windows, con guía paso a paso.

Ejemplo genérico en todo el material: `\\SERVIDOR\CARPETA`. Sin nombres reales, cuentas ni datos personales.

## Qué incluye

- **GUIA.md**: documento completo con planteamiento, autorización, inventario, respaldo, recuperación y hardening.
- **Error de unidad Z:** paso a paso con `net use`, credenciales guardadas, DNS/SMB y permisos compartidos/NTFS.
- **[UNIDAD-RED-Z-ERROR-NOMBRE-DISPOSITIVO-LOCAL.md](UNIDAD-RED-Z-ERROR-NOMBRE-DISPOSITIVO-LOCAL.md)**: guía detallada con ejemplo de la vida real del error «ya se está utilizando el nombre del dispositivo local» en la unidad de red Z: (error de sistema 85), explicación simple, diagnóstico y solución en Windows CMD/PowerShell (`net use`, `net use Z: /delete /y`, reconexión a `\\SERVIDOR\CARPETA` con `/persistent:yes` y `Test-NetConnection` al puerto 445), equivalente en Linux (`smbclient`, `mount -t cifs`, `fstab` genérico y `ss`/`nc` al puerto 445), advertencia sobre herramientas tipo Helix/OpenSubst (nunca meter credenciales del trabajo) y recomendaciones de seguridad. Solo nombres genéricos, sin servidores reales ni credenciales.
- **Diagramas** genéricos en `diagramas/`.

## Regla de oro

Nada de bypass, cracking ni acceso sin permiso. Primero autorización escrita del dueño; la identidad y el acceso deben ser legítimos y auditables.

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

---

## 🌾 Más herramientas gratis

- [Sitio y serie de herramientas](https://valent89.github.io/)
- [Perfil Valent89](https://github.com/Valent89)
- [Manual Buddy](https://github.com/Valent89/manual-buddy-chat-gratis)
- [OmniRoute + Open WebUI](https://github.com/Valent89/omniroute-openwebui-modelos-gratis)
- [Seguridad en servidores](https://github.com/Valent89/seguridad-servidores-recuperacion-hardening)

⭐ Si te sirve, deja una estrella y compártelo.
