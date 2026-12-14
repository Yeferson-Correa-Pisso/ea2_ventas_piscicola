# Ventas – Piscícola

Aplicación móvil Flutter para registrar productos y ventas de una unidad
productiva piscícola. Los datos se guardan localmente con SQLite y las
operaciones principales funcionan sin conexión a internet.

## Datos de la evidencia

- Aprendiz: Yeferson Correa Pisso
.
- Ficha: 3410385.
- Unidad productiva: Piscícola.

## Funcionalidades

- Registrar, consultar, buscar, filtrar, editar, activar y desactivar productos.
- Clasificar existencias: agotado (0), stock bajo (1 a 5) y disponible (más de 5).
- Registrar ventas de productos activos con existencias.
- Calcular el total, descontar stock y conservar el precio histórico dentro de una
  transacción SQLite.
- Consultar el historial de ventas y el resumen del día.

La aplicación inicia sin un catálogo precargado para no inventar ni insertar
productos en los datos reales. Para la evidencia, registra al menos diez productos
propios o realistas distribuidos en las categorías Pescado fresco, Filetes y
Procesados.

## Requerimientos funcionales

| Código | Estado |
| --- | --- |
| RF01 | Cumplido: resumen de inventario y ventas del día. |
| RF02 | Cumplido: lista ordenada con categoría, precio y estado de stock. |
| RF03 | Cumplido: búsqueda por nombre mientras se escribe. |
| RF04 | Cumplido: filtro por categoría. |
| RF05 | Cumplido: formulario de registro con validaciones. |
| RF06 | Cumplido: formulario reutilizado para editar. |
| RF07 | Cumplido: confirmación antes de eliminar y protección de productos con ventas. |
| RF08 | Cumplido: selección, cantidad, pago, total automático y registro transaccional. |
| RF09 | Cumplido: historial ordenado con nombre del producto y total vendido. |
| RF10 | Cumplido: accesos desde Inicio y retorno mediante la flecha del AppBar. |

## Categorías y unidades

Categorías: Pescado fresco, Filetes y Procesados.

Unidades: Unidad, Kg, Libra, Litro y Paquete.

## Ejecución y pruebas

Requiere Flutter SDK y un emulador Android o dispositivo físico con depuración USB.

```powershell
flutter pub get
flutter run
```

Para verificar el proyecto:

```powershell
flutter analyze
flutter test
```

Para compilar una APK:

```powershell
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. La
configuración Android actual firma el build release con la clave debug; configura
una clave release propia antes de distribuirlo formalmente.

## Bocetos

- [Inicio](docs/bocetos/Inicio.png)
- [Productos](docs/bocetos/Productos.png)
- [Formulario de producto](docs/bocetos/Formulario_de_producto.png)
- [Registro de ventas](docs/bocetos/Registrar_ventas.png)
- [Historial de ventas](docs/bocetos/Historia_ventas.png)

## Capturas para la evidencia

Pendiente de capturar desde la aplicación funcionando. Guarda aquí capturas de
las cinco pantallas y de los casos CP04, CP07, CP08 y CP09; no se incluyen imágenes
simuladas como evidencia.

## Estructura principal

- `lib/models/`: modelos de productos y ventas.
- `lib/database/`: acceso SQLite.
- `lib/providers/`: estado compartido.
- `lib/screens/`: pantallas.
- `lib/widgets/`: componentes reutilizables.
- `lib/utils/formatos.dart`: formatos de precios y fechas.
- `lib/utils/validadores.dart`: validaciones compartidas de formularios.
- `docs/bocetos/`: diseños de referencia.
- `docs/capturas/`: capturas pendientes de la aplicación funcionando.
