# AgroSync Ganadero Tarija — Primera Versión Funcional (v1.0)

**Universidad Privada Domingo Savio (UPDS) – Facultad de Ingenierías**  
**Asignatura:** Aplicaciones Móviles I (`SIS-0180`)  
**Docente:** Ing. Nelson Huanca Victoria  
**Actividad:** Actividad 5 – BD Local + UI Declarativa + UDF + Active Recall

## Integrantes del Equipo

- Douglas Jesus Jair Salinas Prudencio
- Susann Adriana Baldiviezo Castellanos
- Vidal Santiago Medina Quintanilla
- Fernando Luis Arias Segovia

---

## 1. Descripción del Problema en Tarija

En la ganadería bovina extensiva del **Chaco tarijeño** (Yacuiba, Villa Montes y Caraparí) y los predios mixtos con sinergia vitivinícola del **Valle Central** (Uriondo y Valle de la Concepción), los productores, vaqueros y veterinarios dependen de cuadernos físicos y mensajería informal en zonas con señal móvil intermitente o nula.

**AgroSync Ganadero Tarija** resuelve este problema mediante una aplicación móvil **Flutter / Dart** con arquitectura **Offline-First**, base de datos local relacional **SQLite**, flujo unidireccional de datos (**UDF con BLoC**) y un módulo de **Active Recall** para entrenar y verificar protocolos críticos de campo (cadena de frío SENASAG, bioseguridad, trazabilidad y sinergia vitivinícola).

---

## 2. Esquema de Base de Datos Local (SQLite)

Implementado en `lib/data/sqlite_agro_repository.dart` con `PRAGMA foreign_keys = ON`, claves UUID, fechas en formato **ISO 8601** y control *offline-first* (`estadoSync`, `fechaActualizacion`), fiel al modelo definido en la Actividad 3:

| Tabla | Clave Primaria (PK) | Claves Foráneas (FK) | Atributos Principales | Control Offline-First |
| :--- | :--- | :--- | :--- | :--- |
| `Usuario` | `idUsuario` | — | `nombreCompleto`, `rol`, `telefono` | `estadoSync`, `fechaActualizacion` |
| `Predio` | `idPredio` | `idUsuarioFK → Usuario` | `nombre`, `ubicacion`, `tipoActividad` | `estadoSync`, `fechaActualizacion` |
| `Hato` | `idHato` | `idPredioFK → Predio` | `nombre`, `capacidadMaxima` | `estadoSync`, `fechaActualizacion` |
| `Animal` | `idAnimal` | `idHatoFK → Hato` | `numeroCaravana (UNIQUE)`, `raza`, `sexo`, `fechaNacimiento`, `pesoActualKg`, `estado` | `estadoSync`, `fechaActualizacion` |
| `EventoSanitario` | `idEvento` | `idAnimalFK → Animal`, `idUsuarioFK → Usuario` | `tipoEvento`, `productoAplicado`, `dosis`, `validadoVeterinario`, `fechaEvento`, `proximoRecordatorio` | `estadoSync`, `fechaActualizacion` |

> **Compatibilidad multiplataforma:** En Android, iOS, Desktop y `flutter test` opera sobre **SQLite real** (`sqflite` / `sqflite_common_ffi` en `agrosync_ganadero_tarija.db`). En navegador Web usa `WebAgroRepository` (`localStorage`) bajo la misma interfaz `AgroRepository` para conservar los datos tras recargar o cerrar la pestaña.

---

## 3. Arquitectura Reactiva: UI Declarativa + UDF (`flutter_bloc`)

Toda la aplicación respeta el ciclo cerrado unidireccional (**Unidirectional Data Flow**):

```text
Vista Declarativa (AnimalesScreen / ActiveRecallScreen)
        │  Despacha un evento inmutable (AgroEvent)
        ▼
   AgroBloc (lib/bloc/agro_bloc.dart)
        │  Ejecuta CRUD en AgroRepository (SQLite)
        ▼
  Emite nuevo AgroState inmutable (Única Fuente de Verdad)
        │  BlocBuilder reconstruye UI = f(AgroState)
        ▼
Vista Declarativa actualizada sin mutaciones Ad Hoc
```

- **La UI nunca llama directamente a SQLite** ni modifica listas en memoria.
- **Eventos (`lib/bloc/agro_event.dart`):** `CargarDatosInicialesEvent`, `BuscarAnimalesEvent`, `FiltrarEstadoSyncEvent`, `AgregarAnimalEvent`, `EditarAnimalEvent`, `EliminarAnimalEvent`, `SimularSincronizacionEvent`, `ActualizarRespuestaRecallEvent`, `RevelarProtocoloRecallEvent`, `EvaluarProtocoloRecallEvent`, `ReiniciarActiveRecallEvent`.
- **Estado inmutable (`lib/bloc/agro_state.dart`):** `AgroState` + `ActiveRecallState` usando `Equatable`.

---

## 4. Módulo Active Recall (Protocolos de Campo y SENASAG)

Ubicado en `lib/screens/active_recall_screen.dart` y alimentado por `lib/data/banco_protocolos_ganaderos.dart`:

1. **Estado oculto:** Muestra la pregunta sobre normas críticas ganaderas (cadena de frío 2 °C–8 °C, bioseguridad ante vesículas, trazabilidad RF-02, sinergia estiércol/orujo RF-09, descargo ético IA RNF-10) ocultando la norma oficial.
2. **Evocación activa:** El operario debe escribir su recuerdo en el campo de texto para habilitar **"Comparar con protocolo oficial"**.
3. **Comparación y autoevaluación:** Muestra **"Tu recuerdo"** frente al **"Protocolo oficial (Referencia)"** y permite autoevaluarse:
   - **Olvidado:** se reencola cerca del inicio (`min(2, cola.length)`) con insignia *Refuerzo activo*.
   - **Bien:** se reencola al final de la sesión.
   - **Fácil:** marca el protocolo como dominado.

---

## 5. Cómo Clonar, Probar y Ejecutar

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
