<#
.SYNOPSIS
    Revisa la seguridad de un equipo con Windows y genera un informe HTML en español.

.DESCRIPTION
    SOLO LECTURA: no cambia la configuración del equipo. Lo único que escribe es el informe
    (y un archivo temporal para leer la política de contraseñas, que borra al terminar).
    Funciona en Windows PowerShell 5.1 (el que trae Windows Server) y en PowerShell 7.
    Para que no queden puntos "sin dato", ejecútalo como administrador.

.PARAMETER Carpeta
    Carpeta donde se guarda el informe. Por omisión, la carpeta actual del usuario (Documentos).

.PARAMETER NoAbrir
    No abre el informe al terminar.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Revisar-Servidor.ps1

.NOTES
    Úsalo solo en equipos propios o con autorización escrita.
    El informe contiene nombres de cuentas y carpetas: no lo publiques.
#>
[CmdletBinding()]
param(
    [string]$Carpeta = [Environment]::GetFolderPath('MyDocuments'),
    [switch]$NoAbrir
)

$ErrorActionPreference = 'Stop'
$script:Resultados = New-Object System.Collections.ArrayList

function Add-Resultado {
    param(
        [string]$Area,
        [string]$Revision,
        [ValidateSet('OK', 'ATENCION', 'FALLA', 'SIN DATO', 'INFO')][string]$Estado,
        [string]$Detalle = '',
        [string]$Sugerencia = ''
    )
    [void]$script:Resultados.Add([pscustomobject]@{
        Area = $Area; Revision = $Revision; Estado = $Estado; Detalle = $Detalle; Sugerencia = $Sugerencia
    })
}

# Cada revisión va aislada: si una falla, las demás continúan.
function Invoke-Revision {
    param([string]$Area, [string]$Revision, [scriptblock]$Codigo)
    try { & $Codigo }
    catch { Add-Resultado $Area $Revision 'SIN DATO' $_.Exception.Message 'Ejecuta como administrador o revísalo a mano.' }
}

function Get-ValorRegistro {
    param([string]$Ruta, [string]$Nombre)
    $item = Get-ItemProperty -Path $Ruta -Name $Nombre -ErrorAction SilentlyContinue
    if ($null -eq $item) { return $null }
    return $item.$Nombre
}

function Test-EsAdministrador {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($id)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

$esAdmin = Test-EsAdministrador
if (-not $esAdmin) { Write-Warning 'No se ejecutó como administrador: varios puntos quedarán como SIN DATO.' }

# ---------- Sistema ----------
$os = $null
Invoke-Revision 'Sistema' 'Versión de Windows y fin de soporte' {
    $script:os = Get-CimInstance -ClassName Win32_OperatingSystem
    $build = [int]$script:os.BuildNumber
    $esServidor = $script:os.ProductType -ne 1
    $fin = $null
    if ($esServidor) {
        switch ($build) {
            9200  { $fin = [datetime]'2023-10-10' }
            9600  { $fin = [datetime]'2023-10-10' }
            14393 { $fin = [datetime]'2027-01-12' }
            17763 { $fin = [datetime]'2029-01-09' }
            20348 { $fin = [datetime]'2031-10-14' }
            26100 { $fin = [datetime]'2034-11-14' }
        }
        if ($build -lt 9200) { $fin = [datetime]'2020-01-14' }
    } elseif ($build -lt 22000) {
        $fin = [datetime]'2025-10-14'
    }
    $texto = "$($script:os.Caption) (compilación $build)"
    if ($null -eq $fin) {
        Add-Resultado 'Sistema' 'Versión de Windows y fin de soporte' 'INFO' $texto 'Confirma la fecha de tu versión en learn.microsoft.com/lifecycle.'
    } else {
        $dias = [int]($fin - (Get-Date)).TotalDays
        $f = $fin.ToString('dd/MM/yyyy')
        if ($dias -lt 0) {
            Add-Resultado 'Sistema' 'Versión de Windows y fin de soporte' 'FALLA' "$texto. Soporte terminado el $f." 'Planea la migración o contrata actualizaciones extendidas (ESU). Las ediciones LTSC tienen otras fechas.'
        } elseif ($dias -lt 365) {
            Add-Resultado 'Sistema' 'Versión de Windows y fin de soporte' 'ATENCION' "$texto. El soporte termina el $f (faltan $dias días)." 'Planea la migración desde ahora.'
        } else {
            Add-Resultado 'Sistema' 'Versión de Windows y fin de soporte' 'OK' "$texto. Soporte hasta el $f."
        }
    }
}

Invoke-Revision 'Sistema' 'Última actualización instalada' {
    $ultima = Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1
    if (-not $ultima) { throw 'Windows no informó fechas de actualizaciones.' }
    $dias = [int]((Get-Date) - $ultima.InstalledOn).TotalDays
    $estado = 'OK'; if ($dias -gt 40) { $estado = 'ATENCION' }; if ($dias -gt 75) { $estado = 'FALLA' }
    Add-Resultado 'Sistema' 'Última actualización instalada' $estado "$($ultima.HotFixID), hace $dias días." 'Instala las actualizaciones en una ventana de mantenimiento.'
}

Invoke-Revision 'Sistema' 'Reinicio pendiente' {
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') {
        Add-Resultado 'Sistema' 'Reinicio pendiente' 'ATENCION' 'Hay actualizaciones esperando reinicio.' 'Reinicia en horario acordado.'
    } else {
        Add-Resultado 'Sistema' 'Reinicio pendiente' 'OK' 'No hay reinicio pendiente de Windows Update.'
    }
}

