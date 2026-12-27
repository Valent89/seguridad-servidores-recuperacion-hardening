# 6. Respaldos

## Regla 3-2-1

- **3** copias de los datos importantes.
- **2** medios distintos.
- **1** fuera del sitio o desconectada.

El ransomware también cifra los discos conectados. Al menos una copia debe quedar **desconectada o que no se pueda modificar**.

## Un respaldo que no se ha restaurado no existe

Cada mes restaura algunos archivos en otra carpeta y ábrelos. Cada seis meses, ensaya la recuperación completa. Anota cuánto tardas.

## Windows Server Backup

```powershell
Install-WindowsFeature Windows-Server-Backup
wbadmin start backup -backupTarget:E: -include:D:\Datos -quiet
wbadmin get versions
```

`E:` es un disco dedicado a respaldo y `D:\Datos` es tu carpeta; cambia ambos. Para programarlo usa la consola **Copias de seguridad de Windows Server**.

## Copia sencilla con Robocopy

```bat
robocopy D:\Datos E:\Copia\Datos /E /COPY:DAT /R:1 /W:1 /LOG+:C:\Registros\copia.log
```

Crea antes la carpeta `C:\Registros`. **No agregues `/MIR` sin entenderlo:** borra en el destino lo que ya no está en el origen, así que un borrado accidental (o un ataque) se copia también.

## Qué anotar

Qué se respalda, cada cuándo, dónde queda, quién lo revisa y cuándo fue la última restauración probada.

Siguiente: [Vigilar](07-vigilar.md)
