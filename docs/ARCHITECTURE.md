# Arquitectura — BodyTech Pokédex

## 1. Análisis Lean

### Problema principal

Los usuarios móviles pierden acceso a información consultable cuando no tienen conexión estable. Depender 100% de red reduce productividad en desplazamientos, zonas con mala señal o modo avión.

### JTBD principal

> **Cuando** un usuario necesita consultar información rápidamente desde su dispositivo móvil,  
> **quiere** acceder a los datos incluso sin conexión,  
> **para** mantener su productividad y evitar depender de internet.

### Pains del usuario

| Pain | Impacto |
|------|---------|
| Sin internet = pantalla vacía | Abandono inmediato |
| Login repetido en cada apertura | Fricción y fatiga |
| Errores crípticos de API/Firebase | Desconfianza en la app |
| Espera sin feedback (loading) | Percepción de app rota |

### Gains esperados

- Consultar listado de Pokémon con o sin conexión.
- Sesión persistente: abrir la app y continuar donde quedó.
- Detalle informativo al seleccionar un ítem.
- Feedback claro en loading, error, empty y offline.

### MVP mínimo (aprobación prueba técnica)

| # | Funcionalidad | Obligatorio |
|---|---------------|-------------|
| 1 | Registro + login + logout Firebase | Sí |
| 2 | Validación formularios | Sí |
| 3 | Sesión persistida en Hive | Sí |
| 4 | Listado PokeAPI | Sí |
| 5 | Cache Hive (solo primer fetch listado) | Sí |
| 6 | Offline con datos cacheados | Sí |
| 7 | Pantalla detalle | Sí |
| 8 | GetX: controllers, rutas, estados | Sí |
| 9 | Anti-duplicados Hive | Sí |

### Qué NO construir (evitar sobreingeniería)

| Excluido | Razón Lean |
|----------|------------|
| Capa UseCases | Repositories + Controllers suficientes para MVP |
| BLoC / Riverpod | GetX ya cubre estado y DI exigidos |
| Paginación infinita | Fuera del alcance de la prueba |
| i18n / temas múltiples | No aporta al JTBD core |
| Microservicios / modularización excesiva | Complejidad sin validación de hipótesis |
| Tests E2E completos | Nice to have; no bloquea MVP |
| Cache de listado con TTL/sync | Requisito dice guardar solo en primer fetch |
| Social login / biometría | No solicitado |

---

## 2. Clean Architecture

```
┌─────────────────────────────────────────────┐
│           PRESENTATION (GetX)               │
│  Pages · Controllers · Widgets · Bindings   │
└─────────────────────┬───────────────────────┘
                      │ depende de
┌─────────────────────▼───────────────────────┐
│                 DOMAIN                      │
│     Entities · Repository interfaces        │
└─────────────────────▲───────────────────────┘
                      │ implementa
┌─────────────────────┴───────────────────────┐
│                  DATA                       │
│  Models · DataSources · Repository Impl     │
└─────────────────────┬───────────────────────┘
                      │
         ┌────────────┴────────────┐
         │ Remote (Dio)  Local (Hive) │
         └───────────────────────────┘
```

### SOLID aplicado

| Principio | Implementación |
|-----------|----------------|
| **S** | Cada controller una pantalla; cada datasource una fuente |
| **O** | Repositories extensibles sin modificar controllers |
| **L** | Impl sustituibles por mocks en tests |
| **I** | Interfaces pequeñas: `AuthRepository`, `PokemonRepository` |
| **D** | Controllers dependen de abstracciones, no de Dio/Firebase directo |

---

## 3. Diseño de estado (GetX)

Enum unificado en `core/utils/view_state.dart`:

```dart
enum ViewState { initial, loading, success, error, empty, offline }
```

| Estado | Cuándo | UI |
|--------|--------|-----|
| `initial` | Antes del primer fetch | Loader |
| `loading` | Operación async en curso | CircularProgressIndicator |
| `success` | Datos disponibles online | Listado / detalle |
| `error` | Fallo API/auth recuperable | Mensaje + Reintentar |
| `empty` | Respuesta vacía | Empty state |
| `offline` | Sin red + cache válida | Banner offline + datos |

