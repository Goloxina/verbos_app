# APP Aprender español
## Manual de decisiones y convenciones del proyecto

**Versión:** 0.2 — actualizado 29 de octubre 2026  
**Fecha:** 29 de octubre de 2026  
**Estado:** documentación actualizada con el estado real del proyecto.

> Este documento distingue las decisiones respaldadas por el contexto disponible de las propuestas que todavía deben confirmarse. No se debe interpretar una propuesta como una decisión aprobada.

---

## 1. Cómo utilizar este documento

- **Confirmado:** decisión expresada por el usuario o criterio de proyecto claramente establecido.
- **Provisional:** dirección técnica o de producto mencionada anteriormente, pero que conviene volver a confirmar.
- **Pendiente:** información que falta comprobar o decidir.
- Cuando se cambie una decisión, actualizar este documento y añadir una entrada al registro de decisiones.
- Antes de implementar algo que contradiga este manual, detenerse y comprobar si la decisión ha cambiado.
- El código existente es la fuente de verdad sobre lo que está implementado; este documento no demuestra que una función ya exista.

---

## 2. Identidad y objetivos del producto

### 2.1 Propósito

Construir una aplicación para aprender español, con especial atención a estudiantes rusohablantes y a la calidad de las explicaciones lingüísticas y de los ejercicios.

### 2.2 Principios pedagógicos confirmados

- La gramática explícita y las explicaciones comprensibles son parte importante de la propuesta de valor.
- Los ejercicios deben tener una función didáctica clara y un contexto comunicativo significativo.
- No basar el producto en la repetición de tarjetas de vocabulario, matrices o frases descontextualizadas.
- Priorizar la calidad lingüística, el uso natural del español y la pronunciación por encima de la gamificación.
- Tener en cuenta la progresión desde la comprensión/reconocimiento hacia la producción.
- Evitar cargar al alumno con etiquetas gramaticales innecesarias como CD, CI o «dativo» cuando se puede explicar directamente quién hace algo, qué cambia y quién recibe o resulta afectado.
- La aplicación está dedicada a aprender español. Los idiomas de interfaz y las ayudas para escribir en la lengua del alumno son cuestiones distintas del idioma que se aprende.

### 2.3 Estructura del producto

El producto se compone de **3 módulos independientes**:

| Módulo | Estado | Descripción |
|---|---|---|
| **Cursos** | Implementado | Lecciones con bloques modulares: gramática, videos, ejercicios de distintos tipos |
| **Vocabulario** | Próximamente | Entrenamiento de vocabulario tipo Duolingo |
| **Verbos** | Implementado (mejorable) | Conjugación verbal con ejercicios de opción múltiple |

**MVP inicial:** solo el módulo Cursos será funcional. Los otros 2 se muestran como "próximamente" hasta estar listos.

---

## 3. Tecnologías y arquitectura

### 3.1 Tecnologías confirmadas

- **Frontend:** Flutter con Dart
- **Estado management:** Provider
- **Backend:** Sin backend en MVP. Datos en archivos Dart/JSON.
- **Base de datos:** Sin base de datos en MVP. Se pospone para una fase futura.
- **Herramienta de autoría para profesores:** Se pospone. El contenido se define en archivos Dart.
- **Plataformas objetivo:** Android, iOS, Windows, macOS, Linux, Web.

### 3.2 Separación de responsabilidades

- **Aplicación del alumno:** navegación por el curso, lecciones, ejercicios, explicaciones y progreso básico.
- **Backend/API:** reglas de negocio, acceso a datos y comunicación con los clientes (futuro).
- **Base de datos:** persistencia de usuarios, estructura del curso, contenido y progreso (futuro).
- **Herramienta de autoría:** creación y edición de contenido por el profesor, si se mantiene el CMS (futuro).
- **Frontend:** presentación y comportamiento de la interfaz; no duplicar en él reglas de negocio que deban pertenecer al backend.

---

## 4. Convenciones de programación

### 4.1 Convenciones confirmadas

- Comunicación e instrucciones de trabajo en español.
- Identificadores de código en inglés.
- Nombres de clases en inglés, no traducidos al español.
- Nombres de carpetas en minúsculas.
- Nombres de archivos en *camelCase* cuando corresponda.
- Mantener una estructura preparada para crecer, pero evitando crear archivos y componentes vacíos sin utilidad.
- Preferir componentes pequeños, claros y prácticos, con responsabilidades bien definidas.
- Incluir comentarios y explicaciones suficientes para que un principiante pueda comprender el código.
- Empezar por una interfaz mínima que permita ver cambios reales y validar el proyecto progresivamente.

### 4.2 Criterios recomendados para cada cambio

1. Comprender primero el comportamiento actual.
2. Identificar los archivos afectados antes de editar.
3. Realizar un cambio pequeño y coherente cada vez.
4. Evitar refactorizaciones no solicitadas que mezclen objetivos distintos.
5. Ejecutar las comprobaciones disponibles después del cambio.
6. Explicar qué se ha modificado, por qué y cómo comprobarlo.
7. No afirmar que algo funciona si no se ha probado.
8. No reemplazar archivos completos cuando basta un cambio localizado, salvo que resulte más seguro y se explique el motivo.

---

## 5. Interfaz y experiencia de usuario

### 5.1 Dirección de producto