Invoke-Revision 'Sistema' 'Arranque seguro (Secure Boot)' {
    if (Confirm-SecureBootUEFI) { Add-Resultado 'Sistema' 'Arranque seguro (Secure Boot)' 'OK' 'Activado.' }
    else { Add-Resultado 'Sistema' 'Arranque seguro (Secure Boot)' 'ATENCION' 'Desactivado.' 'Actívalo en la configuración UEFI (guarda antes la clave de BitLocker).' }
}

# ---------- Protección ----------
Invoke-Revision 'Protección' 'Antivirus Microsoft Defender' {
    $mp = Get-MpComputerStatus -ErrorAction Stop
    if ($mp.AntivirusEnabled -and $mp.RealTimeProtectionEnabled) {
        if ($mp.AntivirusSignatureAge -gt 3) {
            Add-Resultado 'Protección' 'Antivirus Microsoft Defender' 'ATENCION' "Activo, firmas con $($mp.AntivirusSignatureAge) días." 'Ejecuta Update-MpSignature.'
        } else {
            Add-Resultado 'Protección' 'Antivirus Microsoft Defender' 'OK' 'Activo y actualizado.'
        }
    } else {
        Add-Resultado 'Protección' 'Antivirus Microsoft Defender' 'ATENCION' 'Defender no está protegiendo en tiempo real.' 'Si usas otro antivirus, confirma que esté activo. Si no, activa Defender.'
    }
}

Invoke-Revision 'Protección' 'Firewall de Windows' {
    $apagados = @(Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop | Where-Object { "$($_.Enabled)" -ne 'True' })
    if ($apagados.Count -eq 0) { Add-Resultado 'Protección' 'Firewall de Windows' 'OK' 'Activo en todos los perfiles.' }
    else { Add-Resultado 'Protección' 'Firewall de Windows' 'FALLA' "Apagado en: $(($apagados | ForEach-Object { $_.Name }) -join ', ')." 'Set-NetFirewallProfile -All -Enabled True (revisa antes las reglas que necesitas).' }
}

Invoke-Revision 'Protección' 'Cifrado de disco (BitLocker)' {
    $vol = Get-BitLockerVolume -MountPoint $env:SystemDrive -ErrorAction Stop
    if ("$($vol.ProtectionStatus)" -eq 'On') { Add-Resultado 'Protección' 'Cifrado de disco (BitLocker)' 'OK' 'El disco del sistema está protegido.' 'Confirma que la clave de recuperación esté guardada fuera del equipo.' }
    else { Add-Resultado 'Protección' 'Cifrado de disco (BitLocker)' 'ATENCION' 'El disco del sistema no está protegido.' 'Valora activar BitLocker y guarda la clave de recuperación antes.' }
}

