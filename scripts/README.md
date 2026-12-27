# Scripts

Probados con PowerShell 7.4 usando comandos de Windows simulados. Su sintaxis es compatible con Windows PowerShell 5.1, pero **pruébalos primero en un equipo de laboratorio**. Léelos antes de ejecutarlos.

## Revisar-Servidor.ps1

Revisa versión y fin de soporte, actualizaciones, antivirus, firewall, BitLocker, SMB, carpetas compartidas, escritorio remoto, cuentas, política de contraseñas, eventos y respaldos.

- **Solo lectura.** Únicamente escribe el informe HTML y un archivo temporal con la política de contraseñas, que borra al terminar.
- Ejecútalo como administrador. Sin ese permiso, varios puntos salen como `SIN DATO`.

```powershell
powershell -ExecutionPolicy Bypass -File .\Revisar-Servidor.ps1
```

`-ExecutionPolicy Bypass` solo aplica a esa ventana; no cambia la política del equipo.

| Estado | Significado |
|---|---|
| FALLA | Riesgo claro. Atiéndelo primero. |
| ATENCION | Conviene revisarlo; puede tener una razón válida. |
| SIN DATO | No se pudo leer. Revísalo a mano. |
| INFO | Lista para que una persona decida. |
| OK | Correcto. |

El informe no sustituye una auditoría: no prueba desde fuera si tu router publica puertos, ni revisa permisos NTFS archivo por archivo.

## Reparar-UnidadRed.ps1

Para el error «ya se está utilizando el nombre del dispositivo local». Ejecútalo **como usuario normal**. Pregunta antes de cada cambio.

```powershell
powershell -ExecutionPolicy Bypass -File .\Reparar-UnidadRed.ps1 -Letra Z -Ruta \\SERVIDOR\CARPETA
```

Añade `-SoloDiagnostico` para ver sin cambiar nada.
