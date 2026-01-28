# Reparato - Service Marketplace App

Una aplicación de marketplace de servicios similar a Uber, pero para servicios del hogar como plomería, electricidad, mudanzas, limpieza, y más.

## Características

### Para Clientes
- ✅ Explorar servicios disponibles
- ✅ Reservar servicios con fecha y hora
- ✅ Ver proveedores disponibles
- ✅ Seguimiento en tiempo real
- ✅ Historial de reservas
- ✅ Notificaciones

### Para Proveedores
- ✅ Recibir solicitudes de servicio
- ✅ Aceptar/Rechazar trabajos
- ✅ Toggle de disponibilidad
- ✅ Ver ganancias y estadísticas
- ✅ Navegación a ubicación del cliente
- ✅ Gestión de trabajos activos

## Servicios Disponibles

1. 🔧 Plomería
2. ⚡ Electricidad
3. 🚚 Mudanza
4. 🧹 Limpieza
5. 🎨 Pintura
6. 🔨 Carpintería
7. ❄️ Refrigeración/AC
8. 📱 Reparación de Electrodomésticos

## Configuración de Firebase

### Paso 1: Instalar FlutterFire CLI

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli
```

### Paso 2: Crear Proyecto Firebase

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Crea un nuevo proyecto llamado "Reparato"
3. Habilita Google Analytics (opcional)

### Paso 3: Configurar Firebase en Flutter

```bash
# Ejecutar desde la raíz del proyecto
flutterfire configure
```

Esto creará automáticamente:
- `firebase_options.dart` en `lib/`
- Archivos de configuración para Android e iOS

### Paso 4: Habilitar Servicios de Firebase

En Firebase Console:

#### Authentication
1. Ve a Authentication > Sign-in method
2. Habilita:
   - Email/Password
   - Google
   - Phone (opcional)

#### Firestore Database
1. Ve a Firestore Database
2. Crea una base de datos en modo de prueba
3. Configura las reglas de seguridad:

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
    }
    
    // Services collection (read-only for users)
    match /services/{serviceId} {
      allow read: if true;
      allow write: if false; // Only admins can write
    }
  }
}
```

#### Firebase Storage (opcional)
1. Ve a Storage
2. Crea un bucket
3. Configura reglas de seguridad

#### Cloud Messaging (para notificaciones)
1. Ve a Cloud Messaging
2. Configura las credenciales para Android e iOS

### Paso 5: Configuración de Android

Edita `android/app/build.gradle`:

```gradle
android {
    defaultConfig {
        minSdkVersion 21  // Cambiar de 16 a 21
        multiDexEnabled true
    }
}
```

### Paso 6: Configuración de iOS

Edita `ios/Podfile`:

```ruby
platform :ios, '13.0'  # Cambiar a 13.0 o superior
```

## Instalación

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en emulador/dispositivo
flutter run
```

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada
├── config/                   # Configuraciones
├── models/                   # Modelos de datos
│   ├── user_model.dart
│   ├── service_model.dart
│   ├── booking_model.dart
│   └── onboarding_model.dart
├── screens/                  # Pantallas
│   ├── onboarding/
│   ├── auth/
│   ├── customer/
│   ├── provider/
│   └── shared/
├── widgets/                  # Widgets reutilizables
│   ├── common/
│   ├── customer/
│   └── provider/
├── services/                 # Servicios
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── notification_service.dart
├── repositories/             # Repositorios
├── providers/                # State management (Riverpod)
└── theme/                    # Temas y estilos
    ├── app_colors.dart
    └── app_theme.dart
```

## Tecnologías Utilizadas

- **Flutter** - Framework de UI
- **Firebase Auth** - Autenticación
- **Cloud Firestore** - Base de datos
- **Firebase Storage** - Almacenamiento de archivos
- **Firebase Messaging** - Notificaciones push
- **Google Maps** - Mapas y ubicación
- **Riverpod** - State management
- **Go Router** - Navegación

## Próximos Pasos

1. ✅ Configurar Firebase
2. ⏳ Implementar flujo de reservas completo
3. ⏳ Integrar Google Maps para tracking
4. ⏳ Agregar sistema de pagos (Stripe/PayPal)
5. ⏳ Implementar chat en tiempo real
6. ⏳ Sistema de calificaciones y reseñas
7. ⏳ Panel de administración web
8. ⏳ Pruebas unitarias e integración
9. ⏳ Despliegue en Play Store y App Store

## Licencia

Este proyecto es privado y confidencial.

## Contacto

Para más información, contacta al equipo de desarrollo.
