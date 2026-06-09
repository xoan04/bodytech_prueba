# Referencia — Backlog Prueba Técnica Flutter

Catálogo de 36 skills predefinidas. Usar como base; regenerar con plantilla del SKILL.md si el usuario pide salida completa.

---

## Módulo 1: Autenticación

### Skill 1: Registro de usuario con email y contraseña
- **Objetivo:** Crear cuenta vía Firebase Auth.
- **JTBD:** Cuando uso la app por primera vez / Quiero registrarme / Para acceder de forma segura.
- **Problema:** Sin registro no hay identidad ni acceso controlado.
- **CA:** Formulario email+password; `createUserWithEmailAndPassword`; redirect Home; errores Firebase visibles; no enviar si validación falla.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Firebase Core/Auth

### Skill 2: Inicio de sesión con email y contraseña
- **Objetivo:** Acceso para usuarios existentes.
- **JTBD:** Cuando ya tengo cuenta / Quiero iniciar sesión / Para entrar sin registrarme de nuevo.
- **Problema:** Usuarios recurrentes necesitan acceso sin fricción.
- **CA:** Formulario login; `signInWithEmailAndPassword`; redirect Home; errores claros; enlace a registro.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 1, Firebase Auth

### Skill 3: Cierre de sesión
- **Objetivo:** Control de sesión activa.
- **JTBD:** Cuando termino de usar la app / Quiero cerrar sesión / Para proteger mi cuenta.
- **Problema:** Sesión indefinida = riesgo de privacidad.
- **CA:** Acción visible; `signOut()`; limpiar Hive; redirect Login; Home bloqueado post-logout.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 2, Skill 5

### Skill 4: Validación de formularios de autenticación
- **Objetivo:** Validación previa en cliente.
- **JTBD:** Cuando completo login/registro / Quiero ver errores antes de enviar / Para corregir sin intentos fallidos.
- **Problema:** Formularios sin validación = mala UX y rechazos Firebase.
- **CA:** Campos no vacíos; email válido; password ≥6 chars; mensajes inline; aplica en login y registro.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 1, 2

---

## Módulo 2: Gestión de sesión

### Skill 5: Persistencia de sesión del usuario en Hive
- **Objetivo:** Recordar sesión entre aperturas.
- **JTBD:** Cuando cierro y reabro la app / Quiero que recuerde mi sesión / Para ir directo al Home.
- **Problema:** Login repetido aumenta abandono.
- **CA:** Guardar sesión post login/registro; consultar Hive al arranque; borrar en logout; modelo tipado Hive.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 10, Skills 1-2

### Skill 6: Restauración automática de sesión al arranque
- **Objetivo:** Bootstrap que resuelve destino inicial.
- **JTBD:** Cuando abro la app / Quiero que decida login o Home / Para no perder tiempo.
- **Problema:** Sin bootstrap, UX inconsistente de sesión.
- **CA:** Evalúa Hive + Firebase; autenticado→Home; no autenticado→Login; splash loading; invalidar Hive si Firebase rechaza.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 5, Skill 23

---

## Módulo 3: Consumo de API

### Skill 7: Configuración del cliente HTTP (dio/http)
- **Objetivo:** Capa de red reutilizable.
- **JTBD:** Cuando necesito datos remotos / Quiero cliente centralizado / Para consumo predecible.
- **Problema:** HTTP disperso dificulta mantenimiento.
- **CA:** Paquete obligatorio; servicio con base URL; modelos tipados; timeouts; inyectable GetX.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 32

### Skill 8: Obtención del listado desde API REST
- **Objetivo:** Alimentar Home desde API pública.
- **JTBD:** Cuando entro al Home online / Quiero listado actualizado / Para explorar datos.
- **Problema:** Sin fetch remoto no hay valor central.
- **CA:** Endpoint listado; parse a modelos; expuesto en HomeController; persistir Hive solo primer fetch; errores al controller.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 7, Skill 11

### Skill 9: Obtención del detalle de un ítem
- **Objetivo:** Información completa del ítem.
- **JTBD:** Cuando selecciono un ítem / Quiero ver detalle completo / Para conocer sus características.
- **Problema:** Listado es resumido.
- **CA:** Endpoint detalle por id; campos relevantes; loading/data/error; online→API; modelo tipado.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 7, Skill 18