Controllers exponen `Rx<ViewState> state` y listas/modelos reactivos con `.obs`.

---

## 4. Estrategia offline-first

```
                    ┌──────────────┐
                    │  Controller  │
                    └──────┬───────┘
                           │
                    ┌──────▼───────┐
                    │  Repository  │
                    └──────┬───────┘
                           │
              ┌────────────┴────────────┐
              │      NetworkInfo        │
              └────────────┬────────────┘
                           │
            ┌──────────────┴──────────────┐
            │ ONLINE          OFFLINE     │
            ▼                             ▼
     RemoteDataSource              LocalDataSource
            │                             │
            ▼                             │
     ¿hasListCache? ──NO──► cacheList     │
            │                             │
            └──────────► return data ◄────┘
```

### Listado

- **Online:** fetch API → si no hay cache previa, guardar en Hive → mostrar.
- **Online con cache:** fetch API → mostrar (no re-guardar listado, cumple "solo primer fetch").
- **Offline:** leer Hive → estado `offline`.

### Detalle

- **Online:** fetch API → `put('detail_{id}')` (upsert, sin duplicados).
- **Offline:** leer `detail_{id}` si existe; si no, error claro.

### Sesión

- Post login/registro: `session_box` → JSON `{uid, email}`.
- Logout: borrar Hive + Firebase signOut.

---

## 5. Autenticación (Clean Architecture)

| Capa | Componente | Responsabilidad |
|------|----------|-----------------|
| Service | `AuthService` | Wrapper Firebase Auth |
| Data | `AuthLocalDataSource` | Persistencia Hive |
| Data | `AuthRepositoryImpl` | Orquesta remote + local |
| Domain | `AuthRepository` | Contrato |
| Presentation | `LoginController` | Validación + signIn |
| Presentation | `RegisterController` | Validación + signUp |

---

## 6. Decisiones técnicas

| Decisión | Alternativa descartada | Motivo |
|----------|------------------------|--------|
| GetX Bindings | Get.put manual en widgets | DI centralizada, testeable |
| Dio | http | Interceptors, timeouts, mejor DX |
| JSON en Hive | hive_generator | Menos boilerplate para MVP |
| connectivity_plus | Solo catch de Dio | Detección explícita offline |
| Sin UseCases | Clean "estricto" | YAGNI para alcance de prueba |
| Failures como excepciones tipadas | Either/dartz | Simplicidad; GetX no exige FP |

---

## 7. Rutas y seguridad

| Ruta | Pantalla | Middleware |
|------|----------|------------|
| `/` | Splash | — |
| `/login` | Login | — |
| `/register` | Register | — |
| `/home` | Home | AuthMiddleware |
| `/detail` | Detail | AuthMiddleware |

---

## 8. Ejemplos por capa

### Domain — Entity

```dart
class PokemonListItem {
  const PokemonListItem({
    required this.id,
    required this.name,
    required this.imageUrl,
  });
  final int id;
  final String name;
  final String imageUrl;
}
```

### Data — Repository (offline-first)

```dart
if (connected) {
  final remoteList = await _remote.fetchPokemonList();
  if (!await _local.hasListCache()) {
    await _local.cacheList(remoteList);
  }
  return remoteList;
}
return _loadListFromCacheOrFail(offline: true);
```

### Presentation — Controller

```dart
final Rx<ViewState> state = ViewState.initial.obs;
final RxList<PokemonListItem> pokemonList = <PokemonListItem>[].obs;

Future<void> loadPokemon() async {
  state.value = ViewState.loading;
  try {
    final items = await _pokemonRepository.getPokemonList();
    pokemonList.assignAll(items);
    state.value = ViewState.success;
  } on NetworkFailure catch (e) {
    state.value = ViewState.offline;
    errorMessage.value = e.message;
  }
}
```

### Binding — DI

```dart
Get.put<PokemonRepository>(
  PokemonRepositoryImpl(
    remoteDataSource: Get.find(),
    localDataSource: Get.find(),
    networkInfo: Get.find(),
  ),
  permanent: true,
);
```

---

## 9. Roadmap post-MVP

1. **Fase 2:** Pull-refresh, tests unitarios de repositories.
2. **Fase 3:** Crashlytics, paginación, cache de detalle con política LRU.
