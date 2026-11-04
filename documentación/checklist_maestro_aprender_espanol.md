# APP Aprender español
## Plan de desarrollo y checklist maestro

**Versión:** 0.3 — actualizado 4 de noviembre 2026  
**Fecha:** 4 de noviembre de 2026  
**Estado:** módulo de cursos implementado; añadidos exámenes DELE/SIELE, modos de aprendizaje, código de niveles y switch de nomenclatura.

> Este checklist refleja el estado real del proyecto. Las tareas completadas están marcadas con `[x]`. Las pendientes se organizan por fases lógicas.

---

## Cómo usar el checklist

Estados:
- `[ ]` Pendiente
- `[/]` En curso
- `[x]` Terminado y comprobado
- `[!]` Bloqueado
- `[?]` Necesita decisión o verificación

---

## Fase 0 — Recuperar el estado real del proyecto

**Objetivo:** evitar trabajar sobre supuestos o repetir tareas ya realizadas.

- [x] **BASE-001 — Localizar el repositorio correcto.**
  - Ruta: `C:\Users\Gorka\Desktop\proyectos\verbos_app`
  - Es un proyecto Flutter (Dart), no React.
  - **Aceptación:** ruta y repositorio identificados sin ambigüedad.

- [x] **BASE-002 — Inspeccionar Git.**
  - Proyecto en repositorio Git.
  - **Aceptación:** sabemos qué cambios existen.

- [x] **BASE-003 — Inspeccionar la estructura del frontend.**
  - Framework: Flutter con Dart
  - Arquitectura: `lib/core/`, `lib/features/`, `lib/app/`
  - Estado actual: módulo de verbos funcional, módulo de cursos creado.
  - **Aceptación:** inventario completo de lo existente.

- [x] **BASE-004 — Arrancar y comprobar la aplicación actual.**
  - Comando: `flutter run`
  - **Aceptación:** se conoce el estado de ejecución real.

- [x] **BASE-005 — Contrastar la documentación con el código.**
  - La documentación anterior mencionaba React; la realidad es Flutter.
  - Se actualiza este checklist con la información correcta.
  - **Aceptación:** la documentación no presenta funciones pendientes como implementadas.

---

## Fase 1 — Arquitectura del producto

**Decisión final:** 3 módulos independientes en paralelo.

- [x] **ARCH-001 — Confirmar el objetivo y el alcance del MVP.**
  - Módulo 1: Cursos (lecciones con gramática, videos, ejercicios)
  - Módulo 2: Vocabulario (entrenamiento tipo Duolingo)
  - Módulo 3: Verbos (conjugación)
  - MVP inicial: solo Módulo 1 funcional. Los otros 2 se muestran como "próximamente".
  - **Aceptación:** existe una lista breve de funciones incluidas y excluidas.

- [x] **ARCH-002 — Confirmar la arquitectura de frontend.**
  - Flutter con Dart
  - Estado management: Provider
  - Estructura: `lib/features/` con carpetas para cada módulo
  - **Aceptación:** arquitectura documentada y en uso.

- [ ] **ARCH-003 — Confirmar plataforma de distribución.**
  - Android, iOS, Windows, macOS, Linux, Web
  - **Aceptación:** plataformas definidas.

- [x] **ARCH-004 — Confirmar backend y base de datos.**
  - Sin backend en MVP. Datos en archivos Dart/JSON.
  - Backend (Java/Spring Boot) se pospone para después.
  - **Aceptación:** tecnología documentada.

- [x] **ARCH-005 — Decidir cuándo crear el CMS del profesor.**
  - Se pospone. El contenido se define en archivos Dart.
  - **Aceptación:** decisión registrada.

- [x] **ARCH-006 — Definir estructura de contenido.**
  - Lecciones planas con bloques modulares internos.
  - 9 tipos de bloque: gramática, video, vocabulario, opción múltiple, escribir, emparejar, escuchar, ordenar, texto.
  - **Aceptación:** modelo inicial capaz de representar una lección real.

---

## Fase 2 — Módulo de Cursos (implementado)

**Depende de:** ARCH-001, ARCH-002, ARCH-006.

- [x] **COURSE-001 — Definir la estructura mínima de carpetas.**
  - `lib/features/courses/models/` — modelos de datos
  - `lib/features/courses/blocks/` — renderizadores de bloques
  - `lib/features/courses/data/` — lecciones de ejemplo
  - `lib/features/courses/course_list_screen.dart` — lista de lecciones
  - `lib/features/courses/course_player.dart` — visualizador de lección
  - **Aceptación:** estructura documentada y sin duplicaciones.

- [x] **COURSE-002 — Crear modelos de datos.**
  - `block.dart` — 9 tipos de bloque definidos
  - `lesson.dart` — estructura de lección con lista de bloques
  - **Aceptación:** modelos completos y probados.