# ---------- Carpetas compartidas ----------
Invoke-Revision 'Red y carpetas' 'Protocolo antiguo SMBv1' {
    $smb = Get-SmbServerConfiguration -ErrorAction Stop
    if ($smb.EnableSMB1Protocol) { Add-Resultado 'Red y carpetas' 'Protocolo antiguo SMBv1' 'FALLA' 'SMBv1 está activado.' 'Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force (prueba antes si hay escáneres o equipos viejos).' }
    else { Add-Resultado 'Red y carpetas' 'Protocolo antiguo SMBv1' 'OK' 'Desactivado.' }
}

Invoke-Revision 'Red y carpetas' 'Firma SMB obligatoria (servidor)' {
    $smb = Get-SmbServerConfiguration -ErrorAction Stop
    if ($smb.RequireSecuritySignature) { Add-Resultado 'Red y carpetas' 'Firma SMB obligatoria (servidor)' 'OK' 'Se exige firma.' }
    else { Add-Resultado 'Red y carpetas' 'Firma SMB obligatoria (servidor)' 'ATENCION' 'No se exige firma.' 'Set-SmbServerConfiguration -RequireSecuritySignature $true -Force (prueba con NAS y equipos viejos).' }
}

Invoke-Revision 'Red y carpetas' 'Acceso de invitado a otros equipos' {
    $cliente = Get-SmbClientConfiguration -ErrorAction Stop
    if ($null -eq $cliente.EnableInsecureGuestLogons) { throw 'Esta versión de Windows no informa este valor.' }
    if ($cliente.EnableInsecureGuestLogons) { Add-Resultado 'Red y carpetas' 'Acceso de invitado a otros equipos' 'FALLA' 'Este equipo permite conectarse como invitado sin contraseña.' 'Set-SmbClientConfiguration -EnableInsecureGuestLogons $false -Force' }
    else { Add-Resultado 'Red y carpetas' 'Acceso de invitado a otros equipos' 'OK' 'Bloqueado.' }
}

Invoke-Revision 'Red y carpetas' 'Permisos de carpetas compartidas' {
    $todos = @('Everyone', 'Todos')
    try {
        $sid = New-Object Security.Principal.SecurityIdentifier('S-1-1-0')
        $todos += $sid.Translate([Security.Principal.NTAccount]).Value
    } catch { }
    $compartidas = @(Get-SmbShare -ErrorAction Stop | Where-Object { -not $_.Special })
    $abiertas = @()
    $raices = @()
    foreach ($c in $compartidas) {
        if ($c.Path -match '^[A-Za-z]:\\?$') { $raices += $c.Name }
        $acceso = @(Get-SmbShareAccess -Name $c.Name -ErrorAction Stop | Where-Object {
            ($todos -contains $_.AccountName) -and ("$($_.AccessControlType)" -eq 'Allow') -and ("$($_.AccessRight)" -ne 'Read')
        })
        if ($acceso.Count -gt 0) { $abiertas += $c.Name }
    }
    if ($raices.Count -gt 0) { Add-Resultado 'Red y carpetas' 'Disco completo compartido' 'FALLA' "Se comparte la raíz de un disco: $($raices -join ', ')." 'Comparte solo la carpeta necesaria.' }
    if ($abiertas.Count -gt 0) { Add-Resultado 'Red y carpetas' 'Permisos de carpetas compartidas' 'ATENCION' "'Todos' puede escribir en: $($abiertas -join ', ')." 'Da permisos por grupos y solo lo necesario (revisa también NTFS).' }
    else { Add-Resultado 'Red y carpetas' 'Permisos de carpetas compartidas' 'OK' "$($compartidas.Count) carpeta(s) compartida(s), ninguna con escritura para 'Todos'." }
}

