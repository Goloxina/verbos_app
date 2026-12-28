# Plan Estricto — Módulo de Exámenes DELE/SIELE

## FASE 1 — Modelos de datos (1 archivo)

### Paso 1.1: `lib/features/exams/models/exam_models.dart`

Crear 1 archivo con TODOS los modelos necesarios:

**Enums:**
- `ExamType { dele, siele }`
- `CefrLevel { a1, a2, b1, b2, c1, c2 }`
- `SieleModule { lc, lo, pe, pa }` — cada uno con label, code, durationSeconds
- `SielePart` — enum con las partes de cada módulo:
  - LC: textosContinuos (5 min, 12 preguntas), textosDiscontinuos (4 min, 8 preguntas), completacion (6 min, 10 preguntas)
  - LO: oralDiscontinuo (5 min, 12 preguntas), oralContinuo (7 min, 10 preguntas), completacion (6 min, 8 preguntas)
  - PE: completarFormulario (10 min, 1 tarea), textoOpinativo (15 min, 1 tarea)
  - PA: descripcionVisual (3 min, 1 tarea), exposicionTematica (3 min, 1 tarea), entrevista (4 min, 1 tarea)
- `DelePart { reading, listening, writing, speaking }` — cada uno con label, durationSeconds, questionCount
- `QuestionType { multipleChoice, multipleChoiceFour, trueFalse, matching, fillInBlank, writing, speaking, formCompletion, visualDescription, thematicExposition, rolePlay }`

**Clases de configuración:**
- `SieleExamConfig { level, modules, package }` — package es opcional (sieleI, sieleII, individual)
  - title: genera string legible
  - totalDurationSeconds: suma de duraciones de módulos seleccionados
  - allParts: lista ordenada de SielePart según módulos seleccionados
- `DeleExamConfig { level }` — nivel completo
  - title: "DELE X — Examen completo"
  - parts: siempre [reading, listening, writing, speaking]

**Clases de pregunta/respuesta:**
- `QuestionOption { text, isCorrect }`
- `ExamQuestion { id, type, part?, delePart?, prompt, audioUrl?, imageUrl?, options, correctAnswer?, points }`
  - isReading, isListening, isWriting, isSpeaking: getters
- `ExamAnswer { questionId, selectedOption?, textAnswer?, isCorrect, pointsEarned }`

**Clases de resultado:**
- `PartResult { sielePart?, delePart?, questionsAnswered, totalQuestions, pointsEarned, maxPoints, timeTaken }`
  - percentage: getter
- `ExamResult { examId, examType, level, partResults, totalTimeTaken, totalPointsEarned, totalMaxPoints, sieleModuleResults? }`
  - overallPercentage: getter
  - passed: overallPercentage >= 50
  - sieleScore: convierte porcentaje a escala 0-1000

**Reglas estrictas:**
- SieleModule.durationSeconds es FIJO (no modificable)
- SielePart.durationSeconds es FIJO (no modificable)
- El orden de partes dentro de un módulo es FIJO (el orden del enum)
- DELE parts siempre en el mismo orden [reading, listening, writing, speaking]

---

## FASE 2 — Estructuras de examen (1 archivo)

### Paso 2.1: `lib/features/exams/data/exam_structures.dart`

Crear 1 archivo con las definiciones reales de cada examen:

**DELE por nivel:**
- `deleA1Structure`: reading (~70 min, 40 preguntas), listening (~40 min, 30 preguntas), writing (~50 min, 3 tareas), speaking (~15 min, 4 tareas)
- `deleA2Structure`: reading (~70 min, 40 preguntas), listening (~40 min, 30 preguntas), writing (~50 min, 3 tareas), speaking (~15 min, 4 tareas)
- `deleB1Structure`: reading (~70 min, 45 preguntas), listening (~40 min, 35 preguntas), writing (~50 min, 3 tareas), speaking (~15 min, 4 tareas)
- `deleB2Structure`: reading (~70 min, 50 preguntas), listening (~40 min, 40 preguntas), writing (~50 min, 3 tareas), speaking (~15 min, 4 tareas)
- `deleC1Structure`: reading (~70 min, 50 preguntas), listening (~40 min, 40 preguntas), writing (~50 min, 3 tareas), speaking (~15 min, 4 tareas)
- `deleC2Structure`: reading (~70 min, 50 preguntas), listening (~40 min, 40 preguntas), writing (~50 min, 3 tareas), speaking (~15 min, 4 tareas)