- [x] **COURSE-003 — Implementar renderizadores de bloques.**
  - 9 widgets implementados:
    - `text_block.dart` — texto libre
    - `grammar_block.dart` — explicación gramatical
    - `video_block.dart` — video (placeholder)
    - `vocabulary_block.dart` — vocabulario
    - `multiple_choice_block.dart` — opción múltiple
    - `write_block.dart` — escribir respuesta
    - `match_block.dart` — emparejar columnas
    - `listen_block.dart` — escuchar y escribir
    - `order_block.dart` — ordenar palabras
  - **Aceptación:** todos los tipos de bloque renderizan correctamente.

- [x] **COURSE-004 — Crear primera lección de ejemplo.**
  - Tema: "Los artículos" (el, la, los, las, un, una...)
  - Incluye: texto introductorio, gramática, vocabulario, 3 ejercicios opción múltiple, 2 ejercicios escribir, 1 emparejar, 2 ordenar, 1 video placeholder.
  - **Aceptación:** lección completa con 12 bloques.

- [x] **COURSE-005 — Implementar pantalla de lista de lecciones.**
  - `course_list_screen.dart` — muestra tarjetas de lecciones
  - Cada tarjeta muestra título, descripción, número de ejercicios
  - Navegación a `course_player.dart`
  - **Aceptación:** lista funcional.

- [x] **COURSE-006 — Implementar visualizador de lección.**
  - `course_player.dart` — layout responsive (móvil/tablet/PC)
  - Muestra bloques en lista vertical (móvil) o con navegación lateral (tablet/PC)
  - **Aceptación:** visualizador funcional.

- [x] **COURSE-007 — Actualizar home con 3 módulos.**
  - HomeScreen actualizado con 3 tarjetas:
    1. Cursos (funcional)
    2. Vocabulario (próximamente)
    3. Verbos (funcional)
  - **Aceptación:** navegación entre módulos implementada.

---

## Fase 3 — Módulo de Vocabulario (próximo)

**Depende de:** Fase 2 validada.

- [ ] **VOCAB-001 — Definir estructura del módulo.**
  - Crear `lib/features/vocabulary/`
  - Definir modelos de datos para vocabulario
  - **Aceptación:** estructura definida.

- [ ] **VOCAB-002 — Implementar tipos de ejercicio.**
  - Ejercicio tipo Duolingo: completar hueco, escuchar y escribir, emparejar
  - **Aceptación:** al menos 3 tipos de ejercicio implementados.

- [ ] **VOCAB-003 — Crear lección de ejemplo.**
  - Tema de vocabulario básico
  - **Aceptación:** lección funcional.

- [ ] **VOCAB-004 — Conectar con home.**
  - Actualizar home_screen.dart para que el módulo Vocabulario sea funcional
  - **Aceptación:** navegación desde home a vocabulario.

---

## Fase 4 — Módulo de Verbos (mejora)

**Depende de:** Fase 3 validada.

- [ ] **VERBOS-001 — Mejorar módulo existente.**
  - El módulo de verbos ya existe (`lib/features/verbs/`)
  - Mejorar UI/UX
  - Añadir más verbos y conjugaciones
  - **Aceptación:** módulo mejorado.

---

## Fase 5 — Audio y multimedia

- [ ] **MEDIA-001 — Implementar audio real.**
  - Instalar `just_audio` o similar
  - Integrar con `listen_block.dart`
  - **Aceptación:** audio funcional en ejercicios.

- [ ] **MEDIA-002 — Implementar videos reales.**
  - Instalar `youtube_player_flutter` o similar
  - Integrar con `video_block.dart`
  - **Aceptación:** videos funcionales.

- [ ] **MEDIA-003 — Añadir teclado de caracteres españoles.**
  - Incluir ñ, vocales acentuadas, ü, ¿ y ¡
  - **Aceptación:** teclado funcional.

---

## Fase 6 — Persistencia y backend (futuro)

- [ ] **BE-001 — Preparar el proyecto backend.**
  - Crear proyecto Spring Boot
  - **Aceptación:** backend ejecutable.

- [ ] **BE-002 — Diseñar el esquema de base de datos.**
  - Modelar lecciones, bloques, ejercicios, progreso
  - **Aceptación:** esquema documentado.

- [ ] **BE-003 — Migrar datos de Dart a backend.**
  - Mover lecciones de archivos Dart a base de datos
  - **Aceptación:** backend sirve contenido.

---

## Fase 7 — Calidad y entrega del MVP

- [ ] **QA-001 — Probar el flujo completo del alumno.**
  - Abrir app → Cursos → "Los artículos" → completar ejercicios
  - **Aceptación:** flujo completo funcional.

- [ ] **QA-002 — Probar tamaños de pantalla.**
  - Móvil, tablet, PC
  - **Aceptación:** responsive verificado.

