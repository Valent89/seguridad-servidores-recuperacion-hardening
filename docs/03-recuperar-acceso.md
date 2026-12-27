# 3. Recuperar el acceso

```mermaid
flowchart TD
    A[No tengo acceso de administrador] --> B{¿El servidor está<br>en un dominio?}
    B -- Sí --> C[Un administrador del dominio<br>restablece o crea la cuenta]
    B -- No --> D{¿Existe otra cuenta<br>administradora o de emergencia?}
    D -- Sí --> E[Úsala y regístralo]
    D -- No --> F{¿Es rentado o<br>en la nube?}
    F -- Sí --> G[El proveedor verifica tu identidad<br>y restablece el acceso]
    F -- No --> H[Soporte del fabricante o de Microsoft<br>con prueba de propiedad,<br>o reinstalar conservando los datos]
```

## Vías legítimas

- **Dominio (Active Directory):** un administrador del dominio restablece la cuenta. Si se perdieron *todas* las cuentas de dominio, existe la contraseña de modo de restauración (DSRM) que se definió al crear el controlador; si tampoco está, acude a soporte oficial.
- **Consola física o remota del fabricante** (iLO, iDRAC, IPMI) con una cuenta administradora que sí exista.
- **Cuenta de emergencia (*break-glass*):** se usa una vez, se cambia la contraseña y se vuelve a guardar.
- **Proveedor o fabricante:** con factura o prueba de titularidad.

## Cuidado al restablecer una contraseña local

**Restablecer** la contraseña de una cuenta local desde otra cuenta (no es lo mismo que **cambiarla** sabiendo la anterior) puede hacer que esa cuenta pierda para siempre:

- archivos cifrados con EFS,
- certificados personales y sus claves privadas,
- contraseñas guardadas en Windows y en el navegador.

Respalda primero y avisa al dueño.

## Lo que no se hace

- Programas para «quitar contraseñas» de origen dudoso: suelen traer malware.
- Probar listas de contraseñas: bloquea cuentas y puede ser delito.
- Publicar el escritorio remoto en internet «para probar».

Registra en la [bitácora](../plantillas/bitacora.md) quién autorizó, quién ejecutó, cuándo y por qué vía.

Siguiente: [Limpiar después del incidente](04-limpiar-despues.md)
