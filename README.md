# Trivia del Libro de Mormón

Aplicación Flutter (Android) con preguntas del Libro de Mormón. Las
preguntas se cargan dinámicamente desde el servidor
`https://trivialm.elnodo.cc/quizlm/quizlm.json`, `quizlm2.json`,
`quizlm3.json`, ... y la app las recorre como una **sucesión continua de
preguntas**: cuando se terminan las preguntas de un JSON, hace una pausa
y le pregunta al usuario si desea continuar con el siguiente.

## Modos de juego

- **Trivia Normal** — recorre todos los lotes disponibles en orden. 3
  vidas al inicio (sin límite de tiempo). Cada acierto vale 50 puntos.
  Cada 1500 puntos obtienes una vida extra. Las vidas y el puntaje son
  globales a toda la partida: no se reinician al cambiar de lote.
- **Trivia con tiempo** — mismas reglas, pero cada lote tiene 60
  segundos. El cronómetro se reinicia al comenzar un nuevo lote y se
  pausa mientras el usuario decide si continuar.

## Acceso

- **Acceder con mi cuenta de Gmail** — abre el selector de cuenta nativo
  de Android. Muestra tu nombre y foto en el menú principal.
- **Entrar como Invitado** — entra como `Jugador` sin pedir datos.
- **Cerrar sesión** — desde el menú principal (solo si entraste con Gmail).
- **Política de Privacidad** — texto estático accesible desde el login.
- **Salir** — cierra la app en Android.

## Lotes de preguntas

La aplicación sondea los archivos `quizlm.json`, `quizlm2.json`, ... hasta
`quizlm{maxLevels}.json` y descarga solo los que responden HTTP 200. Los
archivos inexistentes (404) simplemente se omiten. Cuando termina un lote
y existe un siguiente, aparece un diálogo preguntando al usuario si
quiere continuar.

## Estructura

```
lib/
├── core/             constantes, tema visual
├── data/             modelos, datasource remoto, repositorios
└── presentation/     páginas y widgets
```

## Comandos

```bash
# 1. Bootstrap del proyecto (sólo la primera vez, para agregar android/ ios/ web/)
#    Requiere Flutter SDK instalado en el sistema.
flutter create . --project-name trivialm_app --org com.davburgos7 --platforms=android
flutter pub get

# 2. Ejecutar tests
flutter test

# 3. Análisis estático
flutter analyze

# 4. Lanzar en un emulador o dispositivo Android conectado
flutter run

# 5. Generar APK de release
flutter build apk --release
```

## Configuración Android

### Permisos de Internet y visibilidad de paquetes

`AndroidManifest.xml` ya incluye el permiso `INTERNET` y los `<queries>`
necesarios para `google_sign_in` y `url_launcher`. Si vuelves a generar
el manifest con `flutter create .`, vuelve a aplicar estos cambios.

### Configuración de Google Sign-In (login con Gmail)

La pantalla "Acceder con mi cuenta de Gmail" usa el paquete `google_sign_in`.
Para que **funcione de verdad** (no falle con `ApiException: 10`) necesitas
registrar la firma SHA-1 de tu Android keystore en Google Cloud. Pasos:

1. **Crea un proyecto en [Google Cloud Console](https://console.cloud.google.com/)**
   y habilita la API "Google Identity" (o "Google+ API").

2. **Ve a _APIs y servicios → Credenciales → Crear credenciales → ID de cliente de OAuth**:
   - Tipo: **Android**
   - Nombre: `trivialm_app debug` (o el que prefieras)
   - Package name: `com.davburgos7.trivialm_app` (el que está en
     `android/app/build.gradle.kts → applicationId`).
   - SHA-1: el de tu keystore de debug (paso 3).

3. **Obtén el SHA-1 del keystore de debug**:
   ```bash
   # Linux/macOS
   keytool -list -v -keystore ~/.android/debug.keystore \
       -alias androiddebugkey -storepass android

   # Windows (PowerShell, %USERPROFILE%\.android\debug.keystore)
   keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" `
       -alias androiddebugkey -storepass android
   ```
   Copia la línea `SHA1: xx:xx:xx:...` en el campo SHA-1 del paso 2.

4. **(Opcional) Web Client ID** — solo si necesitas tokens de servidor:
   crea también un ID de cliente tipo **Web application** y pasa su valor
   al constructor de `GoogleSignIn` en
   `lib/data/datasources/google_auth_datasource.dart`:
   ```dart
   GoogleSignIn(
     scopes: const ['email', 'profile'],
     serverClientId: 'TU-WEB-CLIENT-ID.apps.googleusercontent.com',
   );
   ```
   Para obtener el `displayName`, `email` y `photoUrl` (lo que usa esta app)
   no es necesario.

5. **Repite para el keystore de release** si vas a publicar la app
   (mismo comando pero contra tu keystore propio).

### Firebase (opcional)

Esta app **no requiere Firebase**. Si en algún momento quieres usar
Firebase Auth u otros servicios, sigue
[https://firebase.google.com/docs/flutter/setup](https://firebase.google.com/docs/flutter/setup)
y coloca el `google-services.json` resultante en `android/app/`.

## Imagen del menú principal

La pantalla de inicio muestra un placeholder con un icono de libro. Para usar
la ilustración original de los pantallazos, coloca el archivo
`assets/images/lehi.png` (o `.jpg`) en esa ruta, agrégalo en `pubspec.yaml`
bajo `flutter.assets` y reemplaza el widget `TriviaIllustration` en
`lib/presentation/widgets/illustration_placeholder.dart`.