---

## Módulo 4: Persistencia local con Hive

### Skill 10: Inicialización y configuración de Hive
- **Objetivo:** Motor local listo al arranque.
- **JTBD:** Cuando la app arranca / Quiero storage listo / Para leer/escribir sin crashes.
- **Problema:** Hive sin init = runtime errors.
- **CA:** `hive`+`hive_flutter`; `Hive.initFlutter()` en main; boxes abiertos; adaptadores registrados.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Ninguna

### Skill 11: Almacenamiento local de datos de la API
- **Objetivo:** Cache del listado para offline.
- **JTBD:** Cuando obtengo datos por primera vez / Quiero guardarlos local / Para usarlos sin internet.
- **Problema:** Sin persistencia, offline = app vacía.
- **CA:** Guardar tras primer fetch; leer en offline; modelo consistente; escritura async.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 10, Skill 8

### Skill 12: Prevención de datos duplicados en Hive
- **Objetivo:** Integridad del almacén local.
- **JTBD:** Cuando guardo datos / Quiero evitar duplicados / Para listado consistente.
- **Problema:** Re-guardados distorsionan listado.
- **CA:** Clave única por id; upsert idempotente; sin ítems repetidos en UI; estrategia documentada.
- **Prioridad:** Media | **Tipo:** Must Have | **Deps:** Skill 11

---

## Módulo 5: Funcionamiento Offline

### Skill 13: Detección de conectividad de red
- **Objetivo:** Elegir fuente API vs local.
- **JTBD:** Cuando abro o refresco / Quiero que detecte internet / Para elegir fuente automática.
- **Problema:** Sin detección, falla API y no muestra cache.
- **CA:** Online/offline detectado; repository decide fuente; indicador offline; no bloquea cache.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 8, 11

### Skill 14: Fallback automático a datos locales sin conexión
- **Objetivo:** Mostrar cache sin red.
- **JTBD:** Cuando abro sin conexión / Quiero ver datos guardados / Para seguir usando la app.
- **Problema:** Requisito explícito de la prueba.
- **CA:** Offline+cache→listado; sin cache→empty amigable; no fetch prolongado; origen transparente.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 13, 11

---

## Módulo 6: Home / Listado

### Skill 15: Pantalla Home con listado de ítems
- **Objetivo:** Catálogo principal post-auth.
- **JTBD:** Cuando inicio sesión / Quiero ver listado claro / Para explorar y seleccionar.
- **Problema:** Home = pantalla core de valor.
- **CA:** Solo autenticados; ListView/GridView; tap→detalle; empty state.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 8, 16, 23

### Skill 16: Estados reactivos de carga en Home
- **Objetivo:** Comunicar loading/data/error.
- **JTBD:** Cuando Home carga o falla / Quiero indicadores claros / Para saber qué hacer.
- **Problema:** Pantallas en blanco = app rota.
- **CA:** Loading spinner; data=listado; error+mensaje+reintentar; GetX reactive; offline loading breve.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 17, 25

### Skill 17: Pull-to-refresh del listado
- **Objetivo:** Actualización manual online.
- **JTBD:** Cuando quiero datos frescos / Quiero pull-to-refresh / Para actualizar sin reiniciar.
- **Problema:** Mejora retención (no exigido).
- **CA:** RefreshIndicator; refetch online; feedback offline; no duplicar Hive.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** Skills 15, 12

---

## Módulo 7: Pantalla de Detalle

### Skill 18: Navegación desde listado a pantalla de detalle
- **Objetivo:** Home → Detalle con id.
- **JTBD:** Cuando toco un ítem / Quiero ir al detalle / Para ver toda su info.
- **Problema:** Requisito explícito de la prueba.
- **CA:** `Get.toNamed`; argumento id; back preserva listado; GetPages definidas.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 23, 15

### Skill 19: Pantalla de detalle con información completa
- **Objetivo:** Mostrar modelo completo.
- **JTBD:** Cuando estoy en detalle / Quiero info completa / Para entender el ítem.
- **Problema:** Listado incompleto por diseño.
- **CA:** Campos clave; imagen si API provee; loading/error; scroll; DetailController.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 9, 18

---

## Módulo 8: Gestión de Estado con GetX