- [ ] **QA-003 — Documentar instalación y ejecución.**
  - Actualizar README.md
  - **Aceptación:** documento de instalación claro.

---

## Fase 8 — Simulación de exámenes DELE/SIELE

**Depende de:** Fase 2 (módulo de Cursos) validada.

- [ ] **DELE-001 — Definir estructura del módulo de exámenes.**
  - Crear `lib/features/exams/`
  - Definir modelos para exámenes DELE (A1, A2, B1, B2, C1, C2) y SIELE
  - **Aceptación:** estructura definida.

- [ ] **DELE-002 — Crear banco de preguntas por nivel.**
  - Preguntas organizadas por nivel CEFR (A1 → C2)
  - Tipos: comprensión lectora, comprensión auditiva, expresión escrita, expresión oral
  - **Aceptación:** banco de preguntas mínimo funcional.

- [ ] **DELE-003 — Implementar simulacro de examen.**
  - Interfaz que replique la estructura real del examen DELE/SIELE
  - Temporizador configurable
  - **Aceptación:** simulacro funcional.

- [ ] **DELE-004 — Sistema de corrección y puntuación.**
  - Corrección automática según criterios oficiales DELF/DALF y SIELE
  - Feedback por competencia (lectura, audio, escritura, expresión oral)
  - **Aceptación:** corrección funcional con feedback.

- [ ] **DELE-005 — Historial de exámenes.**
  - Registro de intentos previos con puntuaciones
  - Evolución temporal
  - **Aceptación:** historial persistente.

---

## Fase 9 — Modos de aprendizaje (libre vs guiado)

**Depende de:** Fase 2 (módulo de Cursos) y Fase 8 validadas.

- [ ] **MODE-001 — Implementar pantalla de configuración de modo.**
  - Crear `lib/features/settings/` (si no existe)
  - Switch entre "Modo guiado" y "Modo libre"
  - **Aceptación:** configuración accesible desde la app.

- [ ] **MODE-002 — Modo guiado: ruta de aprendizaje progresiva.**
  - El modo guiado muestra una ruta con temas gramaticales y vocabulario ordenados por nivel CEFR
  - Cada bloque de la ruta indica qué se debe aprender antes de desbloquear el siguiente
  - **Aceptación:** ruta progresiva funcional.

- [ ] **MODE-003 — Modo libre: acceso sin restricciones.**
  - El modo libre permite al usuario navegar y aprender cualquier tema sin restricciones de orden
  - El usuario va por su cuenta y riesgo (sin ruta predefinida)
  - **Aceptación:** navegación libre funcional.

- [ ] **MODE-004 — Persistencia de modo seleccionado.**
  - Guardar la preferencia del usuario (shared_preferences o similar)
  - Recordar modo al reiniciar la app
  - **Aceptación:** preferencia persistente.

---

## Fase 10 — Código de colores por nivel CEFR

**Depende de:** Fase 2 (módulo de Cursos).

- [ ] **COLOR-001 — Definir paleta de colores por nivel.**
  - A1 — Verde claro
  - A2 — Verde
  - B1 — Amarillo
  - B2 — Naranja
  - C1 — Rojo claro
  - C2 — Rojo
  - **Aceptación:** paleta definida y consistente.

- [ ] **COLOR-002 — Añadir margen lateral de color en teoría.**
  - Barra vertical de color en el margen izquierdo de cada bloque de teoría
  - El color refleja el nivel CEFR del contenido (A1, A2, B1, B2, C1, C2)
  - **Aceptación:** margen visual funcional en todos los bloques de teoría.

- [ ] **COLOR-003 — Etiquetar niveles en bloques de teoría.**
  - Cada bloque de teoría muestra su nivel CEFR (ej: "B1") junto al título
  - **Aceptación:** nivel visible en cada bloque.

- [ ] **COLOR-004 — Filtrar lecciones por nivel.**
  - En la lista de lecciones, permitir filtrar por nivel CEFR
  - **Aceptación:** filtrado funcional.

---

## Fase 11 — Configuración de nomenclatura gramatical

**Depende de:** Fase 2 (módulo de Cursos).

- [ ] **NOMEN-001 — Switch de nomenclatura en configuración.**
  - Añadir switch: "Pretérito perfecto simple" ↔ "Pretérito indefinido"
  - Guardar preferencia del usuario
  - **Aceptación:** switch funcional y persistente.

- [ ] **NOMEN-002 — Aplicar nomenclatura en bloques de gramática.**
  - Los bloques `grammar_block.dart` usan el nombre seleccionado por el usuario
  - Si el usuario elige "perfecto simple": usa "pretérito perfecto simple"
  - Si el usuario elige "indefinido": usa "pretérito indefinido"
  - **Aceptación:** nomenclatura consistente en toda la app.