**SIELE por módulo:**
- `sieleLCStructure`: 3 partes en orden fijo, tiempos fijos
- `sieleLOStructure`: 3 partes en orden fijo, tiempos fijos
- `sielePEStructure`: 2 partes en orden fijo, tiempos fijos
- `sielePAStructure`: 3 partes en orden fijo, tiempos fijos

**Reglas estrictas:**
- Los tiempos son REALES del examen oficial (no aproximaciones)
- El orden de partes es INALTERABLE
- No se puede mezclar partes de diferentes niveles DELE
- No se puede omitir ninguna parte DELE

---

## FASE 3 — Motor del examen (2 archivos)

### Paso 3.1: `lib/features/exams/engine/exam_engine.dart`

Crear motor base abstracto + 2 implementaciones concretas:

**Clase base `ExamEngine` (abstracta):**
- Estado: `ExamState { idle, running, partTransition, completed, cancelled, timedOut }`
- Estado: `ExamPhase { introduction, part, partComplete, review }`
- Timer de parte: `Timer? _partTimer`, `Duration _partTimeRemaining`
- Timer global: `Timer? _examTimer`, `Duration _examTimeRemaining`
- Respuestas: `Map<String, ExamAnswer> _answers`
- Preguntas: `List<ExamQuestion> _questions`
- Índice actual: `int _currentPartIndex`, `int _currentQuestionIndex`
- Callbacks: `onStateChange`, `onPartTimerTick`, `onExamTimerTick`, `onPartComplete`, `onExamComplete`, `onExamCancel`
- Métodos abstractos: `getCurrentPart()`, `startExam()`, `answerQuestion()`, `completePart()`, `cancelExam()`, `getCurrentPartQuestions()`, `nextQuestion()`, `previousQuestion()`
- Métodos concretos: `dispose()`, `getCurrentQuestionIndex()`

**`SieleExamEngine extends ExamEngine`:**
- Constructor: `SieleExamEngine({required SieleExamConfig config})`
- `_orderedParts`: genera lista de SielePart según módulos seleccionados
- `startExam()`: inicia timer global + primera parte
- `_startNextPart()`: inicia timer de parte, si acaba -> `_completeCurrentPart()`
- `_completeCurrentPart()`: calcula PartResult, avanza índice, si hay más partes -> `_startNextPart()`, si no -> `_finishExam()`
- `_finishExam()`: calcula ExamResult con sieleModuleResults
- `getCurrentPart()`: retorna SielePart actual o null
- `getCurrentPartQuestions()`: filtra preguntas por SielePart actual
- **REGla CRÍTICA**: cuando timer de parte llega a 0, NO permite volver atrás, avanza automáticamente

**`DeleExamEngine extends ExamEngine`:**
- Constructor: `DeleExamEngine({required DeleExamConfig config})`
- `_orderedParts`: siempre [reading, listening, writing, speaking]
- Mismos métodos base adaptados para DelePart
- **REGla CRÍTICA**: las 4 partes son obligatorias, no se puede saltar ninguna

**Reglas estrictas del motor:**
- Timer de parte: cuando llega a 0, bloquea sección y avanza automáticamente
- No se puede responder a pregunta de parte anterior
- No se puede volver a parte anterior una vez completada
- No se puede reiniciar examen una vez completado (crear nueva instancia)
- Todos los timers se cancelan en `dispose()`

---

## FASE 4 — Widgets del dashboard (1 archivo)

### Paso 4.1: `lib/features/exams/widgets/exam_dashboard.dart`

Crear widget reutilizable que renderiza cualquier examen:

**`ExamDashboard` StatefulWidget:**
- Constructor: `ExamDashboard({required ExamEngine engine, required ExamConfig config})`
- AppBar: título del examen + botón cancelar + timer de parte (rojo si < 60s)
- Barra de progreso: "Parte X de Y" con indicador visual
- Panel central: renderizado dinámico según `question.type`:
  - `multipleChoice` / `multipleChoiceFour`: opciones como ListTile con Radio
  - `trueFalse`: 2 botones grandes (Verdadero / Falso)
  - `fillInBlank`: TextField
  - `writing`: TextField maxLines=10
  - `speaking`: prompt + botón "Grabar" (placeholder)
- Navegación: "Anterior" (disabled si primera pregunta) + "Siguiente" (disabled si última pregunta)
- Si es última pregunta: botón "Completar parte" en lugar de "Siguiente"
- Bottom bar: dots de progreso por parte

