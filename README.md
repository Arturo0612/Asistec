# AsisTec

Aplicación móvil de gestión escolar desarrollada en Flutter, enfocada en la administración de asistencia, tareas, syllabus y recursos, con roles diferenciados para docentes y alumnos.

## Características principales

- **Autenticación de usuarios** mediante Firebase Auth (login diferenciado por rol).
- **Gestión de asistencia**: registro y consulta de asistencia por clase.
- **Gestión de tareas**: creación, entrega y seguimiento de tareas escolares.
- **Syllabus**: consulta del programa de la materia por parte del alumno.
- **Recursos**: acceso a materiales compartidos por el docente.
- **Roles de usuario**: experiencias distintas para docente y alumno dentro de la misma app.

## Tecnologías utilizadas

- **Flutter** / **Dart** — desarrollo multiplataforma de la interfaz y lógica de la app.
- **Firebase Authentication** — manejo de usuarios y sesiones.
- **Cloud Firestore** — base de datos en tiempo real para asistencia, tareas, syllabus y recursos.

## Roles de usuario

| Rol | Puede hacer |
|---|---|
| **Docente** | Pasar/registrar asistencia, crear y calificar tareas, publicar syllabus y recursos |
| **Alumno** | Consultar su asistencia, entregar tareas, ver syllabus y recursos de la materia |

## Instalación y ejecución

1. Clona el repositorio:
   ```bash
   git clone https://github.com/Arturo0612/Asistec.git
   cd Asistec
   ```

2. Instala las dependencias:
   ```bash
   flutter pub get
   ```

3. Configura Firebase:
   - Crea un proyecto en [Firebase Console](https://console.firebase.google.com/).
   - Habilita **Authentication** (correo/contraseña) y **Cloud Firestore**.
   - Descarga el archivo `google-services.json` (Android) y/o `GoogleService-Info.plist` (iOS) y colócalo en la carpeta correspondiente del proyecto (`android/app/` o `ios/Runner/`).

4. Ejecuta la app:
   ```bash
   flutter run
   ```

## Estado del proyecto
terminado

## Autor

**Arturo** — Estudiante de Ingeniería en Tecnología de Software, FIME-UANL
[GitHub](https://github.com/Arturo0612) · [LinkedIn](https://www.linkedin.com/in/arturo-ledezma-mata-228163313/)

**Alan**
[GitHub](https://github.com/Alanar3)
**Donato**
[GitHub](https://github.com/Donatc)
## Licencia

Este proyecto es de uso académico. asi que se adapto a la licencia MIT.