Invoke-Revision 'Red y carpetas' 'Escritorio remoto (RDP)' {
    $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server'
    $directiva = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
    $negado = Get-ValorRegistro $directiva 'fDenyTSConnections'
    if ($null -eq $negado) { $negado = Get-ValorRegistro $base 'fDenyTSConnections' }
    if ($negado -eq 1) {
        Add-Resultado 'Red y carpetas' 'Escritorio remoto (RDP)' 'OK' 'Desactivado.'
    } else {
        $nla = Get-ValorRegistro $directiva 'UserAuthentication'
        if ($null -eq $nla) { $nla = Get-ValorRegistro "$base\WinStations\RDP-Tcp" 'UserAuthentication' }
        if ($nla -eq 1) { Add-Resultado 'Red y carpetas' 'Escritorio remoto (RDP)' 'ATENCION' 'Activado, con autenticación a nivel de red (NLA).' 'Úsalo solo por VPN o red interna. Nunca abras el puerto 3389 en el router.' }
        else { Add-Resultado 'Red y carpetas' 'Escritorio remoto (RDP)' 'FALLA' 'Activado sin autenticación a nivel de red (NLA).' 'Exige NLA en Propiedades del sistema > Acceso remoto.' }
    }
}

Invoke-Revision 'Red y carpetas' 'Resolución de nombres LLMNR' {
    $v = Get-ValorRegistro 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' 'EnableMulticast'
    if ($v -eq 0) { Add-Resultado 'Red y carpetas' 'Resolución de nombres LLMNR' 'OK' 'Desactivada por directiva.' }
    else { Add-Resultado 'Red y carpetas' 'Resolución de nombres LLMNR' 'ATENCION' 'Activa. Un atacante en la red puede aprovecharla para capturar credenciales.' 'Desactívala por directiva de grupo (ver docs/05).' }
}

# ---------- Cuentas ----------
Invoke-Revision 'Cuentas' 'Cuenta de invitado' {
    $invitado = Get-LocalUser | Where-Object { "$($_.SID)" -like '*-501' }
    if ($invitado -and $invitado.Enabled) { Add-Resultado 'Cuentas' 'Cuenta de invitado' 'FALLA' "La cuenta '$($invitado.Name)' está habilitada." 'Desactívala: Disable-LocalUser.' }
    else { Add-Resultado 'Cuentas' 'Cuenta de invitado' 'OK' 'Deshabilitada.' }
}

Invoke-Revision 'Cuentas' 'Cuentas sin contraseña obligatoria' {
    $sin = @(Get-LocalUser | Where-Object { $_.Enabled -and -not $_.PasswordRequired })
    if ($sin.Count -gt 0) { Add-Resultado 'Cuentas' 'Cuentas sin contraseña obligatoria' 'ATENCION' "Revisa: $(($sin | ForEach-Object { $_.Name }) -join ', ')." 'Asigna contraseña y exígela, o desactiva la cuenta.' }
    else { Add-Resultado 'Cuentas' 'Cuentas sin contraseña obligatoria' 'OK' 'Todas las cuentas activas exigen contraseña.' }
}

Invoke-Revision 'Cuentas' 'Miembros del grupo de administradores' {
    # Se usa el SID para que funcione en Windows en español o en inglés.
    $miembros = @(Get-LocalGroupMember -SID 'S-1-5-32-544')
    $nombres = ($miembros | ForEach-Object { $_.Name }) -join ', '
    $estado = 'INFO'; if ($miembros.Count -gt 3) { $estado = 'ATENCION' }
    Add-Resultado 'Cuentas' 'Miembros del grupo de administradores' $estado "$($miembros.Count): $nombres" 'Confirma uno por uno que sigan siendo necesarios.'
}

Invoke-Revision 'Cuentas' 'Bloqueo de cuenta y longitud de contraseña' {
    # secedit usa las mismas claves en cualquier idioma ('net accounts' se traduce).
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("politica-{0}.inf" -f [guid]::NewGuid())
    try {
        secedit /export /cfg $tmp /areas SECURITYPOLICY | Out-Null
        if (-not (Test-Path $tmp)) { throw 'No se pudo exportar la política (requiere administrador).' }
        $texto = Get-Content $tmp
        $bloqueo = 0; $largo = 0
        foreach ($linea in $texto) {
            if ($linea -match '^\s*LockoutBadCount\s*=\s*(\d+)') { $bloqueo = [int]$Matches[1] }
            if ($linea -match '^\s*MinimumPasswordLength\s*=\s*(\d+)') { $largo = [int]$Matches[1] }
        }
        if ($bloqueo -eq 0) { Add-Resultado 'Cuentas' 'Bloqueo tras intentos fallidos' 'FALLA' 'No hay bloqueo: se pueden probar contraseñas sin límite.' 'net accounts /lockoutthreshold:10 /lockoutwindow:15 /lockoutduration:15' }
        else { Add-Resultado 'Cuentas' 'Bloqueo tras intentos fallidos' 'OK' "Se bloquea tras $bloqueo intentos." }
        if ($largo -lt 12) { Add-Resultado 'Cuentas' 'Longitud mínima de contraseña' 'ATENCION' "Mínimo actual: $largo caracteres." 'Pide frases de paso de 14 o más (net accounts /minpwlen:14).' }
        else { Add-Resultado 'Cuentas' 'Longitud mínima de contraseña' 'OK' "Mínimo: $largo caracteres." }
    } finally {
        if (Test-Path $tmp) { Remove-Item $tmp -Force }
    }
}