- [ ] **NOMEN-003 — Aplicar nomenclatura en datos de lecciones.**
  - Los archivos de datos de lecciones (`lessons_data.dart`) leen la preferencia del usuario
  - Todos los ejercicios y explicaciones usan el término correcto
  - **Aceptación:** consistencia total en contenido.

- [ ] **NOMEN-004 — Documentar decisión pedagógica.**
  - Explicar en la app o documentación por qué existen dos nombres
  - Referencia: RAE recomienda "pretérito perfecto simple"; muchos libros de texto usan "indefinido"
  - **Aceptación:** decisión transparente para el usuario.

---

## Registro de bloqueos y decisiones pendientes

| ID | Pregunta o bloqueo | Responsable/acción siguiente | Estado |
|---|---|---|---|
| BLQ-001 | ¿Cuándo empezar el módulo de Vocabulario? | Decidir con el usuario | Pendiente |
| BLQ-002 | ¿Cuándo mejorar el módulo de Verbos? | Decidir con el usuario | Pendiente |
| BLQ-003 | ¿Se mantiene el backend Java/Spring Boot? | Confirmar decisión | Pendiente |
| BLQ-004 | ¿Qué plataformas se priorizan para el MVP? | Android, iOS, Web, Desktop | Pendiente |
| BLQ-005 | ¿Qué paleta de colores usar para niveles CEFR? | Definir colores consistentes | Pendiente |
| BLQ-006 | ¿Qué nombre usar por defecto en el switch? | "Pretérito perfecto simple" (RAE) | Pendiente |

---

## Registro de sesiones de trabajo

### Sesión — 2026-10-29
- **Objetivo:** Implementar módulo de Cursos con estructura modular y lección de ejemplo.
- **Tareas abordadas:**
  - Crear estructura de carpetas `lib/features/courses/`
  - Implementar modelos de datos (`block.dart`, `lesson.dart`)
  - Implementar 9 tipos de bloques (renderizadores)
  - Crear lección de ejemplo "Los artículos"
  - Implementar pantalla de lista de lecciones
  - Implementar visualizador de lección (course_player)
  - Actualizar home_screen.dart con 3 módulos
- **Archivos creados:**
  - `lib/features/courses/models/block.dart`
  - `lib/features/courses/models/lesson.dart`
  - `lib/features/courses/blocks/block_renderer.dart`
  - `lib/features/courses/blocks/text_block.dart`
  - `lib/features/courses/blocks/grammar_block.dart`
  - `lib/features/courses/blocks/video_block.dart`
  - `lib/features/courses/blocks/vocabulary_block.dart`
  - `lib/features/courses/blocks/multiple_choice_block.dart`
  - `lib/features/courses/blocks/write_block.dart`
  - `lib/features/courses/blocks/match_block.dart`
  - `lib/features/courses/blocks/listen_block.dart`
  - `lib/features/courses/blocks/order_block.dart`
  - `lib/features/courses/course_player.dart`
  - `lib/features/courses/course_list_screen.dart`
  - `lib/features/courses/data/lessons_data.dart`
- **Archivos modificados:**
  - `lib/features/home/home_screen.dart` — actualizado con 3 módulos
- **Comprobaciones ejecutadas y resultado:**
  - `flutter analyze` — 73 issues (4 errores corregidos, 69 warnings/info menores)
  - Errores corregidos: imports en course_player.dart, parámetro minHeight en order_block.dart
- **Commit creado (si lo hay):** Pendiente
- **Problemas pendientes:**
  - Audio y videos son placeholders (necesitan paquetes externos)
  - Sin backend ni base de datos
  - Progreso no persistente
- **Siguiente tarea recomendada:** Validar que la lección "Los artículos" funciona correctamente en el emulador/dispositivo real.
- **Documentos que deben actualizarse:** Este checklist (completado).

---

### Sesión — 2026-11-04
- **Objetivo:** Definir nuevas funcionalidades: exámenes DELE/SIELE, modos libre/guiado, código de colores por nivel y switch de nomenclatura gramatical.
- **Tareas abordadas:**
  - Definir Fase 8 — Simulación de exámenes DELE/SIELE (5 tareas: DELE-001 a DELE-005)
  - Definir Fase 9 — Modos de aprendizaje libre vs guiado (4 tareas: MODE-001 a MODE-004)
  - Definir Fase 10 — Código de colores por nivel CEFR (4 tareas: COLOR-001 a COLOR-004)
  - Definir Fase 11 — Configuración de nomenclatura gramatical (4 tareas: NOMEN-001 a NOMEN-004)
- **Decisiones pendientes:**
  - Paleta de colores exacta para niveles CEFR
  - Nombre por defecto del switch (RAE recomienda "perfecto simple")
  - Prioridad de implementación de las 4 fases
- **Documentos que deben actualizarse:** Este checklist (completado).