**Reglas estrictas del widget:**
- Timer visible SIEMPRE durante parte activa
- Timer en rojo cuando < 60 segundos
- No se puede navegar a pregunta anterior si timer ya expiró
- No se puede cambiar respuesta una vez completada la parte
- Widget se auto-destruye cuando engine llega a `completed` o `timedOut`

---

## FASE 5 — Pantallas de examen (2 archivos)

### Paso 5.1: `lib/features/exams/siele_exam_screen.dart`

Pantalla SIELE que envuelve ExamDashboard:
- Constructor: `SieleExamScreen({required SieleExamConfig config})`
- Crea SieleExamEngine con config
- Muestra introducción primero (resumen de módulos, partes, tiempos)
- Al pulsar "Iniciar": navega a ExamDashboard
- Al finalizar: muestra pantalla de resultados con desglose por módulo

### Paso 5.2: `lib/features/exams/dele_exam_screen.dart`

Pantalla DELE que envuelve ExamDashboard:
- Constructor: `DeleExamScreen({required DeleExamConfig config})`
- Crea DeleExamEngine con config
- Muestra introducción primero (4 partes, tiempos totales)
- Al pulsar "Iniciar": navega a ExamDashboard
- Al finalizar: muestra pantalla de resultados con desglose por parte

---

## FASE 6 — Sistema de revisión (1 archivo)

### Paso 6.1: `lib/features/exams/engine/review_engine.dart`

Sistema post-examen para revisar respuestas:

**`ReviewEngine`:**
- Constructor: `ReviewEngine({required ExamResult result, List<ExamQuestion> questions})`
- `getSectionResults()`: List<SectionReview> con correctas, incorrectas, omitidas, tiempo, score
- `getQuestionReview(int index)`: QuestionReview con pregunta, respuesta usuario, respuesta correcta, explicación
- `getOverallScore()`: double porcentaje
- `isPassed()`: bool
- `getScoreByType()`: Map<QuestionType, int> aciertos por tipo

**`SectionReview`:**
- partName, correctas, incorrectas, omitidas, tiempo, score

**`QuestionReview`:**
- question, userAnswer, correctAnswer, isCorrect, explanation

**Reglas estrictas:**
- Solo se puede revisar después de completar el examen
- No se puede modificar respuesta durante revisión
- La revisión es de SOLO lectura

---

## FASE 7 — Integración con la app (2 archivos)

### Paso 7.1: Actualizar `lib/features/exams/exams_screen.dart`

- Al pulsar "Iniciar" en SIELE -> navegar a SieleSelectorScreen
- Al pulsar "Iniciar" en DELE -> navegar a DeleSelectorScreen (nuevo)

### Paso 7.2: Actualizar `lib/core/state/app_state.dart`

- Añadir `sieleModuleScores: Map<String, int>` para guardar puntuaciones SIELE por módulo
- Añadir `deleScores: Map<String, int>` para guardar puntuaciones DELE por nivel
- Método `setSieleModuleScore(String moduleId, int score)`
- Método `setDeleScore(String level, int score)`
- Actualizar examModels para reflejar estructura modular SIELE

---

## RESUMEN DE ARCHIVOS A CREAR

1. `lib/features/exams/models/exam_models.dart` — Modelos de datos
2. `lib/features/exams/data/exam_structures.dart` — Estructuras reales DELE/SIELE
3. `lib/features/exams/engine/exam_engine.dart` — Motor base + SIELE + DELE
4. `lib/features/exams/widgets/exam_dashboard.dart` — Dashboard reutilizable
5. `lib/features/exams/siele_exam_screen.dart` — Pantalla SIELE
6. `lib/features/exams/dele_exam_screen.dart` — Pantalla DELE
7. `lib/features/exams/engine/review_engine.dart` — Revisión post-examen
8. `lib/features/exams/exams_screen.dart` — Actualizado (navegación)
9. `lib/core/state/app_state.dart` — Actualizado (guardar scores)

## REGLAS NO NEGOCIABLEES

1. **NUNCA** modificar los tiempos oficiales del examen
2. **NUNCA** permitir saltar partes en SIELE
3. **NUNCA** permitir volver a parte anterior una vez completada
4. **NUNCA** modificar respuesta después de completar parte
5. **NUNCA** omitir partes en DELE (las 4 son obligatorias)
6. **NUNCA** reiniciar examen en curso (crear nueva instancia)
7. **NUNCA** mezclar niveles en DELE (un examen es de un solo nivel)
8. **SIEMPRE** cancelar timers en dispose()
9. **SIEMPRE** mostrar timer visible durante parte activa
10. **SIEMPRE** bloquear sección al llegar a 0 en SIELE