Invoke-Revision 'Cuentas' 'Control de cuentas de usuario (UAC)' {
    $v = Get-ValorRegistro 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' 'EnableLUA'
    if ($v -eq 0) { Add-Resultado 'Cuentas' 'Control de cuentas de usuario (UAC)' 'FALLA' 'UAC está desactivado.' 'Actívalo y reinicia.' }
    else { Add-Resultado 'Cuentas' 'Control de cuentas de usuario (UAC)' 'OK' 'Activado.' }
}

Invoke-Revision 'Cuentas' 'Contraseñas en memoria (WDigest)' {
    $v = Get-ValorRegistro 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\WDigest' 'UseLogonCredential'
    if ($v -eq 1) { Add-Resultado 'Cuentas' 'Contraseñas en memoria (WDigest)' 'FALLA' 'WDigest guarda contraseñas legibles en memoria. Suele activarlo un atacante.' 'Pon UseLogonCredential en 0 e investiga quién lo cambió.' }
    elseif ($null -eq $v -and -not $os) { throw 'No pude saber la versión de Windows para interpretar este valor.' }
    elseif ($null -eq $v -and [int]$os.BuildNumber -lt 9600) { Add-Resultado 'Cuentas' 'Contraseñas en memoria (WDigest)' 'ATENCION' 'En esta versión antigua de Windows, WDigest viene activado si no se configura.' 'Instala la actualización KB2871997 y pon UseLogonCredential en 0.' }
    else { Add-Resultado 'Cuentas' 'Contraseñas en memoria (WDigest)' 'OK' 'No se guardan en texto legible.' }
}

Invoke-Revision 'Cuentas' 'Protección del proceso LSA' {
    $v = Get-ValorRegistro 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' 'RunAsPPL'
    if ($v -eq 1 -or $v -eq 2) { Add-Resultado 'Cuentas' 'Protección del proceso LSA' 'OK' 'Activada.' }
    else { Add-Resultado 'Cuentas' 'Protección del proceso LSA' 'ATENCION' 'No está configurada en el registro.' 'Actívala después de probar (ver docs/05).' }
}

# ---------- Vigilancia y respaldos ----------
function Get-CuentaEventos {
    param([hashtable]$Filtro)
    try { return @(Get-WinEvent -FilterHashtable $Filtro -MaxEvents 1000).Count }
    catch {
        if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { return 0 }
        throw
    }
}

Invoke-Revision 'Vigilancia' 'Inicios de sesión fallidos (24 h)' {
    if (-not $esAdmin) { throw 'El registro de seguridad solo se lee como administrador.' }
    $n = Get-CuentaEventos @{ LogName = 'Security'; Id = 4625; StartTime = (Get-Date).AddDays(-1) }
    $estado = 'INFO'; if ($n -gt 20) { $estado = 'ATENCION' } elseif ($n -gt 0) { $estado = 'OK' }
    Add-Resultado 'Vigilancia' 'Inicios de sesión fallidos (24 h)' $estado "$n evento(s) 4625 (máximo contado: 1000). Con la auditoría de inicio de sesión apagada siempre sale 0." 'Si son muchos, revisa desde qué equipo y contra qué cuenta.'
}

