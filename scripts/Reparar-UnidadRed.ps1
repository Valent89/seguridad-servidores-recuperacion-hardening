<#
.SYNOPSIS
    Diagnostica el error "ya se está utilizando el nombre del dispositivo local" y ofrece repararlo.

.DESCRIPTION
    Ejecútalo como tu usuario normal (NO como administrador): las unidades de red son de cada sesión.
    Pregunta antes de desconectar o reconectar. No pide ni guarda contraseñas.

.PARAMETER Letra
    Letra de la unidad con problema. Por omisión, Z.

.PARAMETER Ruta
    Ruta de la carpeta compartida, por ejemplo \\SERVIDOR\CARPETA.

.PARAMETER SoloDiagnostico
    Solo muestra lo que encuentra; no cambia nada.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Reparar-UnidadRed.ps1 -Letra Z -Ruta \\SERVIDOR\CARPETA
#>
[CmdletBinding()]
param(
    [ValidatePattern('^[A-Za-z]:?$')][string]$Letra = 'Z',
    [ValidatePattern('^\\\\[^\\]+\\.+')][string]$Ruta,
    [switch]$SoloDiagnostico
)

$unidad = $Letra.Substring(0, 1).ToUpper() + ':'
# Copia sin validación: se le asignan valores más adelante.
$destino = "$Ruta"

function Confirm-Paso {
    param([string]$Pregunta)
    $r = Read-Host "$Pregunta (S/N)"
    return ($r -match '^\s*(s|si|sí)\s*$')
}

try {
    $yo = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if ($yo.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Warning 'Estás como administrador: aquí no se ven las unidades de tu sesión normal. Cierra y abre sin "Ejecutar como administrador".'
    }
} catch { }

Write-Host "`n== Diagnóstico de la unidad $unidad ==" -ForegroundColor Cyan

$red = $null
try { $red = Get-SmbMapping -LocalPath $unidad -ErrorAction Stop } catch { }
$virtual = @(subst) | Where-Object { $_ -like "$unidad\*" }
$volumen = $null
if (-not $red) { try { $volumen = Get-Volume -DriveLetter $unidad.Substring(0, 1) -ErrorAction Stop } catch { } }

if ($virtual) {
    Write-Host "La letra la ocupa una unidad virtual (subst): $virtual" -ForegroundColor Yellow
} elseif ($red) {
    Write-Host "La letra tiene una conexión de red a $($red.RemotePath) (estado: $($red.Status))." -ForegroundColor Yellow
    if (-not $destino) { $destino = $red.RemotePath }
} elseif ($volumen) {
    Write-Host "La letra la ocupa un disco o memoria: '$($volumen.FileSystemLabel)' ($($volumen.DriveType))." -ForegroundColor Yellow
} elseif (Test-Path "$unidad\") {
    # Get-Volume puede no estar permitido a un usuario normal.
    $volumen = 'disco'
    Write-Host 'La letra la ocupa un disco o dispositivo de este equipo.' -ForegroundColor Yellow
} else {
    Write-Host 'No se ve nada usando la letra en esta sesión. Puede ser una conexión recordada.'
}

if ($destino) {
    $servidor = $destino.TrimStart('\').Split('\')[0]
    Write-Host "`nProbando el puerto 445 de $servidor ..."
    $prueba = Test-NetConnection -ComputerName $servidor -Port 445 -WarningAction SilentlyContinue
    if ($prueba.TcpTestSucceeded) {
        Write-Host 'El servidor responde. El problema está en este equipo.' -ForegroundColor Green
    } else {
        Write-Host 'El servidor NO responde. Revisa cable, Wi-Fi o VPN y avisa a Sistemas. No desconectes nada todavía.' -ForegroundColor Red
        return
    }
}

if ($SoloDiagnostico) { return }

if ($volumen -and -not $red -and -not $virtual) {
    Write-Host "`nNo se toca el disco. Cambia su letra en Administración de discos o conecta la carpeta en otra letra."
    return
}

Write-Host "`nCierra primero los archivos abiertos desde $unidad." -ForegroundColor Yellow
if (-not (Confirm-Paso "¿Liberar la letra ${unidad}?")) { return }

if ($virtual) { subst $unidad /D } else { net use $unidad /delete /y }
if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { Write-Warning "No se pudo liberar (código $LASTEXITCODE)." }

if (-not $destino) { $destino = Read-Host 'Escribe la ruta de la carpeta (\\SERVIDOR\CARPETA) o deja vacío para terminar' }
if (-not $destino) { return }
if (Confirm-Paso "¿Conectar $unidad a ${destino}?") {
    net use $unidad $destino /persistent:yes
    if ($LASTEXITCODE -eq 0) { Write-Host 'Listo.' -ForegroundColor Green }
    else { Write-Warning 'No conectó. Busca el número de error en docs/09-unidad-de-red.md.' }
}
