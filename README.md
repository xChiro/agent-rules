# Agent Rules

[![License: CC0-1.0](https://img.shields.io/badge/license-CC0%201.0-lightgrey.svg)](https://creativecommons.org/publicdomain/zero/1.0/)

Catálogo reutilizable de reglas, workflows y skills para agentes de desarrollo. Su propósito es que Windsurf, Cascade y los plugins de JetBrains trabajen con un proceso consistente, trazable y orientado primero al dominio.

## ¿Qué es SDD?

**Spec-Driven Development (SDD)** significa que una especificación verificable dirige el cambio de software. Antes de modificar código se define qué problema se resuelve, qué comportamiento espera el usuario, qué reglas de negocio deben preservarse y qué evidencia demostrará que el resultado es correcto.

La spec no es un documento decorativo creado después de programar. Es el registro vivo que conecta:

```text
necesidad del usuario
  -> reglas y lenguaje del dominio
  -> escenarios de aceptación
  -> plan y tareas pequeñas
  -> tests y cambios de código
  -> evidencia de verificación
  -> documentación y cierre
```

Este repositorio combina cuatro prácticas complementarias:

- **SDD** conserva intención, decisiones, trazabilidad y evidencia.
- **BDD** descubre el valor, los ejemplos y el comportamiento en lenguaje de negocio.
- **TDD** conduce el diseño interno mediante ciclos RED, GREEN y BLUE; BLUE es el refactor obligatorio, con tests verdes, para production code y test code.
- **ATDD** demuestra el resultado observable desde el límite ejecutable del sistema.

## Negocio primero e implementación desde Application

El diseño comienza en el negocio, no en controladores, tablas, SDKs, colas ni frameworks. Antes de elegir detalles técnicos, la spec identifica:

- la capacidad de negocio y su bounded context;
- el lenguaje ubicuo y el significado preciso de sus términos;
- quién posee cada política: agregado, entidad, value object o servicio de dominio;
- invariantes, transiciones válidas e inválidas y eventos de dominio;
- ejemplos exitosos, contraejemplos y casos límite.

El primer RED ejecutable parte del caso de uso de Application y sus puertos necesarios; desde ese comportamiento se desarrollan las invariantes de Domain que falten. Descubrir el modelo en la spec no autoriza implementarlo antes de Application RED. Si el dominio no cambia, la spec debe declarar `domain: not_affected` y justificarlo con evidencia; no se inventan objetos de dominio para cambios que sólo afectan orquestación o entrega.

## Reglas, workflows y skills

Los tres tipos de artefacto tienen responsabilidades distintas:

| Artefacto | Función | Ejemplo |
|---|---|---|
| Regla | Restricción permanente que el agente debe respetar | Orden inside-out, aislamiento de tests o límites de arquitectura |
| Workflow | Procedimiento con fases, decisiones, gates y evidencia | Crear una spec, implementar un cambio o corregir un bug |
| Skill | Criterio especializado que mejora cómo se ejecuta el trabajo | Modelado DDD/CQRS o ingeniería backend senior |

Los nombres y `workflow_id` son parte de la interfaz del agente. El ID del frontmatter es la identidad canónica y el nombre estable del archivo debe reflejar ese ID; ninguno se renombra salvo que cambie materialmente la intención del artefacto.

### Tipos de activación

- `always_on`: baseline breve de una regla o skill; se carga cuando también coincide su scope o `globs`.
- `model_decision`: regla, skill o workflow especializado; el agente lo carga sólo cuando el alcance lo requiere.
- `manual`: workflow principal que el usuario o el agente invoca explícitamente.
- `automatic`: workflow disparado por una condición objetiva, por ejemplo validación de PR o checkpoint de contexto.

No se permiten otros valores de `trigger`. `always_on` se reserva para constituciones y perfiles compactos; una guía extensa o especializada debe usar `model_decision` para no consumir contexto en tareas ajenas.

### Carga y precedencia para IA

La memoria global es el bootstrap compacto. Para cada tarea, el agente carga un solo workflow principal, las reglas comunes requeridas por esa fase, un solo perfil de lenguaje y únicamente las reglas de boundary afectadas. No carga el catálogo completo ni varias skills que repitan el mismo baseline.

La [guía de carga por fase](./common/phase-loading.md) define qué fuentes leer
antes de cada acción, cómo reutilizar lecturas vigentes y cómo limitar las
salidas de herramientas. Es un mapa hacia los procedimientos canónicos, no
un resumen que sustituya sus requisitos ni un nuevo gate.

Las reglas comunes obligatorias fijan el mínimo de seguridad, gates y dirección de dependencias. Las reglas locales del proyecto prevalecen cuando son más específicas o estrictas y no relajan ese mínimo; las reglas de lenguaje y boundary sólo lo especializan. Si dos instrucciones del mismo nivel son incompatibles, el agente debe señalar los archivos y la contradicción durante la planificación, sin inventar una tercera política.

En Cascade puede pedirse un workflow por su ID exacto. Por ejemplo:

```text
Usa WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW para implementar este cambio.
Usa WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW para diagnosticar y corregir este defecto.
```

El agente debe abrir el archivo correspondiente, seguir sus gates y registrar el routing en la spec. No debe improvisar un workflow a partir del nombre ni sustituirlo por una lista genérica de pasos.

## Cómo se componen los workflows

Una tarea tiene un solo workflow principal y puede invocar workflows de apoyo. Los workflows comunes gobiernan el ciclo SDD; los de lenguaje adaptan la ejecución; los de REST, Lambda, SNS o SQS añaden detalles del límite sin reemplazar el ciclo principal.

Ejemplo para una funcionalidad REST en C#:

```text
WORKFLOW-COMMON_SDD_SPEC_WORKFLOW
  -> WORKFLOW-COMMON_BDD_SPECIFICATION_WORKFLOW
  -> WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW       # principal
       -> WORKFLOW-COMMON_REST_API_DESIGN_WORKFLOW      # apoyo
       -> WORKFLOW-CSHARP_REST_API_WORKFLOW             # adaptador
  -> gates de limpieza, seguridad, cobertura y documentación
  -> WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW
```

Un cambio vertical puede contener varios `work_type`, pero sigue perteneciendo a una sola spec y a un solo workflow de implementación:

```text
domain-rule
application-command
application-query
rest-endpoint
lambda-rest-endpoint
persistence-adapter
message-consumer
domain-event
sns-publisher
sqs-consumer
composition-root
boundary-integration-test
ci-pipeline
documentation
```

No se crea un workflow nuevo por endpoint, use case, repositorio, evento o registro de DI. Esas unidades se expresan como tareas pequeñas dentro del lifecycle.

## Selección del workflow principal

| Necesidad | Workflow principal |
|---|---|
| Crear o modificar una spec | [`WORKFLOW-COMMON_SDD_SPEC_WORKFLOW`](./common/workflows/common-sdd-spec.workflow.md) |
| Ejecutar el ciclo completo | [`WORKFLOW-COMMON_SDD_CHANGE_LIFECYCLE_WORKFLOW`](./common/workflows/common-sdd-change-lifecycle.workflow.md) |
| Corregir un defecto | [`WORKFLOW-COMMON_SDD_FIX_BUG_WORKFLOW`](./common/workflows/common-sdd-fix-bug.workflow.md) |
| Refactorizar sin cambiar comportamiento | [`WORKFLOW-COMMON_SDD_REFACTOR_LIFECYCLE_WORKFLOW`](./common/workflows/common-sdd-refactor-lifecycle.workflow.md) |
| Ejecutar el clean-up final de production, tests y componentes | [`WORKFLOW-COMMON_SDD_CLEAN_UP_GATE_WORKFLOW`](./common/workflows/common-sdd-clean-up-gate.workflow.md) |
| Refactorizar production code | [`WORKFLOW-COMMON_SDD_REFACTOR_PRODUCTION_CODE_WORKFLOW`](./common/workflows/common-sdd-refactor-production-code.workflow.md) |
| Refactorizar unit tests o tests frontend de componentes/páginas | [`WORKFLOW-COMMON_SDD_REFACTOR_UNIT_TESTS_WORKFLOW`](./common/workflows/common-sdd-refactor-unit-tests.workflow.md) |
| Refactorizar integration tests de infraestructura | [`WORKFLOW-COMMON_SDD_REFACTOR_INTEGRATION_TESTS_WORKFLOW`](./common/workflows/common-sdd-refactor-integration-tests.workflow.md) |
| Refactorizar HTTP integration tests | [`WORKFLOW-COMMON_SDD_REFACTOR_HTTP_TESTS_WORKFLOW`](./common/workflows/common-sdd-refactor-http-tests.workflow.md) |
| Migrar tests legacy a la estructura canónica | [`WORKFLOW-COMMON_SDD_MIGRATE_LEGACY_TESTS_WORKFLOW`](./common/workflows/common-sdd-migrate-legacy-tests.workflow.md) |
| Implementar backend Go | [`WORKFLOW-GO_SDD_IMPLEMENT_CHANGE_WORKFLOW`](./languages/go/workflows/go-sdd-implement-change.workflow.md) |
| Implementar backend C# | [`WORKFLOW-CSHARP_SDD_IMPLEMENT_CHANGE_WORKFLOW`](./languages/csharp/workflows/csharp-sdd-implement-change.workflow.md) |
| Implementar una feature React | [`WORKFLOW-REACT_IMPLEMENT_FEATURE_WORKFLOW`](./languages/react/workflows/react-implement-feature.workflow.md) |
| Cambiar un frontend web ligero | [`WORKFLOW-WEB_IMPLEMENT_FRONTEND_CHANGE_WORKFLOW`](./languages/web/workflows/web-implement-frontend-change.workflow.md) |
| Crear o modificar GitHub Actions | [`WORKFLOW-COMMON_SDD_CREATE_GITHUB_ACTIONS_PIPELINE_WORKFLOW`](./common/workflows/common-sdd-create-github-actions-pipeline.workflow.md) |
| Revisar un pull request | [`WORKFLOW-COMMON_REVIEW_PULL_REQUEST_WORKFLOW`](./common/workflows/common-review-pull-request.workflow.md) |
| Actualizar AI context/snapshot cuando aplique | [`WORKFLOW-COMMON_SDD_CONTEXT_SNAPSHOT_GATE_WORKFLOW`](./common/workflows/common-sdd-context-snapshot-gate.workflow.md) |
| Validar evidencia antes de consolidar | [`WORKFLOW-COMMON_SDD_VERIFY_SPEC_WORKFLOW`](./common/workflows/common-sdd-verify-spec.workflow.md) |
| Consolidar el delta y archivar el cambio | [`WORKFLOW-COMMON_SDD_CONSOLIDATE_ARCHIVE_WORKFLOW`](./common/workflows/common-sdd-consolidate-archive.workflow.md) |

La taxonomía completa y las equivalencias heredadas están en [common-workflow-taxonomy.md](./common/rules/common-workflow-taxonomy.md).

## Ciclo SDD e inside-out TDD

Todo cambio de comportamiento sigue este orden:

```text
descubrimiento read-only: capacidad canónica + riesgo + perfil
  -> presentar plan completo: delta, ejemplos BDD, pruebas, archivos y checks
  -> aprobación humana A: plan y pruebas
  -> crear sólo el perfil L1, L2 o L3 requerido
  -> Application RED primero -> check técnico Gate 3-APPLICATION
  -> Domain requerido: RED -> check técnico Gate 3-DOMAIN -> GREEN -> BLUE -> layer gate
  -> retomar Application: GREEN mínimo -> BLUE -> LAYER-GATE-APPLICATION
  -> si cambia producción externa: Boundary RED -> check técnico Gate 3-BOUNDARY
  -> Infrastructure -> Interface -> Composition/IaC
  -> Boundary GREEN a través del composition root real -> BLUE de capas externas
  -> gates de limpieza, seguridad, cobertura y documentación según el riesgo
  -> desplegar/levantar en local y probar el comportamiento afectado antes de STG o de crear el PR
  -> convergencia entre delta, código, tests y documentación
  -> aprobación humana B: revisión final del delta y evidencia
  -> consolidar en la spec canónica y archivar el cambio
  -> si aplica: actualizar AI context + snapshot + índice
```

Hay dos aprobaciones humanas: una del plan completo y sus pruebas antes de escribir la spec activa o empezar RED; otra del resultado final cuando los checks terminaron. Gate 3 sigue existiendo como revisión técnica automatizada de RED por capa, sin una pregunta adicional al usuario. Un check de Domain no desbloquea Application ni Boundary.

La revisión final aprueba el delta y su evidencia. Después, el workflow de consolidación actualiza la spec canónica en una ruta estable y mueve el expediente activo al archivo fechado; el estado nunca forma parte del nombre de la carpeta.

Para cambios ejecutables, el agente debe levantar la aplicación en local y probar el comportamiento afectado antes de la revisión final, de desplegar a STG o de crear un PR, incluso draft. Registra comandos, URL o punto de entrada, revisión probada, resultados e instrucciones para probar localmente. Si no existe una forma de desplegar en local o no funciona, debe explicar el bloqueo y preguntar al usuario cómo continuar; STG y la creación del PR esperan a que se resuelva o a una decisión explícita del usuario para ese cambio. Los cambios sólo de documentación o configuración de agentes usan checks nativos y justifican que el despliegue local no aplica. El contrato completo está en [la disciplina común](./common/rules/common-sdd-agentic-discipline.md#local-deployment-before-stg-and-pr-creation).

Cada capa requiere su propio RED y Gate 3 antes de modificar producción. Application RED inicia la primera ola; Domain requerido se completa en la siguiente y después se retoma Application hasta el core gate. La dependencia de inicio de Domain apunta a Application RED; la de cierre de Application apunta al gate de Domain. No se simulan entidades ni se duplican invariantes para adelantar GREEN. Un cambio exclusivo de Domain declara `application: not_affected` y empieza en su capa. Boundary RED sólo se crea cuando cambia producción externa; si no cambia, se conserva evidencia GREEN y se registra `not_affected`.

### Contrato test-first

Antes de editar código productivo, cada partición de comportamiento declara su `TEST-*`, tipo de test, capa/scope, comando standalone, fallo RED esperado y archivos productivos que desbloquea. El agente ejecuta un microciclo por partición:

```text
clasificar el test correcto
  -> escribir y ejecutar RED con producción intacta
  -> pasar el check técnico Gate 3 del scope
  -> implementar el GREEN mínimo sólo en archivos mapeados
  -> verificar GREEN
  -> ejecutar BLUE: refactorizar producción y tests manteniendo GREEN
  -> verificar < 150 líneas físicas, Value Objects con semántica real y Clean Architecture
```

BLUE no es una revisión opcional al final. Después de cada GREEN revisa y mejora
el production code y su test code: nombres, responsabilidades, duplicación,
fixtures/doubles, Value Objects cuando poseen validación o invariantes, SOLID,
CQRS y dependencias de Clean Architecture. Cada archivo mantenido de source,
tests, configuración, CI o scripts debe quedar en menos de 150 líneas físicas;
exactamente 150 falla. Si el refactor requiere comportamiento nuevo, BLUE se
detiene y comienza otro RED aprobado.

La selección base es:

- `unit`: Domain, Application y lógica frontend pura;
- `component`: componentes, hooks, páginas, rutas, accesibilidad e interacción frontend;
- `integration/http`: entrada pública REST, mensaje, worker o CLI y composición real;
- `integration/infrastructure`: use case con adapter y recurso local real;
- `contract`: validación ejecutable de CI, IaC, schemas o configuración;
- `e2e`: evidencia adicional para journeys críticos, nunca reemplazo del RED propietario.

QA manual/visual, build, lint, typecheck, cobertura o un test agregado después de implementar son evidencia complementaria; nunca desbloquean producción. Si falta el harness, sólo se puede crear el mínimo setup de test sin comportamiento productivo y después demostrar RED.

## Persistencia y perfiles de artefactos

SDD separa la verdad vigente del expediente temporal del cambio:

```text
specs/
  index.md
  capabilities/                    # qué es verdad hoy
    party-lifecycle/
      spec.md
  changes/
    active/                        # qué se propone o implementa ahora
      CHG-0123-add-visibility/
        change.md
        delta.md
        design.md
        tasks.md
    archive/2026/                  # evidencia terminada
      CHG-0122-fix-invite/
  decisions/                       # sólo decisiones duraderas
```

Al finalizar, el delta `ADDED/MODIFIED/REMOVED` se fusiona en la spec canónica y el cambio se archiva. Una corrección o evolución de una capacidad existente no crea otra spec permanente.

Los artefactos escalan por riesgo:

| Riesgo | Perfil |
| --- | --- |
| L0 | Sin carpeta SDD; diff/PR y validación nativa |
| L1 | Un `change.md` compacto |
| L2 | `change.md`, `delta.md`, `design.md`, `tasks.md` |
| L3 | L2 más `traceability.yaml`, `verification.md`, `security-review.md`, `rollout.md` |

`parallel-tracks.md`, `workflow-routing.md`, handoffs, checkpoints y snapshots sólo existen cuando se activa su condición. L1 usa trazabilidad directa requisito → test; L2 la mantiene compacta en `tasks.md`; sólo L3 exige trazabilidad exhaustiva.

Registra cada resultado una vez. En L2, `change.md` registra la decisión y enlaza a la evidencia, `delta.md` define el comportamiento, `design.md` conserva las decisiones técnicas y `tasks.md` concentra la trazabilidad y la evidencia. Registra RED y Gate 3 antes de GREEN; completa GREEN/BLUE al cerrar la microtarea. Reutiliza resultados verificables del runner o CI sin copiar logs. La captura no sustituye la clasificación de RED ni las aprobaciones.

Cuando se consume el 60% del contexto, [`WORKFLOW-COMMON_SDD_CONTEXT_CHECKPOINT_WORKFLOW`](./common/workflows/common-sdd-context-checkpoint.workflow.md) crea un handoff dentro del cambio activo. El snapshot final es condicional y apunta a la spec canónica estable y al cambio archivado.

## Modelo de tests backend

Los backends usan exactamente dos suites de runtime:

- `unit`: comportamiento de Domain y Application sin infraestructura externa.
- `integration`: suite bajo `tests/integration/` con dos scopes: `http/` como ruta canónica de compatibilidad para la entrada pública real e `infrastructure/` para adapters contra bases de datos, colas, caches y storage locales reales. En sistemas no HTTP, el primer scope usa la entrada real de mensaje, worker o CLI y se denomina boundary integration test, no HTTP test.

Domain, Application, HTTP integration e Infrastructure integration deben poder ejecutarse por separado, desde estado limpio y sin consumir fixtures o estado mutable de otra capa. HTTP e Infrastructure siguen siendo scopes de la misma suite `integration`. Las APIs de terceros se simulan con WireMock u otra herramienta equivalente; la infraestructura local se levanta con Docker, Testcontainers o emuladores fieles.

Los gates obligatorios incluyen limpieza, seguridad, documentación y cobertura de Domain de al menos 90%, medida exclusivamente con unit tests; integración y E2E siguen un plan por riesgo con procesos críticos, casos exitosos y bordes importantes, sin porcentaje obligatorio. Mutation testing y E2E crítico se activan según el riesgo. La política única está en [testing strategy](common/rules/common-testing-strategy.md).

Los [paquetes por fase](tools/context/README.md) cargan fuentes completas sin repetirlas para Devin Desktop y OpenHands. No cambian permisos, aprobaciones ni el catálogo fijado por consumidores existentes.

En Go, [`RULE-GO_TEST_ASSERTIONS`](./languages/go/rules/go-test-assertions.md) fija `testing` como runner y Testify (`assert`/`require`) como biblioteca de assertions del proyecto. Testify es una dependencia externa. Los tests nuevos o modificados usan `require.NoError` antes de comprobaciones que necesitan un resultado válido y `assert.NoError` cuando pueden continuar; las expectativas se expresan con assertions directas en `// Assert`, sin ramas manuales `if err != nil` con `t.Fatalf`.

## Dependency Injection por módulo

Cada módulo de negocio es dueño de su composición. El ejecutable conoce la entrada pública del módulo, pero no registra manualmente sus repositorios, handlers o servicios internos.

En C#, cada módulo expone un extension method por capa:

```text
Add<Module>Domain(...)
Add<Module>Application(...)
Add<Module>Infrastructure(...)
Add<Module>Interface(...)
Add<Module>Module(...)          # fachada que compone las capas
```

El composition root llama únicamente a `Add<Module>Module(...)`. Las reglas detalladas están en [csharp-dependency-injection.md](./languages/csharp/rules/csharp-dependency-injection.md).

En Go, cada módulo posee `internal/<module>/di`, donde construye sus dependencias y expone una entrada de módulo. `cmd` o el composition root importa esa entrada y no cablea los detalles internos de otros módulos. Véase [go-dependency-injection.md](./languages/go/rules/go-dependency-injection.md).

## Estructura del repositorio

```text
common/
  rules/       # constitución SDD, arquitectura, testing y guardrails
  workflows/   # lifecycle común y procedimientos de apoyo
  skills/      # capacidades reutilizables entre lenguajes
  templates/   # plantillas de evidencia y handoff

languages/
  csharp/      # reglas, workflows y skills de .NET
  go/          # reglas, workflows y skills de Go
  react/       # React + TypeScript + Vite
  web/         # frontend web ligero

tools/
  validate-sdd-change.sh
  validate-bdd-spec.sh
  create-sdd-context-checkpoint.sh
  windsurf/
```

`common/` contiene el comportamiento canónico compartido. Los directorios de lenguaje sólo agregan detalles de ejecución y no pueden relajar los gates comunes.

## Instalación global en Devin Local y Devin CLI

La versión de Devin vive en [`devin/`](./devin/README.md). Publica los workflows
como skills nativas y mantiene los procedimientos, reglas e IDs del catálogo
canónico compartido con Cascade:

```bash
python3 tools/devin/generate-skills.py
python3 tools/devin/install-global.py
python3 tools/devin/install-global.py --check
```

En una nueva conversación de Devin Local puedes usar `/common-sdd-spec`,
`/common-sdd-fix-bug` o `/go-sdd-implement-change`. La instalación global usa
`~/.config/devin/skills/`; no necesita archivos administrados en los proyectos
consumidores. Consulta el [mapa de IDs y skills](./devin/catalog.tsv).

Para coordinar varios repositorios o módulos de un solo proyecto, inicia Devin
en la raíz del proyecto y usa
`/common-sdd-portfolio-change`. El agente principal presenta un plan conjunto
con repositorios, dependencias, pruebas y trabajo paralelo para una sola
aprobación inicial; solicita una revisión final cuando toda la evidencia pasa.

## Instalación global en Windsurf y JetBrains

El repositorio es la fuente de verdad. No deben copiarse reglas administradas dentro de cada proyecto HBK.

```bash
bash tools/windsurf/install-global.sh
bash tools/windsurf/verify-global.sh
```

La instalación publica el catálogo de usuario en:

```text
~/.codeium/windsurf/common/
~/.codeium/windsurf/global_workflows/
~/.codeium/windsurf/skills/
~/.codeium/windsurf/memories/global_rules.md
```

En macOS también se publica el fallback de sistema en `/Library/Application Support/Windsurf/`. Si se requieren privilegios administrativos:

```bash
sudo bash tools/windsurf/install-system.sh
```

El instalador sincroniza el MCP compartido usado por Rider, GoLand y WebStorm. Sus roots incluyen `~/Projects/HBK` y este repositorio. Después de instalar o cambiar roots se deben reiniciar completamente los IDEs.

La resolución de un workflow sigue este orden:

1. catálogo canónico común o del lenguaje;
2. catálogo global de usuario;
3. fallback de sistema para JetBrains.

Los detalles de resolución y mantenimiento están en [tools/windsurf/README.md](./tools/windsurf/README.md).

## Features concurrentes y sesiones independientes

Cada feature concurrente usa su propia rama y worktree. Antes de escribir, el agente consulta los worktrees y reserva su alcance en un registro compartido fuera del código versionado: `<git-common-dir>/agent-coordination/registry.json`. El registro identifica sesiones, ramas, rutas, archivos/contratos, dependencias, responsable de integración y recursos reservados; sus actualizaciones se serializan con un lock atómico breve. También se registra la primera sesión para que las siguientes puedan descubrirla.

Los entornos locales separan puertos, proyectos Compose y datos por feature. Los recursos que no puedan aislarse se usan por turnos. Un responsable coordina la integración de una feature a la vez; las siguientes actualizan su base y repiten las pruebas afectadas. STG se reserva durante el despliegue y la ventana de verificación. Los clones o máquinas independientes necesitan un coordinador compartido explícito: el registro local sólo cubre sus worktrees vinculados.

El contrato completo, incluidas recuperación de reservas y continuidad de sesiones, está en [concurrent feature work](./common/rules/common-concurrent-feature-work.md). Estas reglas requieren agentes participantes; no instalan un servicio de bloqueo automático.

## Validación

El propio catálogo valida metadata, IDs, triggers, referencias, links, presupuesto `always_on` y thresholds compartidos mediante:

```bash
bash tools/validate-agent-catalog.sh
python3 -B tools/tests/testing-policy.test.py
python3 -B tools/tests/phase-packs.test.py
python3 -B tools/tests/devin-skills.test.py
python3 -B tools/devin/generate-skills.py --check
```

Los proyectos consumidores ejecutan la política SDD en CI mediante:

```bash
bash tools/validate-sdd-change.sh
```

La validación comprueba estructura, IDs, routing, riesgo, orden de capas y evidencia requerida. No reemplaza los tests, la revisión de seguridad, la cobertura ni los demás gates; sólo confirma que sus artefactos son coherentes.

Para verificar el catálogo instalado localmente:

```bash
bash tools/windsurf/verify-global.sh
```

## Fuente de verdad

- Las reglas reutilizables viven en `common/` y `languages/`.
- Las specs pertenecen al proyecto consumidor y viven en `specs/`.
- No se mantienen copias administradas en `.windsurf/`, `.agents/`, `.devin/`, `AGENTS.md` o `.windsurfrules` de cada proyecto.
- Los cambios al catálogo se realizan aquí, se validan y después se vuelven a publicar globalmente.

## Licencia

Este proyecto se publica bajo CC0 1.0 Universal. Véase [LICENSE.md](./LICENSE.md).
