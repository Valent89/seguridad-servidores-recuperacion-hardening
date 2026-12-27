# 11. Herramientas de apoyo

**Lee el código antes de ejecutar cualquier script de terceros** y pruébalo en laboratorio.

## Endurecimiento

- [Security Compliance Toolkit de Microsoft](https://learn.microsoft.com/es-es/windows/security/operating-system-security/device-management/windows-security-configuration-framework/security-compliance-toolkit-10)
- [Windows Hardening Kit](https://github.com/cosasregistrosvarios/windows-hardening-kit)
- [Hardening (colección de guías)](https://github.com/Rogilio/Hardening)

## OSINT: solo datos propios o con permiso escrito

Sirven para ver qué información tuya o de tu organización es pública.

- [Sherlock](https://github.com/sherlock-project/sherlock): nombres de usuario en sitios públicos.
- [theHarvester](https://github.com/laramies/theHarvester): correos y subdominios de un dominio.
- [SpiderFoot](https://github.com/smicallef/spiderfoot): automatiza varias fuentes.

No las instales en el servidor: usa otro equipo. Requieren Python y Git.

**Sherlock**

```bat
py -m pip install --user pipx
py -m pipx ensurepath
pipx install sherlock-project
sherlock tu_usuario
```

**theHarvester** se instala desde su repositorio (el paquete del mismo nombre en PyPI es una versión 0.0.1 de 2019). Requiere [uv](https://docs.astral.sh/uv/) y Python 3.14; revisa su [guía oficial](https://github.com/laramies/theHarvester/wiki/Installation).

```bat
git clone https://github.com/laramies/theHarvester.git
cd theHarvester
uv sync
uv run theHarvester -d example.com -b crtsh
```

**SpiderFoot**, en un entorno virtual:

```bat
git clone https://github.com/smicallef/spiderfoot.git
cd spiderfoot
py -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python sf.py -l 127.0.0.1:5001
```

Su panel queda en `http://127.0.0.1:5001`, visible solo en tu equipo.
