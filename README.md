# BodyTech Pokédex

App Flutter de prueba técnica con **Clean Architecture**, **GetX**, **Firebase Auth**, **Hive** y **PokeAPI**.

## Requisitos

- Flutter 3.x+
- Cuenta Firebase
- Android Studio / Xcode (para dispositivos móviles)

## Setup rápido

```bash
flutter pub get
```

### Firebase

1. Crea un proyecto en [Firebase Console](https://console.firebase.google.com/).
2. Habilita **Email/Password** en Authentication.
3. Instala y configura FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

#### Windows: `flutterfire` no se reconoce

Tras `dart pub global activate`, el ejecutable queda en:

`%LOCALAPPDATA%\Pub\Cache\bin`

**Opción A — Solo en esta sesión de PowerShell:**

```powershell
$env:Path = "$env:LOCALAPPDATA\Pub\Cache\bin;$env:Path"
flutterfire configure
```

**Opción B — Agregar al PATH de forma permanente (PowerShell):**

```powershell
[Environment]::SetEnvironmentVariable(
  "Path",
  [Environment]::GetEnvironmentVariable("Path", "User") + ";$env:LOCALAPPDATA\Pub\Cache\bin",
  "User"
)
```

Cierra y vuelve a abrir la terminal, luego ejecuta `flutterfire configure`.

**Opción C — Sin tocar el PATH:**

```powershell
& "$env:LOCALAPPDATA\Pub\Cache\bin\flutterfire.bat" configure
```

#### Error: Failed to list/create Firebase projects (401)

Suele deberse a **credenciales expiradas** en Firebase CLI. En `firebase-debug.log` verás `401 Unauthenticated` y `refreshing access token ... 400`.

**Solución:**

```powershell
# 1. Reinstalar Firebase CLI (si firebase --version falla)
npm install -g firebase-tools

# 2. Cerrar sesión y volver a autenticarse
firebase logout
firebase login --reauth

# 3. Verificar que ves tus proyectos
firebase projects:list

# 4. Configurar FlutterFire
flutterfire configure
```

**Alternativa sin CLI:** crea el proyecto en [Firebase Console](https://console.firebase.google.com/) → Authentication → Email/Password → agrega app Android con package `com.bodytech.bodytech` → descarga `google-services.json` a `android/app/`. Luego ejecuta `flutterfire configure` solo para generar `firebase_options.dart`, o crea el archivo manualmente desde la consola.

4. Actualiza `lib/main.dart` si generas `firebase_options.dart`:

```dart
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

5. Coloca `google-services.json` (Android) y `GoogleService-Info.plist` (iOS).

## Ejecutar

```bash
flutter run
```

## Estructura del proyecto

```
lib/
├── core/                    # Constantes, errores, red, tema, utilidades
│   ├── constants/
│   ├── error/
│   ├── network/
│   ├── theme/
│   └── utils/
├── data/                    # Capa de datos
│   ├── datasources/
│   │   ├── local/           # Hive
│   │   └── remote/          # Dio + PokeAPI
│   ├── models/
│   └── repositories/        # Implementaciones
├── domain/                  # Reglas de negocio puras
│   ├── entities/
│   └── repositories/        # Contratos abstractos
├── presentation/            # UI + GetX Controllers
│   ├── controllers/
│   ├── pages/
│   └── widgets/
├── routes/                  # GetPages + middleware
├── bindings/                # Inyección de dependencias GetX
├── services/                # AuthService, Dio, Hive
└── main.dart
```

## Flujo principal

1. **Splash** → evalúa sesión Hive + Firebase → Login o Home.
2. **Auth** → registro/login → persiste sesión en Hive.
3. **Home** → online: API PokeAPI; offline: cache Hive.
4. **Detalle** → fetch por id; cache por `detail_{id}`.

## Documentación

Ver [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) para análisis Lean, JTBD, decisiones técnicas y estrategia offline-first.

## Paquetes

| Paquete | Uso |
|---------|-----|
| get | Estado, navegación, DI |
| hive / hive_flutter | Persistencia local |
| firebase_core / firebase_auth | Autenticación |
| dio | Cliente HTTP |
| connectivity_plus | Detección offline |

## Scripts útiles

```bash
flutter analyze
flutter test
flutter test --coverage   # genera coverage/lcov.info
```

### Suite de tests unitarios

| Archivo | Qué cubre |
|---------|-----------|
| `test/validators_test.dart` | Validación email/password |
| `test/pokemon_repository_impl_test.dart` | Offline-first, cache primer fetch, fallbacks |
| `test/auth_repository_impl_test.dart` | Login, registro, logout, sesión activa |
| `test/pokemon_detail_cache_test.dart` | Round-trip Hive del detalle |
| `test/pokemon_list_item_model_test.dart` | Parseo API y cache del listado |

Dependencias de test: `mocktail`, `firebase_auth_mocks`.
