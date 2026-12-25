# 5. Endurecer Windows Server

Endurecer es quitar puertas que no se usan. Aplica **un cambio a la vez**, prueba que todo siga funcionando y anótalo. Todos los comandos requieren permisos de administrador.

Primero ejecuta la [revisión automática](../scripts/README.md) para saber por dónde empezar.

## Prioridad 1: esta semana

| Control | Comando o acción | Cuidado |
|---|---|---|
| Actualizaciones al día | Windows Update, firmware y aplicaciones | Reinicia en horario acordado |
| Firewall activo | `Set-NetFirewallProfile -All -Enabled True` | Revisa antes las reglas que necesitas; si trabajas a distancia puedes quedarte fuera |
| Nada publicado a internet | Sin reenvío de 445 (SMB) ni 3389 (RDP) en el router | Para acceso remoto, usa VPN |
| SMBv1 apagado | `Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force` | Escáneres y NAS viejos pueden depender de él |
| Bloqueo por intentos | `net accounts /lockoutthreshold:10 /lockoutwindow:15 /lockoutduration:15` | En dominio se define en la directiva de dominio |
| Invitado deshabilitado | `Get-LocalUser \| Where-Object SID -like '*-501' \| Disable-LocalUser` | |

## Prioridad 2: este mes

**Cuentas**

- Una cuenta administradora por persona, distinta de la de uso diario.
- Frases de paso de 14 caracteres o más, únicas, en un gestor.
- Segundo factor (MFA) para VPN, correo y paneles del proveedor.
- **Windows LAPS** para que cada equipo tenga una contraseña de administrador local distinta y que cambie sola (requiere Active Directory o Microsoft Entra ID). Viene integrado en Windows Server 2019 y posteriores al día ([documentación](https://learn.microsoft.com/es-es/windows-server/identity/laps/laps-overview)).

**Carpetas compartidas**

- Permisos por grupos, con lectura para quien solo consulta.
- No compartas discos completos.
- Para datos sensibles, cifra el tráfico: `Set-SmbShare -Name CARPETA -EncryptData $true`
- Exige firma: `Set-SmbServerConfiguration -RequireSecuritySignature $true -Force`

**Escritorio remoto**

- Apágalo si no se usa.
- Si se usa: autenticación a nivel de red (NLA), solo por VPN o red interna, y solo las cuentas necesarias.

## Prioridad 3: refuerzo (prueba en laboratorio)

- **Apagar LLMNR:** Directiva de grupo → Configuración del equipo → Plantillas administrativas → Red → Cliente DNS → «Desactivar resolución de nombres de multidifusión» = Habilitada.
- **Solo NTLMv2:** Directiva de seguridad local → Opciones de seguridad → «Nivel de autenticación de LAN Manager» = enviar solo NTLMv2 y rechazar LM y NTLM.
- **Proteger LSA** (contra robo de credenciales): [guía oficial](https://learn.microsoft.com/es-es/windows-server/security/credentials-protection-and-management/configuring-additional-lsa-protection).
- **Defender en modo auditoría** antes de bloquear:
  - Carpetas protegidas contra ransomware: `Set-MpPreference -EnableControlledFolderAccess AuditMode`
  - Reglas de reducción de superficie de ataque (ASR): [lista y cómo activarlas](https://learn.microsoft.com/es-es/defender-endpoint/attack-surface-reduction-rules-reference).
- **BitLocker** en el servidor. Guarda la clave de recuperación fuera del equipo antes de activarlo.
- **Cola de impresión apagada** en controladores de dominio y servidores que no imprimen: `Stop-Service Spooler; Set-Service Spooler -StartupType Disabled`
- **Líneas base de Microsoft:** el [Security Compliance Toolkit](https://learn.microsoft.com/es-es/windows/security/operating-system-security/device-management/windows-security-configuration-framework/security-compliance-toolkit-10) trae directivas recomendadas por versión.

## Desde Windows Server 2025 y Windows 11 24H2

Microsoft endureció SMB por omisión: la firma es obligatoria en más casos y el acceso de invitado está bloqueado ([detalle](https://learn.microsoft.com/en-us/windows-server/storage/file-server/smb-security-hardening)). Si un NAS o equipo viejo deja de conectar, corrige el equipo viejo (crea un usuario con contraseña, actualiza su firmware). No apagues la protección.

Siguiente: [Respaldos](06-respaldos.md)
