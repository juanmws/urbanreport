# UrbanReport

Aplicación móvil para reportar problemas urbanos, como huecos en la calle, luminarias dañadas, basura acumulada o fugas de agua, y dar seguimiento a su estado.

Proyecto semestral de Desarrollo de Software VI, Universidad Tecnológica de Panamá, 2026.

## Funciones

- Registro e inicio de sesión con sesión persistente.
- Creación de reportes con foto, coordenadas GPS y dirección de referencia opcional.
- Lista de reportes con filtros por tipo, estado y autor.
- Detalle con mapa e historial de cambios de estado.
- Edición y eliminación de reportes por su autor o por el administrador.
- Cambio de estado por parte del administrador.
- Puntos por participación y ranking de los 10 primeros ciudadanos.

## Reglas de negocio

- Crear un reporte suma 10 puntos.
- Cuando un reporte se resuelve, su autor recibe 25 puntos.
- Eliminar un reporte resta 10 puntos a su autor, sin bajar de cero.
- El estado solo avanza: pendiente, en proceso, resuelto.
- Solo el administrador cambia estados.

## Tecnologías

| Parte | Tecnologías |
|---|---|
| Aplicación | Flutter, Provider, flutter_map, geolocator, image_picker |
| API | Node.js, Express 5, JWT, bcrypt, multer |
| Base de datos | PostgreSQL en Supabase |
| Pruebas | Jest, Supertest, flutter_test |

## Estructura

```
01-app-flutter/     Aplicación móvil
02-api/             API REST
03-base-de-datos/   Esquema y datos de demostración
```

La API usa sus propias copias del esquema y los datos, en `02-api/src/db`.

## Instalación

Requisitos: Node.js, un SDK de Flutter con Dart 3.12.2 o posterior y un proyecto de Supabase.

### API

```bash
cd 02-api
npm install
cp .env.example .env
```

Completar `.env`:

| Variable | Descripción |
|---|---|
| `PORT` | Puerto de la API. Por defecto, 3000 |
| `DATABASE_URL` | Conexión de Supabase (Session pooler) |
| `DATABASE_URL_TEST` | Conexión de un segundo proyecto, solo para pruebas |
| `JWT_SECRET` | Secreto largo y aleatorio. Es obligatorio cambiarlo |
| `JWT_EXPIRES` | Duración de la sesión. Por defecto, `7d` |

Crear las tablas y cargar los datos de demostración. Este comando borra las tablas existentes en `DATABASE_URL`:

```bash
CONFIRM_WIPE=si-borrar-produccion npm run db:setup
```

Iniciar la API:

```bash
npm start
```

Para comprobar que responde: `http://localhost:3000/api/health`.

Los datos incluyen cuentas de demostración. No deben usarse en un entorno público sin cambiar sus contraseñas.

### Aplicación

Emulador de Android, con la API en la misma computadora:

```bash
cd 01-app-flutter
flutter pub get
flutter run
```

Teléfono físico en la misma red que la computadora:

```bash
flutter run --dart-define=API_BASE_URL=http://IP_DE_LA_COMPUTADORA:3000
```

En iPhone, elegir antes un equipo de desarrollo en Xcode, en Signing & Capabilities. En macOS también se puede usar el script incluido:

```bash
IPHONE_ID=ID_DEL_DISPOSITIVO ./run_iphone.sh
```

El identificador se obtiene con `flutter devices`.

## API

Salvo el registro, el inicio de sesión y la comprobación de estado, todas las rutas de la tabla requieren el encabezado `Authorization: Bearer TOKEN`.

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/api/health` | Comprobar el estado de la API |
| POST | `/api/auth/register` | Crear una cuenta |
| POST | `/api/auth/login` | Iniciar sesión |
| GET | `/api/reports` | Listar reportes |
| POST | `/api/reports` | Crear un reporte |
| GET | `/api/reports/:id` | Ver un reporte |
| PUT | `/api/reports/:id` | Editar un reporte (autor o administrador) |
| DELETE | `/api/reports/:id` | Eliminar un reporte (autor o administrador) |
| PATCH | `/api/reports/:id/status` | Cambiar el estado (administrador) |
| GET | `/api/users/me` | Ver el perfil propio |
| GET | `/api/users/ranking` | Ver el ranking |

Las fotos se envían como `multipart/form-data` en el campo `photo`, con un máximo de 5 MB.

## Pruebas

Las pruebas de la API borran los datos de `DATABASE_URL_TEST`, por lo que esa base debe ser distinta de la principal.

```bash
cd 02-api
npm test
```

```bash
cd 01-app-flutter
flutter test
```
