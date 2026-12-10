# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante universitario que planifica entregas semanales de desarrollo móvil.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único: 101–105), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas
Lista: tarjetas de tareas (configuración de repositorio, modelo JSON, GoRouter, README y formulario) y futura acción para crear.
Detalle: información completa, banner contextual de estado y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

---

## API de tareas

- **Endpoint base y recurso:** `https://jsonplaceholder.typicode.com/todos`
- **Filtro aplicado (`userId`):** Se envía el parámetro de consulta `?userId=2` para obtener únicamente las tareas asignadas al usuario 2.
- **Campos recibidos desde la API:** `id` (entero), `userId` (entero), `title` (cadena de texto) y `completed` (booleano, mapeado a `isCompleted` en el modelo `Task`).
- **Valores completados por defecto en TaskFlow:** Como JSONPlaceholder no provee descripción ni prioridad, `Task.fromJson` asigna `'Sin descripción (API)'` a `description` y `'Sin prioridad (API)'` a `priority`.
- **Persistencia local temporal:** Marcar o desmarcar una tarea como completada ejecuta `save()` sobre una copia en memoria dentro de `RemoteTaskRepository`. JSONPlaceholder es una API de solo lectura para esta práctica, por lo que al reiniciar la aplicación las tareas vuelven a su estado remoto original.

---

## Manejo de Estados Asíncronos (Sesión 8)

La pantalla principal (`TaskListScreen`) gestiona de forma reactiva cuatro estados derivados de `TasksViewModel` mediante `ChangeNotifier`:

1. **Estado de carga (`isLoading == true`):** Se activa automáticamente al iniciar la aplicación o al invocar `loadTasks()` desde el botón de la barra superior o el gesto *pull-to-refresh* (`RefreshIndicator`). Muestra un `CircularProgressIndicator` con mensaje de sincronización.
2. **Estado de éxito (lista poblada):** Se muestra cuando la petición HTTP 200 devuelve elementos válidos. Renderiza un `ListView.builder` con `AlwaysScrollableScrollPhysics()` para permitir deslizar hacia abajo y refrescar incluso si hay pocos elementos.
3. **Estado de error (`errorMessage != null`):** Provocado al desactivar la conexión a internet (Modo Avión) antes de solicitar una actualización. Dio captura la excepción de red y la vista presenta el mensaje de fallo junto al botón **Reintentar**, que permite recuperar los datos al restablecer la red sin reiniciar la aplicación.
4. **Estado vacío (`isEmpty == true`):** Provocado configurando temporalmente `userId = 9999` en `TaskApiService`. El servidor responde con HTTP 200 y un arreglo vacío `[]`; la interfaz diferencia este caso de un error mostrando el icono de bandeja vacía y el botón **Actualizar**.

---

## Formulario de Nueva Tarea (Sesión 9)

Se implementó la pantalla `TaskFormScreen` accesible desde la ruta `/new` mediante el botón flotante **Nueva tarea**:

- **Validación con `Form` y `GlobalKey<FormState>`:** Exige un título no vacío de al menos 3 caracteres y muestra mensajes descriptivos en español ante entradas inválidas.
- **Controladores y estado local:** Gestiona `TextEditingController` para título y descripción (liberados en `dispose()`), un `DropdownButtonFormField` para prioridad (`Alta`, `Media`, `Baja`) y un selector de fecha opcional mediante `showDatePicker`.
- **Retorno de borrador (`TaskDraft`):** Al guardar un formulario válido, `context.pop(draft)` devuelve los datos a `TaskListScreen` para confirmarlos en un `SnackBar` sin simular persistencia remota. El botón **Cancelar** regresa sin emitir mensaje.

---

## Operaciones CRUD y Persistencia Simulada (Sesión 10)

Se completó el flujo completo de creación, lectura, actualización y eliminación de tareas conectado a JSONPlaceholder:

- **Crear (`POST /todos`):** Desde `TaskFormScreen`, al guardar un borrador válido se envía una petición `POST` y se añade la nueva tarea al final de la lista mostrando un `SnackBar` de confirmación.
- **Actualizar (`PATCH /todos/:id`):** Desde `TaskDetailScreen`, el botón **Editar título** abre un diálogo modal; si el nuevo título tiene al menos 3 caracteres, envía `PATCH` y actualiza la vista tras confirmar la respuesta HTTP.
- **Eliminar (`DELETE /todos/:id`):** El botón **Eliminar tarea** solicita confirmación mediante un `AlertDialog`; solo si el usuario confirma se ejecuta `DELETE` y regresa al listado.
- **Nota sobre persistencia simulada:** JSONPlaceholder responde con códigos HTTP exitosos (`201` y `200`) simulando la escritura, pero no almacena cambios reales en su base de datos. Al recargar la lista desde el servidor o reiniciar la aplicación, los registros vuelven a su estado remoto original.