### Skill 20: Controllers GetX por feature (Auth, Home, Detail)
- **Objetivo:** Lógica fuera de widgets.
- **JTBD:** Cuando mantengo la app / Quiero controllers separados / Para UI simple y testeable.
- **Problema:** Requisito explícito GetX controllers.
- **CA:** Auth/Home/Detail controllers; Get.put/lazyPut/Bindings; GetBuilder/Obx.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 32

### Skill 21: Manejo reactivo de estados (loading, data, errors)
- **Objetivo:** Patrón async uniforme.
- **JTBD:** Cuando hay operación async / Quiero UI reactiva / Para no usar setState manual.
- **Problema:** Requisito explícito de estados.
- **CA:** isLoading, data, errorMessage observables; patrón en Auth/Home/Detail; limpiar error en éxito.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 20

### Skill 22: Bindings GetX por ruta
- **Objetivo:** DI automática al navegar.
- **JTBD:** Cuando navego / Quiero deps resueltas solas / Para no instanciar en widgets.
- **Problema:** Controllers duplicados = bugs de estado.
- **CA:** Binding por ruta; servicios singleton; Get.delete si aplica; sin Get.put en UI.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** Skills 20, 23

---

## Módulo 9: Navegación

### Skill 23: Configuración de rutas con GetMaterialApp y GetPages
- **Objetivo:** Mapa de navegación declarativo.
- **JTBD:** Cuando navego / Quiero rutas centralizadas / Para flujos predecibles.
- **Problema:** Requisito explícito GetX navigation.
- **CA:** GetMaterialApp; rutas Splash, Login, Register, Home, Detail; Get.toNamed/offAllNamed; ruta inicial bootstrap.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skill 6

### Skill 24: Guard de autenticación en rutas protegidas
- **Objetivo:** Bloquear Home/Detail sin sesión.
- **JTBD:** Cuando no estoy autenticado / Quiero redirect a login / Para proteger contenido.
- **Problema:** Rutas abiertas invalidan auth.
- **CA:** GetMiddleware; sin sesión→Login; logout→offAllNamed Login; compatible con bootstrap.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 23, 5

---

## Módulo 10: Manejo de errores

### Skill 25: Manejo de errores de red y API
- **Objetivo:** Fallos HTTP traducidos a UX.
- **JTBD:** Cuando falla la API / Quiero mensaje y reintentar / Para no quedar bloqueado.
- **Problema:** Excepciones no capturadas rompen flujo.
- **CA:** Timeout/4xx/5xx/offline capturados; errorMessage reactivo; reintentar; offline+cache graceful.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 7, 21

### Skill 26: Manejo de errores de Firebase Authentication
- **Objetivo:** Códigos Firebase → mensajes ES.
- **JTBD:** Cuando falla auth / Quiero entender el error / Para corregir credenciales.
- **Problema:** Códigos crudos confunden.
- **CA:** Mapa códigos→mensajes; SnackBar/inline; loading off; sin stack trace al usuario.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Skills 1-2, 21

### Skill 27: Estrategia global de logging y errores no controlados
- **Objetivo:** Diagnóstico de errores inesperados.
- **JTBD:** Cuando hay error inesperado / Quiero que quede registrado / Para corregir rápido.
- **Problema:** Errores silenciosos retrasan debug.
- **CA:** FlutterError.onError; contexto en logs; mensaje genérico al usuario; no loguear secrets.
- **Prioridad:** Baja | **Tipo:** Nice to Have | **Deps:** Skills 25-26

---

## Módulo 11: Experiencia de usuario

### Skill 28: Diseño de formularios de auth accesibles y claros
- **Objetivo:** Minimizar fricción login/registro.
- **JTBD:** Cuando me autentico / Quiero formularios claros / Para completar sin confusión.
- **Problema:** Formularios pobres = abandono.
- **CA:** Labels/hints; toggle password; submit disabled en loading; teclados correctos; responsive.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** Skill 4

### Skill 29: Empty states informativos
- **Objetivo:** Guiar cuando no hay datos.
- **JTBD:** Cuando no hay ítems / Quiero mensaje explicativo / Para saber qué hacer.
- **Problema:** Lista vacía parece bug.
- **CA:** Icono+mensaje+CTA; distinguir sin cache vs error; accesible.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** Skills 15-16

