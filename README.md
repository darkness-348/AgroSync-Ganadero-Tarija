<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:1B5E20,100:66BB6A&height=220&section=header&text=AgroSync%20Ganadero%20Tarija&fontSize=46&fontColor=ffffff&animation=fadeIn&fontAlignY=38&desc=Offline-First%20%E2%80%A2%20SQLite%20%E2%80%A2%20UDF%20%E2%80%A2%20Active%20Recall&descAlignY=58&descSize=20" width="100%"/>

<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&size=22&pause=1000&color=2E7D32&center=true&vCenter=true&width=700&lines=Gesti%C3%B3n+ganadera+100%25+offline-first+%F0%9F%90%84;Arquitectura+reactiva+UDF+con+flutter_bloc+%E2%9A%99%EF%B8%8F;M%C3%B3dulo+Active+Recall+para+protocolos+SENASAG+%F0%9F%A7%A0" alt="Typing SVG" />

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![SQLite](https://img.shields.io/badge/SQLite-Offline--First-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://sqlite.org)
[![flutter_bloc](https://img.shields.io/badge/flutter__bloc-UDF-3366FF?style=for-the-badge&logo=bloc&logoColor=white)](https://bloclibrary.dev)
[![Tests](https://img.shields.io/badge/Tests-100%25%20passing-brightgreen?style=for-the-badge&logo=checkmarx&logoColor=white)]()
[![License](https://img.shields.io/badge/Licencia-Académica-lightgrey?style=for-the-badge)]()

**Primera versión funcional (v1.0)** · Facultad de Ingenierías · Aplicaciones Móviles I

</div>

<p align="center">
  <img src="docs/screenshots/campo_caraparari_productor.jpg" width="100%" alt="Hato ganadero y productor en un corral de Caraparí, Tarija" />
  <br/>
  <sub>Foto real tomada en campo en Caraparí, Tarija (no stock)</sub>
</p>

---

## 🎓 Universidad Privada Domingo Savio (UPDS)

| | |
| :-- | :-- |
| 🏛️ **Facultad** | Ingenierías |
| 📘 **Asignatura** | Aplicaciones Móviles I |
| 👨‍🏫 **Docente** | Ing. Nelson Huanca Victoria |
| 📝 **Actividad** | Actividades 5, 6 y 7 — Ecosistema Híbrido Offline-First (SQL Server + ASP.NET Core Web API + Flutter Clean Architecture + UDF + Isolates) |

### 👥 Equipo de Desarrollo

<div align="center">

| Integrante | 🧩 Responsabilidad técnica | 🌿 Rama |
| :-- | :-- | :--: |
| **Douglas Jesus Jair Salinas Prudencio** | Esquema SQLite, `SqliteAgroRepository`, CRUD offline-first | `feat/bd-crud` |
| **Susann Adriana Baldiviezo Castellanos** | Arquitectura **UDF** (`AgroEvent` → `AgroBloc` → `AgroState`), inyección de dependencias y control de errores | `feat/udf-bloc` |
| **Vidal Santiago Medina Quintanilla** | UI declarativa de alto contraste, validaciones y filtros | `feat/ui-declarativa` |
| **Fernando Luis Arias Segovia** | Módulo **Active Recall**, banco de protocolos SENASAG y tests | `feat/active-recall` |

</div>

---

## 📜 Tabla de Contenidos

1. [🐄 El problema en Tarija](#-el-problema-en-tarija)
2. [✨ Características principales](#-características-principales)
3. [🧠 Arquitectura: UI Declarativa + UDF](#-arquitectura-ui-declarativa--udf)
4. [🗄️ Esquema de la base de datos local](#️-esquema-de-la-base-de-datos-local)
5. [🧪 Módulo Active Recall](#-módulo-active-recall)
6. [📸 Capturas de la aplicación](#-capturas-de-la-aplicación)
7. [🚀 Cómo clonar, probar y ejecutar](#-cómo-clonar-probar-y-ejecutar)
8. [✅ Pruebas automatizadas](#-pruebas-automatizadas)
9. [🗺️ Hoja de ruta](#️-hoja-de-ruta)

---

## 🐄 El problema en Tarija

En la ganadería bovina extensiva del **Chaco tarijeño** (Yacuiba, Villa Montes y Caraparí) y los predios mixtos con sinergia vitivinícola del **Valle Central** (Uriondo y Valle de la Concepción), productores, vaqueros y veterinarios todavía dependen de **cuadernos físicos** y mensajería informal en zonas con señal móvil intermitente o nula.

> 💡 **AgroSync Ganadero Tarija** resuelve esto con una app **Flutter/Dart** *Offline-First*, persistencia real en **SQLite**, un ciclo **UDF (Unidirectional Data Flow)** con `flutter_bloc`, UI declarativa de alto contraste para trabajo en campo, y un módulo de **Active Recall** para entrenar y verificar protocolos críticos (cadena de frío SENASAG, bioseguridad y trazabilidad).

---

## ✨ Características principales

| 🧩 Módulo | 📋 Descripción |
| :--: | :-- |
| 🗃️ **CRUD completo offline** | Crear, leer, actualizar y eliminar fichas de ganado directamente contra SQLite, sin conexión. |
| 🔁 **Flujo unidireccional (UDF)** | `Vista → AgroEvent → AgroBloc → AgroRepository → AgroState inmutable → UI = f(Estado)`. |
| 🔒 **Integridad relacional** | `PRAGMA foreign_keys = ON`, claves UUID y control `estadoSync` para sincronización futura. |
| 🎨 **UI declarativa de campo** | Alto contraste, búsqueda, filtros y confirmaciones pensadas para uso con sol directo y manos ocupadas. |
| 🧠 **Active Recall agroindustrial** | Evocación activa, comparación "tu recuerdo" vs. protocolo oficial y autoevaluación con cola de refuerzo. |
| 🧪 **Cobertura de pruebas** | **17 pruebas automatizadas**: persistencia SQLite batch + reinicio, widgets UDF+CRUD, Active Recall, `Isolate.run`, `Stream` reactivo y 3 controles de error. |
| ⚡ **Concurrencia y Resiliencia** | Procesamiento masivo de 4.000 registros en `Isolate.run`/`compute`, inserción batch SQLite con `Stream` reactivo y controles de `TimeoutException`/`SocketException`, datos corruptos y `mounted`/`dispose`. |

---

## 🧠 Arquitectura Limpia (Clean Architecture) + UI Declarativa + UDF

El proyecto sigue **Clean Architecture** separada en 4 capas con inversión de dependencias estricta (`Presentation` → `Domain` ← `Data`, ensambladas en `Core/DI`), combinada con el ciclo cerrado **UDF (Unidirectional Data Flow)** mediante `flutter_bloc`:

```text
lib/
├── core/
│   ├── di/injection_container.dart          # Composition Root (DataSource -> Repo -> UseCases -> BLoC)
│   ├── errors/agro_failure.dart             # Fallos tipados de dominio
│   └── theme/app_theme.dart                 # Tema Material 3 de alto contraste para campo (RNF-01)
├── domain/                                  # 100% Dart puro (cero dependencias de Flutter o SQLite)
│   ├── entities/                            # Predio, Hato, Animal, ProtocoloRecall
│   ├── repositories/agro_repository.dart    # Contrato abstracto (DIP)
│   └── usecases/                            # CargarInventario, ObtenerAnimales, Crear/Actualizar/EliminarAnimal, SincronizarPendientes
├── data/                                    # Implementación de persistencia local offline-first
│   ├── datasources/                         # AgroLocalDataSource, SqliteLocalDataSource, WebLocalDataSource
│   ├── models/                              # PredioModel, HatoModel, AnimalModel (toMap / fromMap)
│   └── repositories/agro_repository_impl.dart
└── presentation/                            # UI Declarativa (UI = f(AgroState)) + UDF
    ├── bloc/                                # AgroEvent, AgroState, ActiveRecallState, AgroBloc
    ├── screens/                             # HomeShell, AnimalesScreen, ActiveRecallScreen
    └── widgets/                             # AnimalCard, AnimalFormDialog
```

```text
┌───────────────────────────┐   despacha AgroEvent   ┌─────────────────────┐
│  Presentation (Screens)   │ ─────────────────────▶ │      AgroBloc       │
│  AnimalesScreen /         │                        │ (presentation/bloc) │
│  ActiveRecallScreen       │ ◀───────────────────── │                     │
└───────────────────────────┘   nuevo AgroState      └──────────┬──────────┘
          ▲ BlocBuilder reconstruye UI = f(Estado)              │ invoca
          │                                                     ▼
          │                                          ┌─────────────────────┐
          │                                          │  Domain (UseCases)  │
          │                                          │  + AgroRepository   │
          │                                          └──────────┬──────────┘
          │                                                     │ implementa (DIP)
          │                                                     ▼
          └────────────── entidades inmutables ──────┌─────────────────────┐
                                                     │  Data (RepoImpl +   │
                                                     │  SQLite / Web DS)   │
                                                     └─────────────────────┘
```

- 🚫 **La UI nunca llama a SQLite ni a DataSources directamente** ni muta listas en memoria.
- 🏛️ **Dominio independiente (`lib/domain/`)**: entidades puras, contratos de repositorio y 6 Casos de Uso sin importar Flutter ni paquetes de base de datos.
- 📨 **Eventos** (`lib/presentation/bloc/agro_event.dart`): `CargarDatosInicialesEvent`, `BuscarAnimalesEvent`, `FiltrarEstadoSyncEvent`, `AgregarAnimalEvent`, `EditarAnimalEvent`, `EliminarAnimalEvent`, `SimularSincronizacionEvent`, eventos de Active Recall, etc.
- 🧊 **Estado inmutable** (`lib/presentation/bloc/agro_state.dart`): `AgroState` + `ActiveRecallState` con `Equatable`, reconstruido con `copyWith` en cada transición.
- 💉 **Inyección de dependencias** (`lib/core/di/injection_container.dart`): ensambla `AgroLocalDataSource` → `AgroRepositoryImpl` → `UseCases` → `AgroBloc`, permitiendo inyectar un repositorio simulado en tests sin tocar SQLite.
- 🛡️ **Control de errores**: cada caso de uso valida invariantes de dominio (`AgroFailure`) y cada *handler* del `AgroBloc` envuelve la ejecución en `try/catch` emitiendo estados limpios (`errorCarga` / `mensajeError`).

---

## 🗄️ Esquema de la base de datos local

Implementado en `lib/data/datasources/sqlite_local_datasource.dart` con `PRAGMA foreign_keys = ON`, claves UUID, fechas **ISO 8601** y control *offline-first* (`estadoSync`, `fechaActualizacion`):

| Tabla | 🔑 PK | 🔗 FK | Atributos principales | Control offline-first |
| :-- | :-- | :-- | :-- | :-- |
| `Usuario` | `idUsuario` | — | `nombreCompleto`, `rol`, `telefono` | `estadoSync`, `fechaActualizacion` |
| `Predio` | `idPredio` | `idUsuarioFK → Usuario` | `nombre`, `ubicacion`, `tipoActividad` | `estadoSync`, `fechaActualizacion` |
| `Hato` | `idHato` | `idPredioFK → Predio` | `nombre`, `capacidadMaxima` | `estadoSync`, `fechaActualizacion` |
| `Animal` | `idAnimal` | `idHatoFK → Hato` | `numeroCaravana (UNIQUE)`, `raza`, `sexo`, `fechaNacimiento`, `pesoActualKg`, `estado` | `estadoSync`, `fechaActualizacion` |
| `EventoSanitario` | `idEvento` | `idAnimalFK → Animal`, `idUsuarioFK → Usuario` | `tipoEvento`, `productoAplicado`, `dosis`, `validadoVeterinario`, `fechaEvento` | `estadoSync`, `fechaActualizacion` |

> 🌐 **Compatibilidad multiplataforma:** en Android, iOS y Desktop opera sobre **SQLite real** (`SqliteLocalDataSource` vía `sqflite` / `sqflite_common_ffi`). En navegador Web usa `WebLocalDataSource` (`localStorage`) bajo el mismo contrato `AgroLocalDataSource` y `AgroRepositoryImpl`, conservando los datos tras recargar la pestaña.

---

## 🧪 Módulo Active Recall

Ubicado en `lib/presentation/screens/active_recall_screen.dart` y alimentado por `lib/data/datasources/banco_protocolos_ganaderos.dart`, con 6 protocolos críticos de campo y normativa SENASAG:

1. 🙈 **Estado oculto:** se muestra la pregunta sobre la norma crítica (ej. cadena de frío 2 °C–8 °C) ocultando la respuesta oficial.
2. ✍️ **Evocación activa:** el operario debe escribir su recuerdo para habilitar **"Comparar con protocolo oficial"**.
3. ⚖️ **Comparación y autoevaluación:** se muestra **"Tu recuerdo"** junto al **"Protocolo oficial (referencia)"** y el usuario se autoevalúa:
   - ❌ **Olvidado** → se reencola cerca del inicio con refuerzo activo.
   - 🟡 **Bien** → se reencola al final de la sesión.
   - ✅ **Fácil** → se marca como dominado.

---

## 📸 Capturas de la aplicación

<div align="center">

| ➕ Crear (Create) | 📋 Listar y leer (Read) |
| :--: | :--: |
| <img src="docs/screenshots/crear_animal.png" width="420"/> | <img src="docs/screenshots/listado_read.png" width="420"/> |

| ✏️ Editar (Update) | 🗑️ Eliminar con confirmación (Delete) |
| :--: | :--: |
| <img src="docs/screenshots/editar_animal.png" width="420"/> | <img src="docs/screenshots/eliminar_confirmacion.png" width="420"/> |

| 🙈 Active Recall oculto | 🔍 Active Recall — comparación |
| :--: | :--: |
| <img src="docs/screenshots/active_recall_oculto.png" width="420"/> | <img src="docs/screenshots/active_recall_comparacion.png" width="420"/> |

</div>

---

## 🆕 Capturas de las funciones nuevas (Notas, Historial de Peso y Exportación)

<div align="center">

| 📝 Notas de campo (formulario) | 🏷️ Ficha con etiqueta "Con notas" |
| :--: | :--: |
| <img src="docs/screenshots/notas_formulario.jpg" width="340"/> | <img src="docs/screenshots/notas_chip.jpg" width="340"/> |

| 📈 Historial de peso (gráfico, fl_chart) | 📤 Menú Exportar (PDF / CSV) |
| :--: | :--: |
| <img src="docs/screenshots/historial_peso_grafico.jpg" width="340"/> | <img src="docs/screenshots/exportar_menu.jpg" width="340"/> |

| 🖨️ Vista previa del PDF exportado |
| :--: |
| <img src="docs/screenshots/exportar_pdf_preview.jpg" width="420"/> |

</div>

Todas las capturas se tomaron sobre el **.apk Release firmado** en un dispositivo Android físico.

---

## 🚀 Cómo clonar, probar y ejecutar

```bash
git clone https://github.com/darkness-348/AgroSync-Ganadero-Tarija.git
cd AgroSync-Ganadero-Tarija
flutter pub get
flutter analyze
flutter test -r expanded
flutter run
```

Para ejecutar en navegador local (Edge / Chrome):

```bash
flutter run -d web-server --web-port 8080 --web-hostname localhost
```

---

## 🌐 Ecosistema Híbrido Offline-First (Actividad 7 — 3 Nodos)

Implementado en la rama `feat/actividad7-ecosistema-hibrido` e integrado en `main`:

- **Nodo 1 — Base de Datos Central en Windows (SQL Server 2025):** Base `AgroSyncTarijaDb`, tabla `Animales` con `PK uniqueidentifier` (UUID global), `PesoActualKg DECIMAL(10,2)`, `UpdatedAtMs BIGINT` (Epoch UTC ms) e `IsDeleted BIT` (Soft Delete).
- **Nodo 2 — Web API Intermediaria (`backend/AgroSyncApi/`):** ASP.NET Core (.NET 10) + EF Core SQL Server + Swagger UI en `http://localhost:5050/swagger`:
  - Separación estricta MVC (`Models/AnimalSync.cs`, `DTOs/AnimalSyncDto.cs`, `Repositories/ISyncRepository.cs`, `SyncRepository.cs`, `Controllers/Api/SyncController.cs` sin `DbContext` directo).
  - `GET /api/sync/pull?since={epochMs}` (incluye `IsDeleted = true` para propagar borrados) y `POST /api/sync/push` en **transacción atómica**, con **idempotencia por UUID** y resolución de conflictos **Last-Write-Wins (LWW)**.
- **Nodo 3 — Cliente Offline-First (`lib/data/services/sync_engine.dart`):**
  - Entidad `Animal` con los 5 metadatos (`idAnimal` UUID, `remoteId`, `syncStatus`, `updatedAtMs`, `isDeleted`).
  - UI reactiva filtrando `isDeleted == false`, con llamadas HTTP estrictamente fuera de `db.transaction()`.

### Cómo levantar los 3 nodos localmente

1. **Encender Web API + SQL Server (`http://localhost:5050/swagger`):**
   ```bash
   cd backend/AgroSyncApi
   dotnet run
   ```
2. **Encender Cliente Flutter (`http://localhost:8080` o emulador Android usando `http://10.0.2.2:5050/api/sync`):**
   ```bash
   flutter pub get
   flutter run -d web-server --web-port 8080 --web-hostname localhost
   ```

---

## ✅ Pruebas automatizadas (18/18 aprobadas)

| ID | Suite | Escenario verificado | Resultado |
| :--: | :-- | :-- | :--: |
| CP-01 | `test/sqlite_crud_test.dart` | Create/Read con búsqueda, **cierre y reapertura física del `.db`**, Update y Delete | ✅ Aprobado |
| CP-02 | `test/widget_test.dart` | Flujo completo UDF + CRUD, validaciones, filtros, recuperación de error y Active Recall (4 tests) | ✅ Aprobado |
| CP-03 | `test/agro_bloc_test.dart` | `AgroBloc` + UseCases: ciclo UDF inmutable, DI y control de errores (8 tests) | ✅ Aprobado |
| CP-04 | `test/concurrencia_errores_test.dart` | **Actividad 6:** `Isolate.run` (4.000 registros + corruptos aislados), SQLite `batch` + `Stream`, `TimeoutException`/`SocketException` y `mounted`/`dispose` (4 tests) | ✅ Aprobado |
| CP-05 | `test/sync_engine_chaos_test.dart` | **Actividad 7 (Laboratorio del Caos):** Offline survival + PUSH/PULL + Idempotencia + Conflicto LWW y Soft Delete sobre SQLite real | ✅ Aprobado |

---

## ⚡ Concurrencia, Isolates y Control de Errores (Actividad 6)

Implementado en la rama `feat/flutter-concurrencia-errores` e integrado en `main`:

- **Procesamiento CPU en Isolate paralelo (`lib/data/services/procesador_lote_isolate.dart` + `lib/core/concurrency/isolate_runner*.dart`):** valida 4.000 registros ganaderos en `Isolate.run()` (nativo) / `compute()` (web) sin congelar el `Main Isolate` (60 FPS).
- **Flujo reactivo continuo (`Stream<List<Animal>>` + `StreamBuilder`):** `SqliteLocalDataSource` y `LoteMasivoStreamService` emiten snapshots inmutables mediante `StreamController.broadcast()` mientras insertan bloques atómicos con `txn.batch()`.
- **3 Controles de Errores (`lib/presentation/screens/concurrencia_errores_screen.dart`):**
  1. **Red / `TimeoutException` / `SocketException`:** interruptor simulador + `.timeout(3 s)` + banner de recuperación con botón **Reintentar**.
  2. **Aislamiento de datos corruptos:** inyecta registros inválidos (peso `<= 0`, caravana o raza vacía), los descarta reportando motivos exactos y completa el resto del lote.
  3. **Ciclo de vida (`mounted` / `dispose` / `close`):** `PruebaCicloVidaScreen` cancela suscripciones en `dispose()` y valida `if (!mounted) return;` tras cada `await` sin fugas ni `setState after dispose`.

---

## 📦 Empaquetado, Firma Digital y Distribución Release (Actividad 9)

Implementado en la rama `feat/actividad9-empaquetado-release` e integrado en `main`:

- **Identidad y Versionado:** `applicationId = "bo.edu.upds.agrosync.tarija"`, nombre comercial `AgroSync Tarija`, `version: 1.0.0+1`, `minSdk = 24`.
- **Firma Digital Segura (RSA 2048, validez 10.000 días ≈ 27 años):** `signingConfigs.release` en `android/app/build.gradle.kts` leyendo `android/key.properties` (excluido junto a `*.jks` y `*.keystore` en `.gitignore`; **ninguna clave privada existe en GitHub**).
- **Optimización R8:** `isMinifyEnabled = true`, `isShrinkResources = true` y `android/app/proguard-rules.pro` protegiendo Flutter y `sqflite`.

| Artefacto compilado | Tamaño | Reducción vs. Debug |
| :-- | :--: | :--: |
| `app-debug.apk` (Debug sin R8) | **156.94 MB** | — |
| `app-release.apk` (Universal Release firmado + R8) | **54.88 MB** | **-65.0%** |
| `app-arm64-v8a-release.apk` (Split-per-ABI + R8) | **20.35 MB** | **-87.0%** |
| `app-armeabi-v7a-release.apk` (Split-per-ABI + R8) | **18.30 MB** | **-88.3%** |

---

## 🗺️ Hoja de ruta

- [ ] 🔄 Sincronización HTTP real con backend remoto
- [ ] 🤖 Clasificación con IA / TFLite sobre fotos del ganado
- [x] 📄 Reportes en PDF/CSV del inventario bovino
- [x] 📝 Notas de campo por animal
- [x] 📈 Historial de peso con gráfico
- [x] 🧠 Módulo Active Recall de protocolos de campo
- [x] 🧩 Arquitectura UDF inmutable con `flutter_bloc`
- [x] 🗄️ Persistencia local real en SQLite

---

<div align="center">
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:66BB6A,100:1B5E20&height=120&section=footer" width="100%"/>

Hecho con 💚 por el equipo de **AgroSync Ganadero Tarija** — UPDS 2026

</div>
