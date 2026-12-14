import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';
import '../models/venta.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;
  static Future<Database>? _databaseFuture;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databaseFuture = _databaseFuture ??= _initDatabase();

    try {
      _database = await databaseFuture;
      return _database!;
    } catch (_) {
      if (identical(_databaseFuture, databaseFuture)) {
        _databaseFuture = null;
      }
      rethrow;
    }
  }

  Future<Database> _initDatabase() async {
    final ruta = join(await getDatabasesPath(), 'ventas_piscicola.db');

    return await openDatabase(
      ruta,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL COLLATE NOCASE UNIQUE,
            categoria TEXT NOT NULL,
            precio REAL NOT NULL CHECK(precio > 0),
            stock INTEGER NOT NULL CHECK(stock >= 0),
            unidad_medida TEXT NOT NULL,
            activo INTEGER NOT NULL DEFAULT 1
          )
        ''');

        await db.execute('''
          CREATE TABLE ventas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            producto_id INTEGER NOT NULL,
            cantidad INTEGER NOT NULL CHECK(cantidad > 0),
            precio_unitario REAL NOT NULL,
            total REAL NOT NULL,
            medio_pago TEXT NOT NULL,
            fecha TEXT NOT NULL,
            FOREIGN KEY (producto_id)
              REFERENCES productos(id)
          )
        ''');
      },
    );
  }

  Future<int> insertarProducto(Producto producto) async {
    final db = await database;

    return await db.insert(
      'productos',
      producto.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Producto>> obtenerProductos({
    String busqueda = '',
    String? categoria,
  }) async {
    final db = await database;

    String condicion = '1 = 1';
    final argumentos = <Object?>[];

    if (busqueda.isNotEmpty) {
      condicion += ' AND nombre LIKE ?';
      argumentos.add('%$busqueda%');
    }

    if (categoria != null && categoria.isNotEmpty) {
      condicion += ' AND categoria = ?';
      argumentos.add(categoria);
    }

    final resultado = await db.query(
      'productos',
      where: condicion,
      whereArgs: argumentos,
      orderBy: 'nombre ASC',
    );

    return resultado.map((mapa) => Producto.fromMap(mapa)).toList();
  }

  Future<int> actualizarProducto(Producto producto) async {
    final db = await database;

    return await db.update(
      'productos',
      producto.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> contarVentasProducto(int productoId) async {
    final db = await database;

    final resultado = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM ventas WHERE producto_id = ?',
      [productoId],
    );

    return resultado.first['total'] as int;
  }

  Future<int> eliminarProducto(int id) async {
    final db = await database;

    return await db.delete('productos', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Producto>> obtenerProductosParaVenta() async {
    final db = await database;

    final resultado = await db.query(
      'productos',
      where: 'activo = 1 AND stock > 0',
      orderBy: 'nombre ASC',
    );

    return resultado.map((mapa) => Producto.fromMap(mapa)).toList();
  }

  Future<void> registrarVenta(Venta venta) async {
    final db = await database;

    await db.transaction((txn) async {
      final productos = await txn.query(
        'productos',
        where: 'id = ? AND activo = 1 AND stock >= ?',
        whereArgs: [venta.productoId, venta.cantidad],
      );

      if (productos.isEmpty) {
        throw Exception(
          'El producto no está disponible o no tiene existencias suficientes.',
        );
      }

      final precioActual = (productos.first['precio'] as num).toDouble();

      final totalCalculado = venta.cantidad * precioActual;

      final filasActualizadas = await txn.rawUpdate(
        '''
        UPDATE productos
        SET stock = stock - ?
        WHERE id = ? AND activo = 1 AND stock >= ?
        ''',
        [venta.cantidad, venta.productoId, venta.cantidad],
      );

      if (filasActualizadas != 1) {
        throw Exception(
          'El producto no está disponible o no tiene existencias suficientes.',
        );
      }

      await txn.insert('ventas', {
        'producto_id': venta.productoId,
        'cantidad': venta.cantidad,
        'precio_unitario': precioActual,
        'total': totalCalculado,
        'medio_pago': venta.medioPago,
        'fecha': venta.fecha,
      });
    });
  }

  Future<List<Map<String, dynamic>>> obtenerHistorialVentas() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT
        ventas.id,
        productos.nombre AS nombre_producto,
        ventas.cantidad,
        ventas.precio_unitario,
        ventas.total,
        ventas.medio_pago,
        ventas.fecha
      FROM ventas
      INNER JOIN productos
        ON ventas.producto_id = productos.id
      ORDER BY ventas.fecha DESC, ventas.id DESC
    ''');
  }

  Future<double> obtenerTotalHistorialVentas() async {
    final db = await database;

    final resultado = await db.rawQuery('''
      SELECT COALESCE(SUM(total), 0) AS total_vendido
      FROM ventas
    ''');

    return (resultado.first['total_vendido'] as num).toDouble();
  }

  Future<Map<String, num>> obtenerResumenVentasEnFecha(String fecha) async {
    final db = await database;

    final resultado = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS cantidad_ventas,
        COALESCE(SUM(total), 0) AS total_vendido
      FROM ventas
      WHERE fecha LIKE ?
      ''',
      ['$fecha%'],
    );

    return {
      'cantidad_ventas': resultado.first['cantidad_ventas'] as int,
      'total_vendido': (resultado.first['total_vendido'] as num).toDouble(),
    };
  }

  Future<double> totalVendidoEnFecha(String fecha) async {
    final resumen = await obtenerResumenVentasEnFecha(fecha);

    return resumen['total_vendido']!.toDouble();
  }

  Future<Map<String, int>> obtenerResumenProductos() async {
    final db = await database;

    final resultado = await db.rawQuery('''
      SELECT
        COUNT(*) AS total,
        COUNT(CASE WHEN activo = 1 THEN 1 END) AS activos,
        COUNT(CASE WHEN stock BETWEEN 1 AND 5 THEN 1 END) AS stock_bajo,
        COUNT(CASE WHEN stock = 0 THEN 1 END) AS agotados,
        COUNT(CASE WHEN stock > 5 THEN 1 END) AS disponibles
      FROM productos
    ''');

    return {
      'total': resultado.first['total'] as int,
      'activos': resultado.first['activos'] as int,
      'stock_bajo': resultado.first['stock_bajo'] as int,
      'agotados': resultado.first['agotados'] as int,
      'disponibles': resultado.first['disponibles'] as int,
    };
  }
}