### Skill 30: Feedback visual consistente
- **Objetivo:** Micro-interacciones unificadas.
- **JTBD:** Cuando actúo en la app / Quiero feedback inmediato / Para confiar en la respuesta.
- **Problema:** Inconsistencia reduce calidad percibida.
- **CA:** SnackBars login/logout; loaders consistentes; transiciones; targets táctiles ≥48dp.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** Skills 16, 21

### Skill 31: Tema claro/oscuro
- **Objetivo:** Confort visual opcional.
- **JTBD:** Cuando uso la app de noche / Quiero tema oscuro / Para reducir fatiga.
- **Problema:** Valor agregado no exigido.
- **CA:** ThemeData light/dark; toggle o system; contraste legible; persistencia opcional Hive.
- **Prioridad:** Baja | **Tipo:** Nice to Have | **Deps:** Skill 10

---

## Módulo 12: Arquitectura y mantenibilidad

### Skill 32: Estructura de proyecto por capas
- **Objetivo:** Código mantenible y evaluable.
- **JTBD:** Cuando el producto evoluciona / Quiero capas claras / Para extender sin romper.
- **Problema:** Spaghetti falla evaluación técnica.
- **CA:** controllers/views/models/services/routes/bindings; UI sin HTTP; repositories abstraen fuentes; README breve.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Ninguna

### Skill 33: Configuración de Firebase en Flutter
- **Objetivo:** Firebase Core+Auth en Android/iOS.
- **JTBD:** Cuando construyo la app / Quiero Firebase bien configurado / Para auth en dispositivos reales.
- **Problema:** Config incorrecta bloquea auth.
- **CA:** Paquetes instalados; google-services/GoogleService-Info; initializeApp en main; funciona en device; no secrets en repo.
- **Prioridad:** Alta | **Tipo:** Must Have | **Deps:** Ninguna

### Skill 34: Inyección de dependencias con GetX
- **Objetivo:** Servicios compartidos reutilizables.
- **JTBD:** Cuando un controller necesita API/Hive / Quiero inyección desacoplada / Para tests y cambios.
- **Problema:** Instancias duplicadas = inconsistencia.
- **CA:** ApiService, HiveService, AuthService en GetX; singleton donde aplique; main delgado.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** Skills 32, 22

### Skill 35: Documentación técnica y README
- **Objetivo:** Proyecto evaluable y ejecutable.
- **JTBD:** Cuando recibo el proyecto / Quiero setup claro / Para correr sin al autor.
- **Problema:** Sin docs falla evaluación.
- **CA:** README setup/Firebase/ejecución; paquetes; capturas; known issues; estructura carpetas.
- **Prioridad:** Media | **Tipo:** Should Have | **Deps:** MVP completo

### Skill 36: Tests unitarios de controllers y repositories
- **Objetivo:** Calidad automatizada.
- **JTBD:** Cuando refactorizo / Quiero tests / Para detectar regresiones.
- **Problema:** Diferenciador senior.
- **CA:** Tests AuthController; repository online/offline mock; anti-duplicados Hive; flutter test pasa.
- **Prioridad:** Baja | **Tipo:** Nice to Have | **Deps:** Skills 20, 32, 34

---

## Roadmap Lean

### Fase 1 — MVP (Semanas 1–2)
- **Hipótesis:** Usuario se registra, mantiene sesión, ve listado+detalle, offline básico.
- **Sprint 0:** Skills 32, 33, 10
- **Sprint 1:** Skills 1–6, 20–21, 23–24, 26
- **Sprint 2:** Skills 7–9, 11–16, 18–19, 25
- **DoD:** 100% Must Have; paquetes obligatorios; happy path sin crashes.

### Fase 2 — Optimización (Semanas 3–4)
- **Sprint 3:** Skills 17, 22, 28–30, 34
- **Sprint 4:** Skill 35 + regresión manual

### Fase 3 — Escalabilidad (Semanas 5+)
- **Sprint 5:** Skills 27, 36
- **Sprint 6:** Skill 31
- **Futuro:** cache detalle offline, i18n, paginación, Crashlytics, CI/CD.

## Resumen MoSCoW

| Tipo | Skills |
|------|--------|
| Must Have | 1–16, 18–21, 23–26, 32–33 |
| Should Have | 17, 22, 28–30, 34–35 |
| Nice to Have | 27, 31, 36 |
