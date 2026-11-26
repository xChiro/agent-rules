# Agent-rules para Devin Local y Devin CLI

Los perfiles compartidos de planificación, implementación, seguridad, revisión de PR y documentación, con el diagrama y las decisiones de enrutamiento, están en [portfolio-agents.md](portfolio-agents.md). Se instalan junto con las skills mediante `tools/devin/install-global.py`; no ejecutan tareas por sí solos.

Esta versión adapta los **39 workflows y 9 skills** del catálogo canónico a
skills nativas de Devin. Cada `skills/<nombre>/SKILL.md` conserva la descripción,
el ID y un enlace al procedimiento original. Las reglas, gates y plantillas se
leen del mismo checkout; no se mantienen copias de sus cuerpos.

## Instalar y verificar

Desde la raíz de `agent-rules`:

```bash
python3 tools/devin/generate-skills.py
python3 tools/devin/install-global.py
python3 tools/devin/install-global.py --check
```

El instalador publica enlaces en `~/.config/devin/skills/` y `~/.config/devin/agents/` o en
`$XDG_CONFIG_HOME/devin/skills/`. `--skills-dir <ruta>` permite elegir otro
destino. `--agents-dir <ruta>` permite elegir el directorio de perfiles. No reemplaza skills ni perfiles ajenos que tengan el mismo nombre; detecta todos
los conflictos antes de publicar. Conserva este checkout en su ubicación:
los enlaces instalados dependen de él. Si lo mueves, actualiza los enlaces.

Abre una nueva conversación de Devin Local y prueba:

```text
/common-sdd-spec
/common-sdd-fix-bug
/go-sdd-implement-change
/csharp-sdd-implement-change
/react-implement-feature
```

Para una tarea que puede tocar varios repositorios de **un mismo proyecto**, inicia
Devin desde `/Users/chiro/Projects/HBK`, `/Users/chiro/Projects/org-radio` o
`/Users/chiro/Projects/Biaani` y escribe `/common-sdd-portfolio-change` seguido
del resultado que necesitas. El agente principal descubre los repositorios
afectados, propone un único plan con pruebas y trabajo paralelo, pide una
aprobación inicial, coordina los perfiles y solicita una revisión final cuando
todos los checks aplicables pasan. Este workflow corre en el agente principal;
los perfiles `portfolio-*` son subagentes para tareas acotadas.

```bash
cd /Users/chiro/Projects/HBK
devin
```

En la conversación: `/common-sdd-portfolio-change agrega la capacidad solicitada`.

Devin puede pedir permisos de herramientas según el modo del CLI; esos permisos
son distintos de las dos aprobaciones SDD. Consulta el
[flujo y límites de concurrencia](portfolio-agents.md).

También puedes pedir el ID canónico exacto, por ejemplo:
`Usa WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW para diagnosticar este defecto`.
El mapa completo está en [catalog.tsv](catalog.tsv) y las instrucciones de
resolución están en [routing.md](routing.md).

## Mantener la versión de Devin

Edita las fuentes en `common/` y `languages/`, vuelve a ejecutar el generador y
versiona los cambios de `devin/` junto con las fuentes. Los procedimientos se
leen directamente del catálogo; los enlaces globales reflejan los cambios sin
reinstalación. El generador actualiza nombres, descripciones y rutas y permite
detectar diferencias con `--check`.

```bash
python3 tools/devin/generate-skills.py --check
python3 -B tools/tests/devin-skills.test.py
bash tools/validate-agent-catalog.sh
```

Las skills permiten invocación explícita y selección por el modelo, sin otorgar
permisos adicionales ni cambiar modelos. Los triggers del catálogo no crean
hooks ni jobs, y las skills de origen `always_on` no se inyectan globalmente.
La instalación Windsurf/Cascade existente sigue siendo independiente.

Devin Local sustituye los workflows de Cascade por skills:
[limitaciones de Devin Local](https://docs.devin.ai/desktop/devin-local#limitations)
y [formato y ubicaciones de skills](https://docs.devin.ai/cli/extensibility/skills/overview).