- Empezar con una interfaz sencilla y visible; no intentar diseñar todo el producto final antes de validar las primeras pantallas.
- La aplicación final deberá contemplar móvil, tablet y PC.
- La experiencia debe favorecer el aprendizaje y la comprensión, no solo la acumulación de puntos.
- Se ha propuesto una pantalla inicial con acceso claro a las áreas principales y una navegación de usuario organizada.
- Implementar un sistema de recompensas por los puntos de las lecciones, se desbloquearán videos divertidos relacionados como alex marteil o linguriosa, recetas, documentales de historia, novelas?
-implementar un sistema de configuración que permita al estudiante elegir como se llaman algunas cosas en las que no hay criterio único (pretérito perfecto simple/pretérito indefinido)
-codigo de colores para los verbos (un tono indicativo, otro subjuntivo y otro infinitivo, gerundio y participio)
-Añadir modelos de examen y examenes SIELE y DELE 

### 5.2 Estructura de lecciones

- Lecciones planas (sin jerarquía de niveles/unidades) con bloques modulares internos.
- Cada lección es una lista de bloques que pueden mezclarse: explicaciones, videos, ejercicios, vocabulario, texto libre.
- Layout responsive:
  - **Móvil:** lista vertical de bloques, scroll suave.
  - **Tablet/PC:** navegación lateral con tabla de contenidos + contenido principal.

### 5.3 Tipos de bloque disponibles

| Tipo | Descripción |
|---|---|
| `text` | Texto libre (contenido informativo) |
| `grammar` | Explicación gramatical con texto y ejemplos |
| `video` | Video embebido (YouTube, Vimeo, o archivo local) |
| `vocabulary` | Lista de palabras con traducción y género |
| `multipleChoice` | Opción múltiple (4 opciones, 1 correcta) |
| `write` | Escribir respuesta (validación flexible) |
| `match` | Emparejar dos columnas |
| `listen` | Escuchar audio y escribir |
| `order` | Ordenar palabras para formar frase |

---

## 6. Contenido y herramientas del profesor

**Estado:** se pospone la herramienta de autoría. El contenido se define en archivos Dart.

Criterios pedagógicos:
- El contenido debe estar contextualizado y ser lingüísticamente natural.
- Cada ejercicio debe tener un objetivo identificable.
- Las explicaciones deben ayudar a comprender el uso, no limitarse a dar una etiqueta.
- No añadir contenido únicamente para aumentar el volumen de la aplicación.

---

## 7. Git y flujo de trabajo

- Trabajar con cambios pequeños y comprensibles.
- Revisar `git status` antes de preparar un commit.
- Usar mensajes de commit claros que describan el cambio.
- No mezclar funcionalidades independientes en un mismo commit cuando pueda evitarse.
- Comprobar qué archivos se han modificado antes de confirmar los cambios.
- Explicar cómo volver atrás de forma segura antes de usar comandos destructivos.
- No sobrescribir cambios del usuario ni ejecutar operaciones destructivas sin explicar sus consecuencias.

**Pendiente:** confirmar la estrategia de ramas vigente para este repositorio y acordar una convención de mensajes de commit.

---

## 8. Uso de asistentes de programación

El usuario está probando Ollama, Cline y Continue en VS Code.

Reglas de trabajo recomendadas:
1. Proporcionar a la IA este manual y el checklist actualizado.
2. Darle una tarea acotada, con archivos implicados y criterios de aceptación.
3. Pedirle que inspeccione el código antes de proponer cambios.
4. Evitar pedir que implemente muchas funcionalidades a la vez.
5. Revisar el diff antes de aceptar los cambios.
6. Ejecutar pruebas y comprobar el resultado visual o funcional.
7. Actualizar el checklist solo después de verificar el resultado.
8. Si hay incertidumbre sobre un requisito, preguntar antes de inventar una solución.

---

## 9. Registro de decisiones

| ID | Decisión | Estado | Observaciones |
|---|---|---|---|
| DEC-001 | El producto se centra en aprender español. | Confirmado | No confundir idioma aprendido con idioma de interfaz. |
| DEC-002 | Flutter para el frontend. | Confirmado | Reemplaza a React. Framework multiplataforma. |
| DEC-003 | 3 módulos: Cursos, Vocabulario, Verbos. | Confirmado | MVP inicial: solo Cursos funcional. |
| DEC-004 | Priorizar gramática explícita, contexto, naturalidad y pronunciación. | Confirmado | Evitar ejercicios repetitivos sin función didáctica. |
| DEC-005 | Sin backend en MVP. Datos en archivos Dart. | Confirmado | Backend se pospone para fase futura. |
| DEC-006 | Lecciones con bloques modulares. | Confirmado | 9 tipos de bloque definidos. |
| DEC-007 | CMS del profesor pospuesto. | Confirmado | Contenido se define en archivos Dart. |
| DEC-008 | Identificadores de código en inglés; carpetas en minúsculas. | Confirmado | Mantener coherencia en todo el repositorio. |
| DEC-009 | Layout responsive: móvil lista vertical, tablet/PC navegación lateral. | Confirmado | Adaptar UI al tamaño de pantalla. |

---

## 10. Preguntas abiertas que requieren una decisión

- ¿Cuándo empezar el módulo de Vocabulario?
- ¿Cuándo mejorar el módulo de Verbos?
- ¿Se mantiene el backend Java/Spring Boot para una fase futura?
- ¿Qué plataformas se priorizan para el MVP?
- ¿Qué autenticación y gestión de usuarios se necesitan en la primera versión?
- ¿Qué comandos de prueba, lint y compilación se ejecutan en cada parte del proyecto?
