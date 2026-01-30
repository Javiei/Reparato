# Configuración de Firebase para Reparato

## ⚠️ IMPORTANTE: Sigue estos pasos en orden

### 1. Instalar FlutterFire CLI

Abre una terminal y ejecuta:

```bash
dart pub global activate flutterfire_cli
```

### 2. Crear Proyecto en Firebase Console

1. Ve a https://console.firebase.google.com/
2. Haz clic en "Agregar proyecto"
3. Nombre del proyecto: **Reparato**
4. Habilita Google Analytics (opcional)
5. Crea el proyecto

### 3. Configurar Firebase en la App

Desde la raíz del proyecto (`C:/Users/Javier Soto/OneDrive/Escritorio/Reparto`), ejecuta:

```bash
flutterfire configure
```

**Selecciona:**
- Proyecto: Reparato
- Plataformas: Android, iOS (ambas)
- Esto creará automáticamente `lib/firebase_options.dart`

### 4. Habilitar Authentication

En Firebase Console:

1. Ve a **Build** > **Authentication**
2. Haz clic en "Get started"
3. En la pestaña "Sign-in method", habilita:
   - ✅ **Email/Password** (habilitar)
   - ✅ **Google** (habilitar y configurar)
   - ⚠️ **Phone** (opcional, requiere configuración adicional)

#### Configurar Google Sign-In:

**Para Android:**
1. En Authentication > Sign-in method > Google
2. Habilita el proveedor
3. Agrega tu email de soporte
4. Descarga el archivo SHA-1:
   ```bash
   cd android
   ./gradlew signingReport
   ```
5. Copia el SHA-1 y agrégalo en Firebase Console > Project Settings > Android app

**Para iOS:**
1. Descarga el archivo `GoogleService-Info.plist`
2. Agrégalo a `ios/Runner/` en Xcode

### 5. Crear Firestore Database

1. Ve a **Build** > **Firestore Database**
2. Haz clic en "Create database"
3. Selecciona modo: **Start in test mode** (por ahora)
4. Selecciona ubicación: **us-central** (o la más cercana)
5. Haz clic en "Enable"

### 6. Configurar Reglas de Firestore

En Firestore Database > Rules, reemplaza con:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Bookings collection
    match /bookings/{bookingId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        (resource.data.customerId == request.auth.uid || 
         resource.data.providerId == request.auth.uid);

      // Messages subcollection
      match /messages/{messageId} {
        allow read, write: if request.auth != null &&
          (get(/databases/$(database)/documents/bookings/$(bookingId)).data.customerId == request.auth.uid ||
           get(/databases/$(database)/documents/bookings/$(bookingId)).data.providerId == request.auth.uid);
      }
    }
    
    // Services collection
    match /services/{serviceId} {
      allow read: if true;
      allow write: if false;
    }
  }
}
```

Haz clic en **Publish**.

### 7. Configurar Firebase Storage (Opcional)

1. Ve a **Build** > **Storage**
2. Haz clic en "Get started"
3. Acepta las reglas de seguridad por defecto
4. Haz clic en "Done"

### 8. Configurar Cloud Messaging (Notificaciones)

1. Ve a **Build** > **Cloud Messaging**
2. Sigue las instrucciones para Android e iOS

**Para Android:**
- El archivo `google-services.json` ya está configurado por FlutterFire CLI

**Para iOS:**
- Necesitas configurar APNs (Apple Push Notification service)
- Requiere una cuenta de Apple Developer

### 9. Actualizar main.dart

El archivo `lib/main.dart` ya está configurado, pero asegúrate de importar las opciones de Firebase:

```dart
import 'firebase_options.dart';

// En main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 10. Verificar Instalación

Ejecuta la app:

```bash
flutter run
```

Si ves la pantalla de onboarding, ¡Firebase está configurado correctamente! 🎉

## Solución de Problemas

### Error: "No Firebase App"
- Asegúrate de haber ejecutado `flutterfire configure`
- Verifica que `firebase_options.dart` existe en `lib/`

### Error: "Google Sign-In failed"
- Verifica que agregaste el SHA-1 en Firebase Console
- Asegúrate de habilitar Google Sign-In en Authentication

### Error: "Firestore permission denied"
- Verifica las reglas de Firestore
- Asegúrate de estar autenticado

### Error de compilación en Android
- Limpia el proyecto: `flutter clean`
- Ejecuta: `flutter pub get`
- Intenta de nuevo: `flutter run`

## Próximos Pasos

Una vez configurado Firebase:

1. ✅ Prueba el registro de usuarios
2. ✅ Prueba el inicio de sesión
3. ✅ Verifica que los datos se guarden en Firestore
4. ⏳ Implementa el flujo completo de reservas
5. ⏳ Agrega Google Maps
6. ⏳ Configura notificaciones push

## Recursos Útiles

- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase Auth Docs](https://firebase.google.com/docs/auth)
- [Firestore Docs](https://firebase.google.com/docs/firestore)

---

**¿Necesitas ayuda?** Revisa la documentación oficial o contacta al equipo de desarrollo.
