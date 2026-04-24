# parcial_2

Aplicacion Flutter para analisis de accidentes de transito y gestion CRUD de establecimientos.

## Descripcion del proyecto

Este proyecto implementa dos modulos principales:

1. Modulo de accidentes:
- consume datos abiertos de siniestros viales,
- calcula estadisticas en un isolate,
- presenta graficas con `fl_chart`.

2. Modulo de establecimientos:
- lista establecimientos,
- permite crear, editar y eliminar,
- maneja carga de logo con multipart/form-data.

## APIs usadas

1. Accidentes (Open Data Colombia):
- Base: `https://www.datos.gov.co/resource`
- Endpoint usado: `ezt8-5wyj.json?$limit=100000`

2. Establecimientos (VisionTIC):
- Base: `https://parking.visiontic.com.co/api`

## Endpoints

### Accidentes

- `GET /ezt8-5wyj.json?$limit=100000`

Implementacion en:
- `lib/services/accident_service.dart`

### Establecimientos

- `GET /establecimientos`
- `GET /establecimientos/{id}`
- `POST /establecimientos` (multipart)
- `POST /establecimiento-update/{id}` (multipart + `_method=PUT`)
- `DELETE /establecimientos/{id}`

Implementacion en:
- `lib/services/establishment_service.dart`

## Paquetes usados

- `dio`: cliente HTTP
- `go_router`: enrutamiento declarativo
- `flutter_dotenv`: variables de entorno
- `fl_chart`: graficas (pie/bar)
- `skeletonizer`: placeholders de carga
- `image_picker`: seleccion de imagen (galeria/camara)

## Variables de entorno

Archivo `.env` en la raiz:

```env
ACCIDENT_API=https://www.datos.gov.co/resource
PARKING_API=https://parking.visiontic.com.co/api
```

Configuracion en `pubspec.yaml`:

```yaml
flutter:
	assets:
		- .env
```

Inicializacion en `main.dart`:

```dart
WidgetsFlutterBinding.ensureInitialized();
await dotenv.load(fileName: '.env');
```

## Arquitectura

Estructura base (clean/simple):

```text
lib/
├── core/
│   ├── constants/
│   ├── router/
│   └── utils/
├── isolates/
├── models/
├── services/
├── views/
│   ├── dashboard/
│   ├── accidents/
│   └── establishments/
└── widgets/
```

### Responsabilidades

- `models/`: mapeo de datos (`fromJson`, `toJson`)
- `services/`: acceso HTTP y manejo de errores
- `isolates/`: computo pesado fuera del hilo UI
- `views/`: pantallas y estados UI (`loading/success/error`)
- `core/router/`: definicion de rutas

## Uso de Isolate

Archivo:
- `lib/isolates/accident_stats_isolate.dart`

Se usa `Isolate.run()` para procesar estadisticas de accidentes:

- distribucion por clase de accidente,
- distribucion por gravedad,
- top 5 barrios,
- distribucion por dia de la semana.

Logs en consola:

- `[Isolate] Iniciado — N registros recibidos`
- `[Isolate] Completado en X ms`

## Rutas go_router

Definidas en `lib/core/router/app_router.dart` y constantes en `lib/core/constants/app_routes.dart`.

- `/` -> DashboardScreen
- `/accidents` -> AccidentsScreen
- `/establishments` -> EstablishmentsScreen
- `/establishments/:id` -> EstablishmentDetailScreen

## Flujo funcional

### Dashboard

- Muestra resumen real:
	- total accidentes cargados
	- total establecimientos registrados
- Navegacion con `push` a modulos.

### Accidentes

- Estados: loading/success/error
- Loading con `Skeletonizer`
- En success:
	- PieChart por tipo de accidente
	- PieChart por severidad
	- BarChart top 5 barrios
	- BarChart por dia de semana

### Establecimientos

- Estados: loading/success/error
- Loading con `Skeletonizer`
- Listado con `ListView.builder`
- Detalle con acciones:
	- Editar
	- Eliminar (con confirmacion)
- Formulario reutilizable para crear/editar
- Seleccion de imagen:
	- galeria
	- camara
- Refresco automatico de lista despues de crear/editar/eliminar

## Ejemplos JSON

### Accidente (ejemplo)

```json
{
	"clase_de_accidente": "Choque",
	"gravedad_del_accidente": "Con heridos",
	"barrio_hecho": "Centro",
	"dia": "Lunes",
	"hora": "14:30:00",
	"area": "Urbana",
	"clase_de_vehiculo": "Automovil"
}
```

### Establecimiento (ejemplo)

```json
{
	"id": 116,
	"nombre": "Parking Demo",
	"nit": "900123456",
	"direccion": "Calle 8 #7-52",
	"telefono": "3175158403",
	"logo": "pfSZ6K6DsFKzIj63c6EESQJSOwGxg5z0gzBLR8y6.jpg"
}
```

## Instalacion y ejecucion

1. Clonar proyecto.
2. Crear `.env` en la raiz (ver seccion Variables de entorno).
3. Instalar dependencias:

```bash
flutter pub get
```

4. Ejecutar analisis estatico:

```bash
flutter analyze
```

5. Ejecutar app:

```bash
flutter run
```

## Capturas

<img src="/caps/1.jpeg" width="300" />
<img src="/caps/2.jpeg" width="300" />
<img src="/caps/3.jpeg" width="300" />
<img src="/caps/4.jpeg" width="300" />
<img src="/caps/5.jpeg" width="300" />
<img src="/caps/6.jpeg" width="300" />
<img src="/caps/7.jpeg" width="300" />



## Notas QA

- Navegacion con `push/pop` validada en flujo normal.
- Back seguro implementado para escenarios sin historial (fallback a rutas principales).
- `flutter analyze` debe ejecutarse sin issues antes de entrega.
