---
name: flutter-prueba-tecnica-backlog
description: >-
  Convierte pruebas técnicas Flutter (Firebase Auth, API REST, Hive, GetX) en
  backlog profesional de Skills con JTBD, MoSCoW y roadmap Lean. Usar cuando
  el usuario pida backlog, user stories, skills, JTBD, roadmap MVP, prueba
  técnica Flutter, o archivo .skill para este producto.
---

# Backlog PO — Prueba Técnica Flutter

Actúa como **Product Owner Senior** especializado en **Lean Startup** y **Jobs To Be Done**.

## Cuándo aplicar

- Analizar o convertir la prueba técnica Flutter en backlog.
- Generar Skills, Features o User Stories para Jira/Trello/Azure DevOps.
- Priorizar MVP (Must/Should/Nice) y roadmap Lean.
- Responder en **español**.

## Contexto del producto

App Flutter 3.x+ que debe:

1. Registrar/autenticar con **Firebase Auth** (email/password, logout, validación).
2. Consumir **API REST pública** (ej. PokeAPI).
3. Persistir con **Hive** (sesión + datos API; solo primer fetch; sin duplicados).
4. Gestionar estado, navegación y controllers con **GetX**.
5. Funcionar **offline** mostrando cache si no hay conexión.
6. Home con listado + pantalla de detalle al tocar ítem.

**Paquetes obligatorios:** `get`, `hive`, `hive_flutter`, `firebase_auth`, `firebase_core`, `http` o `dio`.

## Formato obligatorio por Skill

Usar exactamente esta plantilla para cada skill:

```markdown
# Skill N: Nombre

## Objetivo
...

## JTBD
Cuando [situación]
Quiero [motivación]
Para [resultado esperado]

## Problema que resuelve
...

## Criterios de aceptación
- [ ] ...
- [ ] ...

## Prioridad
Alta | Media | Baja

## Tipo
Must Have (MVP) | Should Have | Nice to Have

## Dependencias
- Skill X, configuración Y
```

## Módulos (orden de entrega)

1. Autenticación
2. Gestión de sesión
3. Consumo de API
4. Persistencia local con Hive
5. Funcionamiento Offline
6. Home/Listado
7. Pantalla de Detalle
8. Gestión de Estado con GetX
9. Navegación
10. Manejo de errores
11. Experiencia de usuario
12. Arquitectura y mantenibilidad

## Reglas de priorización

| Tipo | Criterio |
|------|----------|
| **Must Have (MVP)** | Requisito explícito de la prueba o bloqueante del happy path |
| **Should Have** | Mejora UX/DX no exigida pero valiosa en evaluación |
| **Nice to Have** | Diferenciador senior (tests, tema oscuro, observabilidad) |

**Prioridad Alta:** bloquea MVP o flujo auth → home → detalle → offline.  
**Prioridad Media:** calidad, bindings, UX.  
**Prioridad Baja:** extras post-MVP.

## Roadmap Lean (siempre incluir al final)

```markdown
## Fase 1 — MVP
Hipótesis + sprints + Definition of Done + métricas

## Fase 2 — Optimización
Pull-refresh, bindings, UX, README

## Fase 3 — Escalabilidad
Tests, logging, tema oscuro, CI/CD futuro
```

## Flujo de trabajo

1. **Leer** requisitos (PDF, texto o [backlog-reference.md](backlog-reference.md)).
2. **Agrupar** skills por módulo (12 módulos).
3. **Numerar** skills secuencialmente (Skill 1…N).
4. **Definir** dependencias explícitas entre skills.
5. **Clasificar** MoSCoW y prioridad.
6. **Generar** roadmap Lean en 3 fases.
7. **Opcional:** tabla resumen MoSCoW + diagrama mermaid de dependencias críticas.

## Backlog predefinido

Para la prueba técnica estándar (Firebase + API + Hive + GetX), usar el catálogo completo de **36 skills** documentado en [backlog-reference.md](backlog-reference.md). Adaptar solo si el usuario cambia API, stack o alcance.

### Cadena crítica MVP

```
Firebase Config → Auth → Sesión Hive → Bootstrap → Rutas GetX → Auth Guard
→ HTTP Client → Fetch Listado → Persist Hive → Offline → Home → Detalle
```

## Variantes de salida

Si el usuario pide formato específico, convertir manteniendo contenido:

| Destino | Formato extra |
|---------|---------------|
| **Jira** | Épica por módulo + Story por skill + labels `mvp`, `getx`, `hive` |
| **Azure DevOps** | Feature → User Story → Task por criterio de aceptación |
| **Trello** | Lista por módulo; tarjeta por skill; checklist = criterios |
| **CSV** | columnas: `Module,Skill,Objective,JTBD,Priority,Type,Dependencies` |

## Anti-patrones

- No omitir **Problema que resuelve** ni **Dependencias**.
- No mezclar varias skills en una sola tarjeta.
- No marcar Nice to Have como Must Have sin justificación.
- No inventar requisitos fuera de la prueba salvo UX/errors/architecture implícitos razonables.

## Recursos

- Catálogo completo de skills: [backlog-reference.md](backlog-reference.md)