---

## Manejo de Excepciones y Control de Envíos (Sesión 11)

Se implementó la clase `TaskFailure` en `lib/core/task_failure.dart` para traducir errores técnicos de red y formato en mensajes comprensibles para el usuario:

- **Diferenciación de errores en `RemoteTaskRepository`:**
  - *Sin conexión a internet:* Captura `DioException` sin respuesta HTTP y muestra `"Revisa tu conexión a internet."`.
  - *Error HTTP del servidor:* Captura respuestas con código de error (probado con `/ruta-inexistente` → HTTP 404) y muestra `"La API respondió con HTTP 404."`.
  - *Tiempo de espera agotado / formato inválido:* Informa `"El servidor tardó demasiado."` o `"La API devolvió datos inesperados."`.
- **Bloqueo de envíos duplicados (`isSaving`):** `TasksViewModel` expone `isSaving` para deshabilitar los botones de guardado y eliminación mientras una petición HTTP está en curso, evitando duplicados al pulsar repetidamente.

---

## Pruebas Automatizadas (Sesión 12)

Se implementó una suite de pruebas unitarias y de widgets en la carpeta `test/` sin dependencia de conexión a internet mediante `FakeTaskRepository`:

- **`test/task_model_test.dart`:** Verifica la conversión `Task.fromJson` desde el esquema remoto (`completed`) y el rellenado de valores por defecto (`description` y `priority`).
- **`test/tasks_view_model_test.dart`:** Valida los estados `isEmpty` y `errorMessage` en `TasksViewModel` ante respuestas vacías o excepciones `TaskFailure`.
- **`test/task_widgets_test.dart`:** Comprueba la validación de título obligatorio en `TaskFormScreen` y la renderización de los estados vacío y error en `TaskListScreen`.

---

## Preferencias Locales de Usuario (Sesión 13)

Se incorporó persistencia ligera en el dispositivo mediante `shared_preferences` (`SharedPreferencesAsync`) a través de `UserPreferences` y `SettingsScreen` (`/settings`):

- **Lectura y escritura asíncrona:** Al abrir `SettingsScreen` o `TaskListScreen`, se consulta la clave `user_name` (con valor por defecto `'Estudiante'`) para mostrar el saludo en el encabezado y prellenar el formulario de configuración.
- **Alcance de seguridad:** Este almacenamiento corresponde únicamente a una preferencia local de personalización de interfaz y **no constituye una sesión autenticada** ni almacena credenciales, contraseñas o tokens de acceso.

---

## Búsqueda, Filtrado y Accesibilidad (Sesión 14)

Se incorporó filtrado local en memoria sobre `TasksViewModel` (`visibleTasks`) mediante `TaskSearchControls`:

- **Búsqueda insensible a mayúsculas:** Filtra por coincidencia parcial en `title` manteniendo el foco del `TextEditingController` durante las reconstrucciones.
- **Filtro combinado y limpieza:** Permite activar el interruptor **Solo pendientes** simultáneamente con la búsqueda textual y restablecer ambos criterios con **Limpiar filtros**, diferenciando el mensaje `"No hay resultados para estos filtros."` del estado vacío de la API.
- **Accesibilidad:** Todos los botones de icono cuentan con `tooltip`, los estados se comunican mediante texto e icono (sin depender solo del color) y la disposición admite escalado de fuente grande en Android.

---

## TaskFlow

Aplicación móvil desarrollada en Flutter para gestionar actividades académicas y entregas semanales. Está dirigida a estudiantes universitarios que necesitan consultar tareas pendientes, filtrarlas por estado o título, registrar nuevas actividades y personalizar su perfil local en el dispositivo.

## Requisitos

- **Flutter SDK:** 3.x o superior (con Dart SDK incluido).
- **Android SDK:** API 24 (Android 7.0) o superior para compilación y ejecución.
- **Entorno de ejecución:** Teléfono Android físico con depuración USB/inalámbrica o emulador Android configurado.
- **Conexión a internet:** Requerida para consultar y simular operaciones contra la API REST.

## Instalación

1. Clonar el repositorio y entrar a la carpeta del proyecto:
   ```bash
   git clone [https://github.com/WinterPovea/AplicacionesMoviles.git](https://github.com/WinterPovea/AplicacionesMoviles.git)
   cd taskflow