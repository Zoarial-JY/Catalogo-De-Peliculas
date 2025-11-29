# 🎬 Catálogo de Películas – Flutter + Firebase  
Proyecto Integrador – Jesús Yael Romero Juárez

---

## 📱 Descripción del proyecto
Esta aplicación móvil permite a los usuarios visualizar un catálogo de películas, consultar información detallada de cada título y administrar el contenido (solo para un usuario administrador).  
El proyecto fue desarrollado con **Flutter** y utiliza **Firebase Authentication** y **Cloud Firestore** como backend.

---

## 🚀 Funcionalidades principales

### ✅ 1. Autenticación de usuarios  
- Registro con correo y contraseña  
- Inicio y cierre de sesión  
- Implementado con FirebaseAuth  

---

### ✅ 2. Catálogo de películas  
- Lista de películas obtenidas desde Firestore  
- Cada película muestra título + imagen  
- Actualización en tiempo real mediante `StreamBuilder`  

---

### ✅ 3. Detalle de película  
Incluye:
- Título  
- Año  
- Director  
- Género  
- Sinopsis  
- Imagen en alta resolución  

---

### ✅ 4. Administración del catálogo (solo admin)  
Acceso restringido al correo administrador mediante lógica en Flutter y reglas de Firestore.

Funciones:
- ➕ Agregar películas  
- 🗑 Eliminar películas  
- ✏️ Editar películas (feature adicional)  
- Campos administrables:
  - Título  
  - Año  
  - Director  
  - Género  
  - Sinopsis  
  - Imagen (URL)  

---

## 🛠 Tecnologías y herramientas utilizadas
- Flutter SDK
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Core
- Android Studio / VS Code
- Emuladores y dispositivos físicos

---

## 🧱 Arquitectura
- `main.dart` – Rutas y pantallas principales  
- `MovieCatalogScreen` – Catálogo  
- `MovieDetailScreen` – Detalle  
- `AdminMoviesScreen` – CRUD completo  
- `LoginScreen` / `RegisterScreen` / `WelcomeScreen` – Autenticación  
- `widgets/app_footer.dart` – Footer global reutilizable  

---

## 🔒 Seguridad
Reglas de Firestore configuradas para permitir:
- Lectura pública del catálogo
- Escritura solo para un correo administrador:

```js
allow write: if request.auth != null 
              && request.auth.token.email == "miadmin@correo.com";
