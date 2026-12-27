# Seguridad en servidores Windows

Guía en español para **recuperar el acceso de forma legítima**, **endurecer** un Windows Server y **resolver problemas de unidades de red**. Incluye un script que revisa el equipo y genera un informe.

> **Regla de oro:** solo en equipos propios o con autorización escrita del dueño. Nada de bypass, cracking ni adivinar contraseñas.

## ¿Qué te está pasando?

| Situación | Empieza aquí |
|---|---|
| Perdí la contraseña de administrador | [Antes de empezar](docs/01-antes-de-empezar.md) → [Inventario y respaldo](docs/02-inventario-y-respaldo.md) → [Recuperar acceso](docs/03-recuperar-acceso.md) |
| Hubo virus o algo raro | [Respuesta a incidentes](docs/08-respuesta-a-incidentes.md) → [Limpiar después](docs/04-limpiar-despues.md) |
| La unidad Z: no conecta | [Unidad de red](docs/09-unidad-de-red.md) |
| Quiero saber qué tan seguro está | [Revisión automática](#revisión-automática-en-2-minutos) |
| Quiero asegurarlo | [Endurecer Windows Server](docs/05-endurecer.md) |
| Tengo un Windows viejo | [Fechas de fin de soporte](docs/10-fin-de-soporte.md) |

> ⚠️ **Windows Server 2016 deja de recibir actualizaciones gratuitas el 12 de enero de 2027.** Si lo usas, revisa [fin de soporte](docs/10-fin-de-soporte.md).

## Revisión automática en 2 minutos

1. Descarga este repositorio (**Code → Download ZIP**) y descomprímelo.
2. Entra a la carpeta `scripts`.
3. Clic derecho en `Revisar-Servidor.bat` → **Ejecutar como administrador**.
4. Se abre un informe con lo que está bien, lo que falla y qué hacer.

El script **solo lee** la configuración. No cambia nada. El informe queda en tu carpeta Documentos: es privado, no lo publiques. Más detalles en [scripts](scripts/README.md).

## El camino completo

```mermaid
flowchart LR
    A[Autorización<br>por escrito] --> B[Inventario y<br>respaldo]
    B --> C[Recuperar acceso<br>por vía oficial]
    C --> D[Limpiar y cambiar<br>contraseñas]
    D --> E[Endurecer]
    E --> F[Respaldos<br>3-2-1]
    F --> G[Vigilar]
    G -. incidente .-> D
```

## Contenido

1. [Antes de empezar: autorización, datos personales y laboratorio](docs/01-antes-de-empezar.md)
2. [Inventario y respaldo](docs/02-inventario-y-respaldo.md)
3. [Recuperar el acceso](docs/03-recuperar-acceso.md)
4. [Limpiar después del incidente](docs/04-limpiar-despues.md)
5. [Endurecer Windows Server](docs/05-endurecer.md)
6. [Respaldos](docs/06-respaldos.md)
7. [Vigilar: eventos y mantenimiento](docs/07-vigilar.md)
8. [Respuesta a incidentes](docs/08-respuesta-a-incidentes.md)
9. [Unidad de red: error «ya se está utilizando…» y otros](docs/09-unidad-de-red.md)
10. [Fin de soporte](docs/10-fin-de-soporte.md)
11. [Herramientas de apoyo](docs/11-herramientas.md)

**Plantillas:** [autorización](plantillas/autorizacion.md) · [bitácora](plantillas/bitacora.md) · [inventario (Excel)](plantillas/inventario.csv)

Todos los ejemplos usan nombres genéricos (`SERVIDOR`, `CARPETA`). Sin datos reales de personas ni de organizaciones.

## Licencia

MIT. Ver [LICENSE](LICENSE).

---

## Más herramientas gratis

- [Sitio y serie de herramientas](https://valent89.github.io/)
- [Perfil Valent89](https://github.com/Valent89)
- [Manual Buddy](https://github.com/Valent89/manual-buddy-chat-gratis)
- [OmniRoute + Open WebUI](https://github.com/Valent89/omniroute-openwebui-modelos-gratis)

⭐ Si te sirve, deja una estrella y compártelo.