Invoke-Revision 'Vigilancia' 'Registro de seguridad borrado (30 días)' {
    if (-not $esAdmin) { throw 'El registro de seguridad solo se lee como administrador.' }
    $n = Get-CuentaEventos @{ LogName = 'Security'; Id = 1102; StartTime = (Get-Date).AddDays(-30) }
    if ($n -gt 0) { Add-Resultado 'Vigilancia' 'Registro de seguridad borrado (30 días)' 'ATENCION' "$n vez/veces." 'Confirma quién lo borró y por qué.' }
    else { Add-Resultado 'Vigilancia' 'Registro de seguridad borrado (30 días)' 'OK' 'No hay borrados.' }
}

Invoke-Revision 'Vigilancia' 'Servicios instalados recientemente (30 días)' {
    $n = Get-CuentaEventos @{ LogName = 'System'; Id = 7045; StartTime = (Get-Date).AddDays(-30) }
    Add-Resultado 'Vigilancia' 'Servicios instalados recientemente (30 días)' 'INFO' "$n evento(s) 7045." 'Reconoce cada servicio nuevo; los desconocidos se investigan.'
}

Invoke-Revision 'Vigilancia' 'Tareas programadas que no son de Microsoft' {
    $tareas = @(Get-ScheduledTask -ErrorAction Stop | Where-Object { $_.TaskPath -notlike '\Microsoft\*' -and "$($_.State)" -ne 'Disabled' })
    $nombres = ($tareas | Select-Object -First 25 | ForEach-Object { $_.TaskName }) -join ', '
    Add-Resultado 'Vigilancia' 'Tareas programadas que no son de Microsoft' 'INFO' "$($tareas.Count): $nombres" 'Después de un incidente, revisa cada una.'
}

Invoke-Revision 'Vigilancia' 'Registro de scripts de PowerShell' {
    $v = Get-ValorRegistro 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging' 'EnableScriptBlockLogging'
    if ($v -eq 1) { Add-Resultado 'Vigilancia' 'Registro de scripts de PowerShell' 'OK' 'Activado.' }
    else { Add-Resultado 'Vigilancia' 'Registro de scripts de PowerShell' 'ATENCION' 'No está activado.' 'Actívalo por directiva para saber qué scripts se ejecutan.' }
}

Invoke-Revision 'Respaldos' 'Último respaldo de Windows Server Backup' {
    if (Get-Command Get-WBSummary -ErrorAction SilentlyContinue) {
        $wb = Get-WBSummary
        if (-not $wb.LastSuccessfulBackupTime -or $wb.LastSuccessfulBackupTime.Year -lt 2000) {
            Add-Resultado 'Respaldos' 'Último respaldo de Windows Server Backup' 'FALLA' 'No hay ningún respaldo correcto registrado.' 'Programa un respaldo (ver docs/06).'
        } else {
            $dias = [int]((Get-Date) - $wb.LastSuccessfulBackupTime).TotalDays
            $estado = 'OK'; if ($dias -gt 7) { $estado = 'FALLA' } elseif ($dias -gt 1) { $estado = 'ATENCION' }
            Add-Resultado 'Respaldos' 'Último respaldo de Windows Server Backup' $estado "Hace $dias día(s)." 'Un respaldo vale cuando ya probaste restaurarlo.'
        }
    } else {
        Add-Resultado 'Respaldos' 'Respaldos' 'INFO' 'No se detecta Windows Server Backup.' 'Confirma a mano con qué se respalda y cuándo se probó restaurar.'
    }
}

if ($os -and $os.ProductType -ne 1) {
    Invoke-Revision 'Protección' 'Cola de impresión en servidor' {
        $spooler = Get-Service -Name Spooler
        if ("$($spooler.Status)" -eq 'Running') { Add-Resultado 'Protección' 'Cola de impresión en servidor' 'ATENCION' 'El servicio de impresión está activo.' 'Si no es servidor de impresión, desactívalo (obligatorio en controladores de dominio).' }
        else { Add-Resultado 'Protección' 'Cola de impresión en servidor' 'OK' 'Detenido.' }
    }
}

# ---------- Informe ----------
function ConvertTo-Html-Seguro { param([string]$Texto) return [System.Net.WebUtility]::HtmlEncode($Texto) }

$orden = @{ 'FALLA' = 0; 'ATENCION' = 1; 'SIN DATO' = 2; 'INFO' = 3; 'OK' = 4 }
$clases = @{ 'FALLA' = 'falla'; 'ATENCION' = 'atencion'; 'SIN DATO' = 'sindato'; 'INFO' = 'info'; 'OK' = 'ok' }
$filas = foreach ($r in ($script:Resultados | Sort-Object @{ Expression = { $orden[$_.Estado] } }, Area)) {
    '<tr class="{0}"><td><b>{1}</b></td><td>{2}<br><small>{3}</small></td><td>{4}</td><td>{5}</td></tr>' -f `
        $clases[$r.Estado], $r.Estado, (ConvertTo-Html-Seguro $r.Revision), (ConvertTo-Html-Seguro $r.Area),
        (ConvertTo-Html-Seguro $r.Detalle), $(if ($r.Estado -eq 'OK') { '' } else { ConvertTo-Html-Seguro $r.Sugerencia })
}

$conteo = @{}
foreach ($e in $orden.Keys) { $conteo[$e] = @($script:Resultados | Where-Object { $_.Estado -eq $e }).Count }
$equipo = [Environment]::MachineName
$fecha = Get-Date
$aviso = if ($esAdmin) { '' } else { '<p class="aviso">Se ejecutó sin permisos de administrador: hay puntos sin revisar.</p>' }

$html = @"
<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Revisión de seguridad - $(ConvertTo-Html-Seguro $equipo)</title>
<style>
body{font-family:Segoe UI,Arial,sans-serif;margin:24px;background:#f4f7f9;color:#14232e}
h1{margin:0 0 4px}
.resumen{display:flex;gap:10px;flex-wrap:wrap;margin:16px 0}
.resumen span{padding:8px 14px;border-radius:8px;color:#fff;font-weight:600}
table{border-collapse:collapse;width:100%;background:#fff}
th,td{border:1px solid #d5dee5;padding:8px 10px;text-align:left;vertical-align:top}
th{background:#10243a;color:#fff}
small{color:#5d6f7e}
tr.falla td:first-child{border-left:8px solid #c62828}
tr.atencion td:first-child{border-left:8px solid #e08a00}
tr.sindato td:first-child{border-left:8px solid #78909c}
tr.info td:first-child{border-left:8px solid #1565c0}
tr.ok td:first-child{border-left:8px solid #2e7d32}
.aviso{background:#fff3cd;padding:10px;border-radius:6px}
</style></head><body>
<h1>Revisión de seguridad</h1>
<p>$(ConvertTo-Html-Seguro $equipo) &mdash; $($fecha.ToString('dd/MM/yyyy HH:mm'))</p>
$aviso
<div class="resumen">
<span style="background:#c62828">Fallas: $($conteo['FALLA'])</span>
<span style="background:#e08a00">Atención: $($conteo['ATENCION'])</span>
<span style="background:#2e7d32">Correctas: $($conteo['OK'])</span>
<span style="background:#78909c">Sin dato: $($conteo['SIN DATO'])</span>
<span style="background:#1565c0">Para revisar: $($conteo['INFO'])</span>
</div>
<table><tr><th>Estado</th><th>Revisión</th><th>Lo que se encontró</th><th>Qué hacer</th></tr>
$($filas -join "`n")
</table>
<p class="aviso">Documento privado: contiene nombres de cuentas y carpetas. No lo publiques. Los cambios se aplican solo con autorización y respaldo previo.</p>
</body></html>
"@

if (-not $Carpeta) { $Carpeta = (Get-Location).Path }
$archivo = Join-Path $Carpeta ("Revision-{0}-{1}.html" -f $equipo, $fecha.ToString('yyyyMMdd-HHmm'))
Set-Content -Path $archivo -Value $html -Encoding UTF8

Write-Host ''
Write-Host ("Fallas: {0}  Atención: {1}  Correctas: {2}  Sin dato: {3}" -f $conteo['FALLA'], $conteo['ATENCION'], $conteo['OK'], $conteo['SIN DATO'])
Write-Host "Informe: $archivo"
if (-not $NoAbrir) { try { Invoke-Item $archivo } catch { Write-Warning 'Abre el informe a mano.' } }
