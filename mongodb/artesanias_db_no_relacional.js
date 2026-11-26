db = db.getSiblingDB('artesanias_db');
db.dropDatabase();

const ENTERO      = { bsonType: ['int', 'long'] };
const ENTERO_POS  = { bsonType: ['int', 'long'], minimum: 0 };
const ENTERO_NULO = { bsonType: ['int', 'long', 'null'] };
const TEXTO       = { bsonType: 'string', minLength: 1 };
const TEXTO_NULO  = { bsonType: ['string', 'null'] };
const FECHA       = { bsonType: 'date' };
const DINERO      = { bsonType: 'decimal', minimum: 0 };

const MUNICIPIO_EMBEBIDO = {
    bsonType: 'object',
    required: ['id_municipio', 'nombre_municipio', 'id_departamento', 'nombre_departamento'],
    properties: {
        id_municipio: ENTERO,
        nombre_municipio: TEXTO,
        id_departamento: ENTERO,
        nombre_departamento: TEXTO
    }
};

function crear(nombre, esquema, expr) {
    const validador = { $jsonSchema: esquema };
    if (expr) validador.$expr = expr;
    db.createCollection(nombre, {
        validator: validador,
        validationLevel: 'strict',
        validationAction: 'error'
    });
}

crear('contadores', {
    bsonType: 'object',
    required: ['_id', 'seq'],
    properties: { _id: { bsonType: 'string' }, seq: ENTERO_POS }
});

crear('departamentos', {
    bsonType: 'object',
    required: ['_id', 'nombre_departamento'],
    additionalProperties: false,
    properties: {
        _id: ENTERO,
        nombre_departamento: { bsonType: 'string', minLength: 1, maxLength: 100, pattern: '^[^0-9]+$' }
    }
});
db.departamentos.createIndex({ nombre_departamento: 1 }, { unique: true });

crear('municipios', {
    bsonType: 'object',
    required: ['_id', 'nombre_municipio', 'departamento'],
    properties: {
        _id: ENTERO,
        nombre_municipio: { bsonType: 'string', minLength: 1, maxLength: 100, pattern: '^[^0-9]+$' },
        departamento: {
            bsonType: 'object',
            required: ['id_departamento', 'nombre_departamento'],
            properties: { id_departamento: ENTERO, nombre_departamento: TEXTO }
        }
    }
});
db.municipios.createIndex({ nombre_municipio: 1, 'departamento.id_departamento': 1 }, { unique: true });

crear('talleres', {
    bsonType: 'object',
    required: ['_id', 'ubicacion', 'capacidad_productiva', 'municipio'],
    properties: {
        _id: ENTERO,
        ubicacion: { bsonType: 'string', minLength: 5, maxLength: 255 },
        capacidad_productiva: ENTERO_POS,
        municipio: MUNICIPIO_EMBEBIDO
    }
});
db.talleres.createIndex({ 'municipio.id_municipio': 1 });

crear('tecnicas', {
    bsonType: 'object',
    required: ['_id', 'nombre_tecnica'],
    properties: {
        _id: ENTERO,
        nombre_tecnica: { bsonType: 'string', minLength: 3, maxLength: 100 },
        descripcion: TEXTO_NULO
    }
});
db.tecnicas.createIndex({ nombre_tecnica: 1 }, { unique: true });

crear('artesanos', {
    bsonType: 'object',
    required: ['_id', 'nombre_artesano', 'apellido_artesano', 'documento', 'municipio_origen', 'taller', 'tecnicas'],
    properties: {
        _id: ENTERO,
        nombre_artesano: { bsonType: 'string', minLength: 1, maxLength: 100 },
        apellido_artesano: { bsonType: 'string', minLength: 1, maxLength: 100 },
        documento: { bsonType: 'string', pattern: '^[0-9]{6,12}$' },
        municipio_origen: MUNICIPIO_EMBEBIDO,
        taller: {
            bsonType: ['object', 'null'],
            required: ['id_taller', 'ubicacion', 'id_municipio', 'nombre_municipio'],
            properties: { id_taller: ENTERO, ubicacion: TEXTO, id_municipio: ENTERO, nombre_municipio: TEXTO }
        },
        tecnicas: {
            bsonType: 'array',
            uniqueItems: true,
            items: {
                bsonType: 'object',
                required: ['id_tecnica', 'nombre_tecnica'],
                properties: { id_tecnica: ENTERO, nombre_tecnica: TEXTO }
            }
        }
    }
});
db.artesanos.createIndex({ documento: 1 }, { unique: true });
db.artesanos.createIndex({ 'taller.id_taller': 1 });
db.artesanos.createIndex({ 'municipio_origen.id_municipio': 1 });
db.artesanos.createIndex({ 'tecnicas.id_tecnica': 1 });

crear('ferias', {
    bsonType: 'object',
    required: ['_id', 'nombre_feria', 'fecha_inicio', 'fecha_fin', 'participantes'],
    properties: {
        _id: ENTERO,
        nombre_feria: { bsonType: 'string', minLength: 1, maxLength: 150 },
        fecha_inicio: FECHA,
        fecha_fin: FECHA,
        participantes: {
            bsonType: 'array',
            items: {
                bsonType: 'object',
                required: ['id_artesano', 'artesano', 'fecha_inscripcion'],
                properties: { id_artesano: ENTERO, artesano: TEXTO, fecha_inscripcion: FECHA }
            }
        }
    }
}, { $gte: ['$fecha_fin', '$fecha_inicio'] });
db.ferias.createIndex({ nombre_feria: 1, fecha_inicio: 1 }, { unique: true });
db.ferias.createIndex({ 'participantes.id_artesano': 1 });

crear('categorias', {
    bsonType: 'object',
    required: ['_id', 'nombre_categoria'],
    properties: {
        _id: ENTERO,
        nombre_categoria: { bsonType: 'string', minLength: 3, maxLength: 100 },
        descripcion_categoria: TEXTO_NULO
    }
});
db.categorias.createIndex({ nombre_categoria: 1 }, { unique: true });

crear('materias_primas', {
    bsonType: 'object',
    required: ['_id', 'nombre_material'],
    properties: {
        _id: ENTERO,
        nombre_material: { bsonType: 'string', minLength: 3, maxLength: 100 },
        tipo_fibra: TEXTO_NULO,
        descripcion: TEXTO_NULO
    }
});
db.materias_primas.createIndex({ nombre_material: 1 }, { unique: true });

crear('productos', {
    bsonType: 'object',
    required: ['_id', 'nombre_producto', 'precio_cop', 'stock_actual', 'stock_minimo', 'estado_producto',
               'categoria', 'artesano', 'tecnica', 'materias_primas', 'atributos', 'inventario'],
    properties: {
        _id: ENTERO,
        nombre_producto: { bsonType: 'string', minLength: 1, maxLength: 150 },
        precio_cop: DINERO,
        stock_actual: ENTERO_POS,
        stock_minimo: ENTERO_POS,
        estado_producto: { enum: ['Activo', 'Inactivo'] },
        categoria: {
            bsonType: ['object', 'null'],
            required: ['id_categoria', 'nombre_categoria'],
            properties: { id_categoria: ENTERO, nombre_categoria: TEXTO }
        },
        artesano: {
            bsonType: ['object', 'null'],
            required: ['id_artesano', 'nombre_completo'],
            properties: {
                id_artesano: ENTERO,
                nombre_completo: TEXTO,
                id_taller: ENTERO_NULO,
                taller: TEXTO_NULO,
                municipio_origen: TEXTO,
                departamento_origen: TEXTO
            }
        },
        tecnica: {
            bsonType: ['object', 'null'],
            required: ['id_tecnica', 'nombre_tecnica'],
            properties: { id_tecnica: ENTERO, nombre_tecnica: TEXTO }
        },
        materias_primas: {
            bsonType: 'array',
            items: {
                bsonType: 'object',
                required: ['id_materia', 'nombre_material'],
                properties: {
                    id_materia: ENTERO,
                    nombre_material: TEXTO,
                    tipo_fibra: TEXTO_NULO,
                    proporcion_uso: { bsonType: ['string', 'null'], pattern: '^[0-9]{1,3}%$' }
                }
            }
        },
        atributos: {
            bsonType: 'array',
            items: {
                bsonType: 'object',
                required: ['nombre', 'valor'],
                properties: {
                    nombre: { bsonType: 'string', pattern: '^[a-z][a-z0-9_]*$', maxLength: 50 },
                    valor: { bsonType: 'string', minLength: 1, maxLength: 100 }
                }
            }
        },
        inventario: {
            bsonType: 'object',
            required: ['ubicacion_bodega', 'ultima_actualizacion'],
            properties: {
                ubicacion_bodega: { bsonType: 'string', minLength: 1, maxLength: 100 },
                ultima_actualizacion: FECHA
            }
        }
    },
    anyOf: [
        { properties: { estado_producto: { enum: ['Inactivo'] } } },
        { properties: { categoria: { bsonType: 'object' } } }
    ]
});
db.productos.createIndex({ 'categoria.id_categoria': 1 });
db.productos.createIndex({ 'artesano.id_artesano': 1 });
db.productos.createIndex({ 'tecnica.id_tecnica': 1 });
db.productos.createIndex({ 'materias_primas.id_materia': 1 });
db.productos.createIndex({ 'atributos.nombre': 1, 'atributos.valor': 1 });
db.productos.createIndex({ estado_producto: 1, stock_actual: 1 });

crear('movimientos_inventario', {
    bsonType: 'object',
    required: ['_id', 'id_producto', 'tipo_movimiento', 'cantidad', 'fecha_movimiento'],
    properties: {
        _id: ENTERO,
        id_producto: ENTERO,
        tipo_movimiento: { enum: ['Entrada', 'Salida', 'Ajuste'] },
        cantidad: ENTERO,
        fecha_movimiento: FECHA,
        observacion: TEXTO_NULO
    }
});
db.movimientos_inventario.createIndex({ id_producto: 1, fecha_movimiento: 1 });

crear('clientes', {
    bsonType: 'object',
    required: ['_id', 'nombre_cliente', 'correo', 'direcciones', 'carrito'],
    properties: {
        _id: ENTERO,
        nombre_cliente: { bsonType: 'string', minLength: 1, maxLength: 100 },
        correo: { bsonType: 'string', maxLength: 150, pattern: '^[^@\\s]+@[^@\\s]+\\.[a-z]{2,}$' },
        telefono: { bsonType: ['string', 'null'], pattern: '^\\+?[0-9]{7,15}$' },
        direcciones: {
            bsonType: 'array',
            maxItems: 5,
            items: {
                bsonType: 'object',
                required: ['id_direccion', 'direccion_exacta', 'municipio'],
                properties: {
                    id_direccion: ENTERO,
                    direccion_exacta: { bsonType: 'string', minLength: 5, maxLength: 255 },
                    municipio: MUNICIPIO_EMBEBIDO
                }
            }
        },
        carrito: {
            bsonType: 'object',
            required: ['fecha_creacion', 'items'],
            properties: {
                fecha_creacion: FECHA,
                items: {
                    bsonType: 'array',
                    items: {
                        bsonType: 'object',
                        required: ['id_producto', 'cantidad_solicitada'],
                        properties: {
                            id_producto: ENTERO,
                            cantidad_solicitada: { bsonType: ['int', 'long'], minimum: 1 }
                        }
                    }
                }
            }
        }
    }
});
db.clientes.createIndex({ correo: 1 }, { unique: true });
db.clientes.createIndex({ 'direcciones.id_direccion': 1 },
    { unique: true, partialFilterExpression: { 'direcciones.id_direccion': { $exists: true } } });
db.clientes.createIndex({ 'carrito.items.id_producto': 1 });

crear('estados_pedido', {
    bsonType: 'object',
    required: ['_id', 'nombre_estado'],
    properties: {
        _id: ENTERO,
        nombre_estado: { bsonType: 'string', minLength: 1, maxLength: 50, pattern: '^[^0-9]+$' }
    }
});
db.estados_pedido.createIndex({ nombre_estado: 1 }, { unique: true });

crear('metodos_pago', {
    bsonType: 'object',
    required: ['_id', 'tipo_pago', 'pasarela'],
    properties: {
        _id: ENTERO,
        tipo_pago: { bsonType: 'string', minLength: 1, maxLength: 50 },
        pasarela: { bsonType: 'string', minLength: 1, maxLength: 50 }
    }
});
db.metodos_pago.createIndex({ tipo_pago: 1, pasarela: 1 }, { unique: true });

crear('pedidos', {
    bsonType: 'object',
    required: ['_id', 'fecha_pedido', 'estado', 'cliente', 'direccion_envio', 'detalle', 'pagos', 'historial_estados'],
    properties: {
        _id: ENTERO,
        fecha_pedido: FECHA,
        estado: TEXTO,
        cliente: {
            bsonType: 'object',
            required: ['id_cliente', 'nombre_cliente'],
            properties: { id_cliente: ENTERO, nombre_cliente: TEXTO }
        },
        direccion_envio: {
            bsonType: 'object',
            required: ['id_direccion', 'direccion_exacta', 'id_municipio', 'nombre_municipio',
                       'id_departamento', 'nombre_departamento'],
            properties: {
                id_direccion: ENTERO,
                direccion_exacta: TEXTO,
                id_municipio: ENTERO,
                nombre_municipio: TEXTO,
                id_departamento: ENTERO,
                nombre_departamento: TEXTO
            }
        },
        detalle: {
            bsonType: 'array',
            items: {
                bsonType: 'object',
                required: ['id_detalle', 'id_producto', 'nombre_producto', 'cantidad', 'precio_unitario_cop'],
                properties: {
                    id_detalle: ENTERO,
                    id_producto: ENTERO,
                    nombre_producto: TEXTO,
                    id_categoria: ENTERO_NULO,
                    nombre_categoria: TEXTO_NULO,
                    id_artesano: ENTERO_NULO,
                    artesano: TEXTO_NULO,
                    id_tecnica: ENTERO_NULO,
                    tecnica: TEXTO_NULO,
                    cantidad: { bsonType: ['int', 'long'], minimum: 1 },
                    precio_unitario_cop: DINERO
                }
            }
        },
        pagos: {
            bsonType: 'array',
            items: {
                bsonType: 'object',
                required: ['id_transaccion', 'metodo', 'estado_transaccion', 'valor_pagado', 'fecha_pago'],
                properties: {
                    id_transaccion: ENTERO,
                    metodo: {
                        bsonType: 'object',
                        required: ['id_metodo', 'tipo_pago', 'pasarela'],
                        properties: { id_metodo: ENTERO, tipo_pago: TEXTO, pasarela: TEXTO }
                    },
                    estado_transaccion: { enum: ['Aprobado', 'Rechazado', 'Pendiente', 'Reembolso pendiente', 'Reembolsado'] },
                    valor_pagado: DINERO,
                    fecha_pago: FECHA
                }
            }
        },
        historial_estados: {
            bsonType: 'array',
            items: {
                bsonType: 'object',
                required: ['estado', 'fecha'],
                properties: { estado: TEXTO, fecha: FECHA }
            }
        }
    }
});
db.pedidos.createIndex({ 'cliente.id_cliente': 1, fecha_pedido: -1 });
db.pedidos.createIndex({ estado: 1 });
db.pedidos.createIndex({ 'detalle.id_producto': 1 });
db.pedidos.createIndex({ 'detalle.id_artesano': 1 });
db.pedidos.createIndex({ 'pagos.metodo.id_metodo': 1 });
db.pedidos.createIndex({ 'pagos.id_transaccion': 1 },
    { unique: true, partialFilterExpression: { 'pagos.id_transaccion': { $exists: true } } });

crear('resenas', {
    bsonType: 'object',
    required: ['_id', 'id_producto', 'id_cliente', 'calificacion_estrellas', 'fecha_resena'],
    properties: {
        _id: ENTERO,
        id_producto: ENTERO,
        id_cliente: ENTERO,
        calificacion_estrellas: { bsonType: ['int', 'long'], minimum: 1, maximum: 5 },
        comentarios: TEXTO_NULO,
        fecha_resena: FECHA
    }
});
db.resenas.createIndex({ id_producto: 1, id_cliente: 1 }, { unique: true });
db.resenas.createIndex({ id_cliente: 1 });

crear('busquedas_semanticas', {
    bsonType: 'object',
    required: ['_id', 'texto_consulta', 'fecha_busqueda'],
    properties: {
        _id: ENTERO,
        id_cliente: ENTERO_NULO,
        texto_consulta: { bsonType: 'string', minLength: 1, maxLength: 500 },
        embedding: {
            bsonType: ['array', 'null'],
            minItems: 1,
            items: { bsonType: ['double', 'int', 'long', 'decimal'] }
        },
        fecha_busqueda: FECHA
    }
});
db.busquedas_semanticas.createIndex({ id_cliente: 1 });

crear('alertas_stock', {
    bsonType: 'object',
    required: ['_id', 'id_producto', 'stock_actual', 'stock_minimo', 'tipo_alerta', 'fecha_alerta', 'atendida'],
    properties: {
        _id: ENTERO,
        id_producto: ENTERO,
        stock_actual: ENTERO,
        stock_minimo: ENTERO,
        tipo_alerta: { enum: ['Stock bajo', 'Agotado'] },
        fecha_alerta: FECHA,
        atendida: { bsonType: 'bool' }
    }
});
db.alertas_stock.createIndex({ atendida: 1, fecha_alerta: 1 });

crear('auditoria_precios', {
    bsonType: 'object',
    required: ['_id', 'id_producto', 'precio_nuevo_cop', 'fecha_cambio', 'usuario_db'],
    properties: {
        _id: ENTERO,
        id_producto: ENTERO,
        precio_anterior_cop: { bsonType: ['decimal', 'null'] },
        precio_nuevo_cop: DINERO,
        fecha_cambio: FECHA,
        usuario_db: TEXTO
    }
});
db.auditoria_precios.createIndex({ id_producto: 1, fecha_cambio: -1 });

crear('auditoria_artesanos', {
    bsonType: 'object',
    required: ['_id', 'id_artesano', 'fecha_cambio', 'usuario_bd', 'detalle_cambio'],
    properties: {
        _id: ENTERO,
        id_artesano: ENTERO,
        fecha_cambio: FECHA,
        usuario_bd: TEXTO,
        detalle_cambio: TEXTO
    }
});
db.auditoria_artesanos.createIndex({ id_artesano: 1 });

crear('bitacora_operaciones', {
    bsonType: 'object',
    required: ['_id', 'tabla_afectada', 'operacion', 'id_registro', 'fecha_operacion'],
    properties: {
        _id: ENTERO,
        tabla_afectada: TEXTO,
        operacion: { enum: ['INSERT', 'UPDATE', 'DELETE'] },
        id_registro: TEXTO,
        detalle: TEXTO_NULO,
        usuario_bd: TEXTO,
        fecha_operacion: FECHA
    }
});
db.bitacora_operaciones.createIndex({ tabla_afectada: 1, id_registro: 1 });

crear('bitacora_bd', {
    bsonType: 'object',
    required: ['_id', 'tabla_afectada', 'operacion', 'id_registro', 'usuario_conexion', 'cliente_conexion', 'fecha_operacion'],
    properties: {
        _id: ENTERO,
        tabla_afectada: TEXTO,
        operacion: { enum: ['INSERT', 'UPDATE', 'DELETE'] },
        id_registro: TEXTO,
        datos_anteriores: { bsonType: ['object', 'null'] },
        datos_nuevos: { bsonType: ['object', 'null'] },
        columnas_modificadas: TEXTO_NULO,
        usuario_conexion: TEXTO,
        roles_usuario: { bsonType: 'array' },
        cliente_conexion: TEXTO,
        fecha_operacion: FECHA
    }
});
db.bitacora_bd.createIndex({ tabla_afectada: 1, id_registro: 1 });
db.bitacora_bd.createIndex({ fecha_operacion: 1 });
db.bitacora_bd.createIndex({ usuario_conexion: 1 });

crear('registro_consultas', {
    bsonType: 'object',
    required: ['_id', 'nombre_procedimiento', 'usuario_bd', 'fecha_consulta'],
    properties: {
        _id: ENTERO,
        nombre_procedimiento: {
            enum: ['sp_consultar_catalogo', 'sp_consultar_ficha_producto', 'sp_consultar_carrito',
                   'sp_consultar_pedido', 'sp_historial_pedidos_cliente', 'sp_consultar_kardex_producto']
        },
        parametro: ENTERO_NULO,
        usuario_bd: TEXTO,
        fecha_consulta: FECHA
    }
});

crear('estadisticas_consulta', {
    bsonType: 'object',
    required: ['_id', 'total_consultas'],
    properties: {
        _id: TEXTO,
        total_consultas: ENTERO_POS,
        ultima_consulta: FECHA,
        ultimo_usuario: TEXTO
    }
});

print('Esquema creado: ' + db.getCollectionNames().length + ' colecciones en ' + db.getName());

var NOMBRE_BD = 'artesanias_db';
var BD = db.getSiblingDB(NOMBRE_BD);
var _enTransaccion = false;
var _soportaTx;
var _cacheUsuario;
var _cacheRoles;
var _cacheConexion;

function _col(nombre) { return BD.getCollection(nombre); }
function _err(mensaje) { throw new Error(mensaje); }
function _txt(v) { return v === null || v === undefined ? null : String(v).trim(); }
function _vacio(v) { const t = _txt(v); return t === null || t === ''; }
function _nulo(v) { const t = _txt(v); return t ? t : null; }
function _entero(v) { return Number.isInteger(v); }
function _dec(n) { return NumberDecimal(Number(n).toFixed(2)); }
function _num(d) { return d === null || d === undefined ? 0 : parseFloat(d.toString()); }
function _cop(n) { return Number(n).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }); }
function _hoy() {
    const d = new Date();
    return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
}
function _fecha(v) {
    if (v instanceof Date) return v;
    const d = new Date(String(v) + 'T00:00:00Z');
    if (isNaN(d.getTime())) _err('Fecha inválida: ' + v);
    return d;
}
function _iso(d) { return d.toISOString().slice(0, 10); }

function _sig(nombre) {
    return _col('contadores').findOneAndUpdate(
        { _id: nombre }, { $inc: { seq: 1 } }, { upsert: true, returnNewDocument: true }).seq;
}

function _usuario() {
    if (_cacheUsuario === undefined) {
        const info = db.runCommand({ connectionStatus: 1 }).authInfo;
        const u = info.authenticatedUsers;
        _cacheUsuario = u.length ? u[0].user : 'sin_autenticar';
        _cacheRoles = info.authenticatedUserRoles.map(r => r.role);
    }
    return _cacheUsuario;
}
function _conexion() {
    if (_cacheConexion === undefined) {
        try { _cacheConexion = String(db.runCommand({ whatsmyuri: 1 }).you); }
        catch (e) { _cacheConexion = 'desconocida'; }
    }
    return _cacheConexion;
}

function _hayTransacciones() {
    if (_soportaTx === undefined) {
        const h = db.hello();
        _soportaTx = !!(h.setName || h.msg === 'isdbgrid');
        if (!_soportaTx) {
            print('AVISO: el servidor no es un replica set; los procedimientos se ejecutan SIN transacción.');
        }
    }
    return _soportaTx;
}

function conTransaccion(fn) {
    if (_enTransaccion || !_hayTransacciones()) return fn();
    const sesion = db.getMongo().startSession();
    const anterior = BD;
    _enTransaccion = true;
    try {
        sesion.startTransaction({ readConcern: { level: 'snapshot' }, writeConcern: { w: 'majority' } });
        BD = sesion.getDatabase(NOMBRE_BD);
        const resultado = fn();
        sesion.commitTransaction();
        return resultado;
    } catch (e) {
        try { sesion.abortTransaction(); } catch (ignorado) { }
        throw e;
    } finally {
        BD = anterior;
        _enTransaccion = false;
        sesion.endSession();
    }
}

function _bitacoraOperacion(tabla, operacion, idRegistro, detalle) {
    if (_vacio(tabla) || _vacio(idRegistro)) _err('La bitácora requiere tabla e identificador del registro');
    _col('bitacora_operaciones').insertOne({
        _id: _sig('bitacora_operaciones'),
        tabla_afectada: tabla,
        operacion: operacion,
        id_registro: String(idRegistro),
        detalle: detalle === undefined ? null : detalle,
        usuario_bd: _usuario(),
        fecha_operacion: new Date()
    });
}

function _bitacoraBD(coleccion, operacion, id, antes, despues) {
    let cambios = null;
    if (operacion === 'UPDATE') {
        const claves = Array.from(new Set(Object.keys(antes).concat(Object.keys(despues))));
        cambios = claves.filter(k => EJSON.stringify(antes[k]) !== EJSON.stringify(despues[k])).join(',');
        if (!cambios) return;
    }
    _usuario();
    _col('bitacora_bd').insertOne({
        _id: _sig('bitacora_bd'),
        tabla_afectada: coleccion,
        operacion: operacion,
        id_registro: String(id),
        datos_anteriores: antes || null,
        datos_nuevos: despues || null,
        columnas_modificadas: cambios,
        usuario_conexion: _cacheUsuario,
        roles_usuario: _cacheRoles,
        cliente_conexion: _conexion(),
        fecha_operacion: new Date()
    });
}

function _insertar(coleccion, doc) {
    _col(coleccion).insertOne(doc);
    _bitacoraBD(coleccion, 'INSERT', doc._id, null, doc);
    return doc._id;
}
function _actualizar(coleccion, id, cambio, opciones) {
    const antes = _col(coleccion).findOne({ _id: id });
    if (!antes) _err('No existe el registro ' + id + ' en ' + coleccion);
    _col(coleccion).updateOne({ _id: id }, cambio, opciones || {});
    const despues = _col(coleccion).findOne({ _id: id });
    _bitacoraBD(coleccion, 'UPDATE', id, antes, despues);
    return { antes: antes, despues: despues };
}
function _actualizarSi(coleccion, id, condicion, cambio) {
    const antes = _col(coleccion).findOne({ _id: id });
    if (!antes) return null;
    const r = _col(coleccion).updateOne(Object.assign({ _id: id }, condicion), cambio);
    if (r.modifiedCount === 0) return null;
    const despues = _col(coleccion).findOne({ _id: id });
    _bitacoraBD(coleccion, 'UPDATE', id, antes, despues);
    return { antes: antes, despues: despues };
}
function _actualizarVarios(coleccion, filtro, cambio, opciones) {
    const ids = _col(coleccion).find(filtro, { _id: 1 }).toArray().map(d => d._id);
    return ids.map(id => _actualizar(coleccion, id, cambio, opciones));
}

function _municipio(idMunicipio, mensaje) {
    const m = _col('municipios').findOne({ _id: idMunicipio });
    if (!m) _err(mensaje || 'El municipio no existe');
    return {
        id_municipio: m._id,
        nombre_municipio: m.nombre_municipio,
        id_departamento: m.departamento.id_departamento,
        nombre_departamento: m.departamento.nombre_departamento
    };
}
function _resumenTaller(t) {
    return t ? { id_taller: t._id, ubicacion: t.ubicacion,
                 id_municipio: t.municipio.id_municipio, nombre_municipio: t.municipio.nombre_municipio } : null;
}
function _nombreArtesano(a) { return a.nombre_artesano + ' ' + a.apellido_artesano; }
function _resumenArtesano(a) {
    return {
        id_artesano: a._id,
        nombre_completo: _nombreArtesano(a),
        id_taller: a.taller ? a.taller.id_taller : null,
        taller: a.taller ? a.taller.ubicacion : null,
        municipio_origen: a.municipio_origen.nombre_municipio,
        departamento_origen: a.municipio_origen.nombre_departamento
    };
}
function _propagarArtesano(idArtesano) {
    const a = _col('artesanos').findOne({ _id: idArtesano });
    _actualizarVarios('productos', { 'artesano.id_artesano': idArtesano }, { $set: { artesano: _resumenArtesano(a) } });
    _actualizarVarios('ferias', { 'participantes.id_artesano': idArtesano },
        { $set: { 'participantes.$[p].artesano': _nombreArtesano(a) } },
        { arrayFilters: [{ 'p.id_artesano': idArtesano }] });
}
function _auditarArtesano(idArtesano, detalle) {
    if (_vacio(detalle)) _err('La auditoría de artesanos requiere el detalle del cambio');
    _col('auditoria_artesanos').insertOne({
        _id: _sig('auditoria_artesanos'), id_artesano: idArtesano,
        fecha_cambio: new Date(), usuario_bd: _usuario(), detalle_cambio: detalle
    });
}

function fn_valor_inventario_producto(idProducto) {
    const p = BD.productos.findOne({ _id: idProducto }, { precio_cop: 1, stock_actual: 1 });
    return p ? _dec(_num(p.precio_cop) * p.stock_actual) : _dec(0);
}

function sp_registrar_departamento(p_nombre) {
    return conTransaccion(() => {
        const nombre = _txt(p_nombre);
        if (_vacio(nombre)) _err('El nombre del departamento es obligatorio');
        if (/[0-9]/.test(nombre)) _err('Nombre de departamento inválido: no puede estar vacío ni contener números');
        if (_col('departamentos').findOne({ nombre_departamento: nombre })) _err('El departamento ya existe');
        const id = _insertar('departamentos', { _id: _sig('departamentos'), nombre_departamento: nombre });
        _bitacoraOperacion('departamentos', 'INSERT', id, 'Alta de departamento: ' + nombre);
        return id;
    });
}

function sp_registrar_municipio(p_nombre, p_id_departamento) {
    return conTransaccion(() => {
        const nombre = _txt(p_nombre);
        if (_vacio(nombre)) _err('El nombre del municipio es obligatorio');
        if (/[0-9]/.test(nombre)) _err('Nombre de municipio inválido: no puede estar vacío ni contener números');
        const dep = _col('departamentos').findOne({ _id: p_id_departamento });
        if (!dep) _err('El departamento no existe');
        if (_col('municipios').findOne({ nombre_municipio: nombre, 'departamento.id_departamento': dep._id })) {
            _err('El municipio ya existe en ese departamento');
        }
        const id = _insertar('municipios', {
            _id: _sig('municipios'),
            nombre_municipio: nombre,
            departamento: { id_departamento: dep._id, nombre_departamento: dep.nombre_departamento }
        });
        _bitacoraOperacion('municipios', 'INSERT', id,
            'Alta de municipio: ' + nombre + ' (departamento ' + dep._id + ')');
        return id;
    });
}

function _validarTaller(ubicacion, capacidad) {
    if (_vacio(ubicacion)) _err('La ubicación del taller es obligatoria');
    if (_txt(ubicacion).length < 5) _err('La ubicación del taller debe tener al menos 5 caracteres');
    if (!_entero(capacidad) || capacidad < 0) _err('La capacidad productiva debe ser mayor o igual a 0');
}

function sp_registrar_taller(p_ubicacion, p_capacidad_productiva, p_id_municipio) {
    return conTransaccion(() => {
        _validarTaller(p_ubicacion, p_capacidad_productiva);
        const mun = _municipio(p_id_municipio);
        const doc = { _id: _sig('talleres'), ubicacion: _txt(p_ubicacion),
                      capacidad_productiva: p_capacidad_productiva, municipio: mun };
        _insertar('talleres', doc);
        _bitacoraOperacion('talleres', 'INSERT', doc._id, 'Alta de taller: ' + doc.ubicacion +
            ' | capacidad ' + doc.capacidad_productiva + ' | municipio ' + mun.id_municipio);
        return doc._id;
    });
}

function sp_actualizar_taller(p_id_taller, p_ubicacion, p_capacidad_productiva, p_id_municipio) {
    return conTransaccion(() => {
        if (!_col('talleres').findOne({ _id: p_id_taller })) _err('El taller no existe');
        _validarTaller(p_ubicacion, p_capacidad_productiva);
        const mun = _municipio(p_id_municipio);
        const r = _actualizar('talleres', p_id_taller, { $set: {
            ubicacion: _txt(p_ubicacion), capacidad_productiva: p_capacidad_productiva, municipio: mun } });
        _bitacoraOperacion('talleres', 'UPDATE', p_id_taller,
            'ubicación: ' + r.antes.ubicacion + ' -> ' + r.despues.ubicacion +
            ' | capacidad: ' + r.antes.capacidad_productiva + ' -> ' + r.despues.capacidad_productiva +
            ' | municipio: ' + r.antes.municipio.id_municipio + ' -> ' + mun.id_municipio);
        const resumen = _resumenTaller(r.despues);
        _actualizarVarios('artesanos', { 'taller.id_taller': p_id_taller }, { $set: { taller: resumen } })
            .forEach(x => _propagarArtesano(x.despues._id));
    });
}

function sp_registrar_artesano(p_nombre, p_apellido, p_documento, p_id_municipio_origen, p_id_taller) {
    return conTransaccion(() => {
        if (_vacio(p_nombre) || _vacio(p_apellido)) _err('Nombre y apellido del artesano son obligatorios');
        if (_vacio(p_documento)) _err('El documento del artesano es obligatorio');
        const documento = _txt(p_documento);
        if (!/^[0-9]{6,12}$/.test(documento)) _err('El documento del artesano debe tener entre 6 y 12 dígitos numéricos');
        if (_col('artesanos').findOne({ documento: documento })) _err('Ya existe un artesano con ese documento');
        const origen = _municipio(p_id_municipio_origen, 'El municipio de origen no existe');
        let taller = null;
        if (p_id_taller !== null && p_id_taller !== undefined) {
            taller = _col('talleres').findOne({ _id: p_id_taller });
            if (!taller) _err('El taller no existe');
        }
        const doc = {
            _id: _sig('artesanos'),
            nombre_artesano: _txt(p_nombre),
            apellido_artesano: _txt(p_apellido),
            documento: documento,
            municipio_origen: origen,
            taller: _resumenTaller(taller),
            tecnicas: []
        };
        _insertar('artesanos', doc);
        _bitacoraOperacion('artesanos', 'INSERT', doc._id, 'Alta: ' + _nombreArtesano(doc) + ' | doc ' + documento +
            ' | taller ' + (taller ? taller._id : 'ninguno'));
        _auditarArtesano(doc._id, 'Alta de artesano: ' + _nombreArtesano(doc) + ' (doc ' + documento + ')');
        return doc._id;
    });
}

function sp_actualizar_artesano(p_id_artesano, p_nombre, p_apellido, p_id_municipio_origen, p_id_taller) {
    return conTransaccion(() => {
        if (_vacio(p_nombre) || _vacio(p_apellido)) _err('Nombre y apellido del artesano son obligatorios');
        const origen = _municipio(p_id_municipio_origen, 'El municipio de origen no existe');
        let taller = null;
        if (p_id_taller !== null && p_id_taller !== undefined) {
            taller = _col('talleres').findOne({ _id: p_id_taller });
            if (!taller) _err('El taller no existe');
        }
        const a = _col('artesanos').findOne({ _id: p_id_artesano });
        if (!a) _err('El artesano no existe');

        const nombre = _txt(p_nombre), apellido = _txt(p_apellido);
        const tallerAnterior = a.taller ? a.taller.id_taller : null;
        const tallerNuevo = taller ? taller._id : null;
        let detalle = '';
        if (a.nombre_artesano !== nombre) detalle += 'nombre: ' + a.nombre_artesano + ' -> ' + nombre + '; ';
        if (a.apellido_artesano !== apellido) detalle += 'apellido: ' + a.apellido_artesano + ' -> ' + apellido + '; ';
        if (a.municipio_origen.id_municipio !== origen.id_municipio) {
            detalle += 'municipio: ' + a.municipio_origen.id_municipio + ' -> ' + origen.id_municipio + '; ';
        }
        if (tallerAnterior !== tallerNuevo) {
            detalle += 'taller: ' + (tallerAnterior === null ? 'ninguno' : tallerAnterior) + ' -> ' +
                       (tallerNuevo === null ? 'ninguno' : tallerNuevo) + '; ';
        }
        if (detalle === '') return;

        _actualizar('artesanos', p_id_artesano, { $set: {
            nombre_artesano: nombre, apellido_artesano: apellido,
            municipio_origen: origen, taller: _resumenTaller(taller) } });
        _bitacoraOperacion('artesanos', 'UPDATE', p_id_artesano, detalle);
        _auditarArtesano(p_id_artesano, 'Actualización: ' + detalle);
        _propagarArtesano(p_id_artesano);
    });
}

function sp_registrar_tecnica(p_nombre, p_descripcion) {
    return conTransaccion(() => {
        if (_vacio(p_nombre)) _err('El nombre de la técnica es obligatorio');
        const nombre = _txt(p_nombre);
        if (nombre.length < 3) _err('El nombre de la técnica debe tener al menos 3 caracteres');
        if (_col('tecnicas').findOne({ nombre_tecnica: nombre })) _err('La técnica ya existe');
        const id = _insertar('tecnicas', { _id: _sig('tecnicas'), nombre_tecnica: nombre, descripcion: _nulo(p_descripcion) });
        _bitacoraOperacion('tecnicas', 'INSERT', id, 'Alta de técnica: ' + nombre);
        return id;
    });
}

function sp_asignar_tecnica_artesano(p_id_artesano, p_id_tecnica) {
    return conTransaccion(() => {
        const a = _col('artesanos').findOne({ _id: p_id_artesano });
        if (!a) _err('El artesano no existe');
        const t = _col('tecnicas').findOne({ _id: p_id_tecnica });
        if (!t) _err('La técnica no existe');
        if (a.tecnicas.some(x => x.id_tecnica === p_id_tecnica)) _err('El artesano ya tiene asignada esa técnica');
        _actualizar('artesanos', p_id_artesano,
            { $push: { tecnicas: { id_tecnica: t._id, nombre_tecnica: t.nombre_tecnica } } });
        _bitacoraOperacion('artesanos.tecnicas', 'INSERT', p_id_artesano + '-' + p_id_tecnica,
            'Técnica ' + p_id_tecnica + ' asignada al artesano ' + p_id_artesano);
        _auditarArtesano(p_id_artesano, 'Técnica asignada: ' + p_id_tecnica);
    });
}

function sp_quitar_tecnica_artesano(p_id_artesano, p_id_tecnica) {
    return conTransaccion(() => {
        const a = _col('artesanos').findOne({ _id: p_id_artesano, 'tecnicas.id_tecnica': p_id_tecnica });
        if (!a) _err('El artesano no tiene asignada esa técnica');
        if (a.tecnicas.length === 1 &&
            _col('ferias').findOne({ 'participantes.id_artesano': p_id_artesano, fecha_fin: { $gte: _hoy() } })) {
            _err('No se puede retirar la única técnica de un artesano inscrito en una feria vigente');
        }
        _actualizar('artesanos', p_id_artesano, { $pull: { tecnicas: { id_tecnica: p_id_tecnica } } });
        _bitacoraOperacion('artesanos.tecnicas', 'DELETE', p_id_artesano + '-' + p_id_tecnica,
            'Técnica ' + p_id_tecnica + ' retirada del artesano ' + p_id_artesano);
        _auditarArtesano(p_id_artesano, 'Técnica retirada: ' + p_id_tecnica);
    });
}

function sp_registrar_feria(p_nombre, p_fecha_inicio, p_fecha_fin) {
    return conTransaccion(() => {
        if (_vacio(p_nombre)) _err('El nombre de la feria es obligatorio');
        if (!p_fecha_inicio || !p_fecha_fin) _err('Fechas de la feria inválidas (fin debe ser >= inicio)');
        const nombre = _txt(p_nombre), inicio = _fecha(p_fecha_inicio), fin = _fecha(p_fecha_fin);
        if (fin < inicio) _err('Fechas de la feria inválidas (fin debe ser >= inicio)');
        if ((fin - inicio) / 86400000 > 90) _err('Una feria no puede durar más de 90 días');
        if (_col('ferias').findOne({ nombre_feria: nombre, fecha_inicio: inicio })) {
            _err('Ya existe esa feria en esa fecha de inicio');
        }
        const id = _insertar('ferias', { _id: _sig('ferias'), nombre_feria: nombre,
                                         fecha_inicio: inicio, fecha_fin: fin, participantes: [] });
        _bitacoraOperacion('ferias', 'INSERT', id, 'Alta de feria: ' + nombre + ' del ' + _iso(inicio) + ' al ' + _iso(fin));
        return id;
    });
}

function sp_inscribir_artesano_feria(p_id_feria, p_id_artesano) {
    return conTransaccion(() => {
        const f = _col('ferias').findOne({ _id: p_id_feria });
        if (!f) _err('La feria no existe');
        if (f.fecha_fin < _hoy()) _err('La feria ya terminó; no admite inscripciones');
        const a = _col('artesanos').findOne({ _id: p_id_artesano });
        if (!a) _err('El artesano no existe');
        if (f.participantes.some(x => x.id_artesano === p_id_artesano)) _err('El artesano ya está inscrito en esa feria');
        if (a.tecnicas.length === 0) {
            _err('El artesano debe tener al menos una técnica registrada para participar en una feria');
        }
        _actualizar('ferias', p_id_feria, { $push: { participantes: {
            id_artesano: a._id, artesano: _nombreArtesano(a), fecha_inscripcion: new Date() } } });
        _bitacoraOperacion('ferias.participantes', 'INSERT', p_id_feria + '-' + p_id_artesano,
            'Artesano ' + p_id_artesano + ' inscrito en la feria ' + p_id_feria);
    });
}

function sp_retirar_artesano_feria(p_id_feria, p_id_artesano) {
    return conTransaccion(() => {
        const f = _col('ferias').findOne({ _id: p_id_feria, 'participantes.id_artesano': p_id_artesano });
        if (!f) _err('El artesano no está inscrito en esa feria');
        if (f.fecha_inicio <= _hoy()) _err('No se puede retirar a un artesano de una feria que ya inició');
        _actualizar('ferias', p_id_feria, { $pull: { participantes: { id_artesano: p_id_artesano } } });
        _bitacoraOperacion('ferias.participantes', 'DELETE', p_id_feria + '-' + p_id_artesano,
            'Artesano ' + p_id_artesano + ' retirado de la feria ' + p_id_feria);
    });
}

function sp_registrar_categoria(p_nombre, p_descripcion) {
    return conTransaccion(() => {
        if (_vacio(p_nombre)) _err('El nombre de la categoría es obligatorio');
        const nombre = _txt(p_nombre);
        if (nombre.length < 3) _err('El nombre de la categoría debe tener al menos 3 caracteres');
        if (_col('categorias').findOne({ nombre_categoria: nombre })) _err('La categoría ya existe');
        const id = _insertar('categorias', { _id: _sig('categorias'), nombre_categoria: nombre,
                                             descripcion_categoria: _nulo(p_descripcion) });
        _bitacoraOperacion('categorias', 'INSERT', id, 'Alta de categoría: ' + nombre);
        return id;
    });
}

function sp_registrar_materia_prima(p_nombre, p_tipo_fibra, p_descripcion) {
    return conTransaccion(() => {
        if (_vacio(p_nombre)) _err('El nombre de la materia prima es obligatorio');
        const nombre = _txt(p_nombre);
        if (nombre.length < 3) _err('El nombre de la materia prima debe tener al menos 3 caracteres');
        if (_col('materias_primas').findOne({ nombre_material: nombre })) _err('La materia prima ya existe');
        const tipo = _nulo(p_tipo_fibra);
        const id = _insertar('materias_primas', { _id: _sig('materias_primas'), nombre_material: nombre,
                                                  tipo_fibra: tipo, descripcion: _nulo(p_descripcion) });
        _bitacoraOperacion('materias_primas', 'INSERT', id,
            'Alta de materia prima: ' + nombre + ' (' + (tipo || 'sin tipo') + ')');
        return id;
    });
}

function _registrarMovimiento(idProducto, tipo, cantidad, observacion) {
    if (!_entero(cantidad)) _err('La cantidad del movimiento es obligatoria');
    if ((tipo === 'Entrada' || tipo === 'Salida') && cantidad <= 0) _err('Entradas y salidas deben tener cantidad mayor que 0');
    if (tipo === 'Ajuste' && cantidad === 0) _err('Un ajuste no puede tener cantidad 0');
    if (tipo === 'Ajuste' && _vacio(observacion)) _err('Todo ajuste debe indicar el motivo');
    const doc = { _id: _sig('movimientos_inventario'), id_producto: idProducto, tipo_movimiento: tipo,
                  cantidad: cantidad, fecha_movimiento: new Date(), observacion: _nulo(observacion) };
    _insertar('movimientos_inventario', doc);
    _bitacoraOperacion('movimientos_inventario', 'INSERT', doc._id, tipo + ' de ' + cantidad +
        ' und. del producto ' + idProducto + (doc.observacion ? ' | ' + doc.observacion : ''));
    return doc._id;
}

function _alertaStock(p) {
    _insertar('alertas_stock', {
        _id: _sig('alertas_stock'), id_producto: p._id, stock_actual: p.stock_actual, stock_minimo: p.stock_minimo,
        tipo_alerta: p.stock_actual === 0 ? 'Agotado' : 'Stock bajo', fecha_alerta: new Date(), atendida: false
    });
}

function _trasActualizarProducto(r) {
    if (!r) return r;
    const a = r.antes, d = r.despues;
    const id = (x, campo) => (x && x[campo] !== undefined ? x[campo] : null);
    const partes = [];
    if (a.nombre_producto !== d.nombre_producto) partes.push('nombre: ' + a.nombre_producto + ' -> ' + d.nombre_producto);
    if (a.stock_actual !== d.stock_actual) partes.push('stock: ' + a.stock_actual + ' -> ' + d.stock_actual);
    if (a.stock_minimo !== d.stock_minimo) partes.push('stock mínimo: ' + a.stock_minimo + ' -> ' + d.stock_minimo);
    if (a.estado_producto !== d.estado_producto) partes.push('estado: ' + a.estado_producto + ' -> ' + d.estado_producto);
    const c0 = id(a.categoria, 'id_categoria'), c1 = id(d.categoria, 'id_categoria');
    if (c0 !== c1) partes.push('categoría: ' + (c0 === null ? 'ninguna' : c0) + ' -> ' + (c1 === null ? 'ninguna' : c1));
    const a0 = id(a.artesano, 'id_artesano'), a1 = id(d.artesano, 'id_artesano');
    if (a0 !== a1) partes.push('artesano: ' + (a0 === null ? 'ninguno' : a0) + ' -> ' + (a1 === null ? 'ninguno' : a1));
    const t0 = id(a.tecnica, 'id_tecnica'), t1 = id(d.tecnica, 'id_tecnica');
    if (t0 !== t1) partes.push('técnica: ' + (t0 === null ? 'ninguna' : t0) + ' -> ' + (t1 === null ? 'ninguna' : t1));
    const precioCambio = _num(a.precio_cop) !== _num(d.precio_cop);
    if (precioCambio) partes.push('precio: ' + a.precio_cop + ' -> ' + d.precio_cop);
    if (partes.length) _bitacoraOperacion('productos', 'UPDATE', d._id, partes.join(' | '));

    if (precioCambio) {
        _col('auditoria_precios').insertOne({
            _id: _sig('auditoria_precios'), id_producto: d._id, precio_anterior_cop: a.precio_cop,
            precio_nuevo_cop: d.precio_cop, fecha_cambio: new Date(), usuario_db: _usuario()
        });
    }
    if (d.stock_actual <= d.stock_minimo &&
        (a.stock_actual > a.stock_minimo || (d.stock_actual === 0 && a.stock_actual > 0))) {
        _alertaStock(d);
    }
    return r;
}
function _actualizarProducto(id, cambio, opciones) { return _trasActualizarProducto(_actualizar('productos', id, cambio, opciones)); }
function _actualizarProductoSi(id, condicion, cambio) { return _trasActualizarProducto(_actualizarSi('productos', id, condicion, cambio)); }

function sp_registrar_producto_completo(p_nombre, p_precio, p_stock, p_stock_min, p_id_categoria, p_bodega) {
    return conTransaccion(() => {
        if (_vacio(p_nombre)) _err('El nombre del producto es obligatorio');
        if (p_precio === null || p_precio === undefined || Number(p_precio) < 0) _err('El precio debe ser mayor o igual a 0');
        if (Number(p_precio) <= 0) _err('Un producto nuevo debe tener un precio mayor que 0');
        if (!_entero(p_stock) || p_stock < 0 || !_entero(p_stock_min) || p_stock_min < 0) {
            _err('Stock y stock mínimo deben ser mayores o iguales a 0');
        }
        const cat = _col('categorias').findOne({ _id: p_id_categoria });
        if (!cat) _err('La categoría no existe');
        if (_vacio(p_bodega)) _err('La ubicación en bodega es obligatoria');
        const doc = {
            _id: _sig('productos'),
            nombre_producto: _txt(p_nombre),
            precio_cop: _dec(p_precio),
            stock_actual: p_stock,
            stock_minimo: p_stock_min,
            estado_producto: 'Activo',
            categoria: { id_categoria: cat._id, nombre_categoria: cat.nombre_categoria },
            artesano: null,
            tecnica: null,
            materias_primas: [],
            atributos: [],
            inventario: { ubicacion_bodega: _txt(p_bodega), ultima_actualizacion: new Date() }
        };
        _insertar('productos', doc);
        _bitacoraOperacion('productos', 'INSERT', doc._id, 'Alta: ' + doc.nombre_producto + ' | precio ' +
            doc.precio_cop + ' | stock ' + doc.stock_actual + ' | mínimo ' + doc.stock_minimo);
        _bitacoraOperacion('productos.inventario', 'INSERT', doc._id,
            'Producto ' + doc._id + ' ubicado en ' + doc.inventario.ubicacion_bodega);
        if (doc.stock_actual <= doc.stock_minimo) _alertaStock(doc);
        if (p_stock > 0) _registrarMovimiento(doc._id, 'Entrada', p_stock, 'Stock inicial al registrar el producto');
        return doc._id;
    });
}

function sp_actualizar_producto(p_id_producto, p_nombre, p_stock_min, p_id_categoria) {
    return conTransaccion(() => {
        if (!_col('productos').findOne({ _id: p_id_producto })) _err('El producto no existe');
        if (_vacio(p_nombre)) _err('El nombre del producto es obligatorio');
        if (!_entero(p_stock_min) || p_stock_min < 0) _err('El stock mínimo debe ser mayor o igual a 0');
        const cat = _col('categorias').findOne({ _id: p_id_categoria });
        if (!cat) _err('La categoría no existe');
        _actualizarProducto(p_id_producto, { $set: {
            nombre_producto: _txt(p_nombre), stock_minimo: p_stock_min,
            categoria: { id_categoria: cat._id, nombre_categoria: cat.nombre_categoria } } });
    });
}

function sp_cambiar_precio_producto(p_id_producto, p_nuevo_precio) {
    return conTransaccion(() => {
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        if (p_nuevo_precio === null || p_nuevo_precio === undefined || Number(p_nuevo_precio) < 0) {
            _err('El precio debe ser mayor o igual a 0');
        }
        const anterior = _num(p.precio_cop), nuevo = Number(p_nuevo_precio);
        if (anterior > 0 && nuevo !== anterior && Math.abs(nuevo - anterior) / anterior > 0.5) {
            _err('La variación de precio no puede superar el 50% en un solo cambio');
        }
        _actualizarProducto(p_id_producto, { $set: { precio_cop: _dec(nuevo) } });
    });
}

function sp_cambiar_estado_producto(p_id_producto, p_estado) {
    return conTransaccion(() => {
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        if (p_estado !== 'Activo' && p_estado !== 'Inactivo') _err('Estado inválido: use Activo o Inactivo');
        if (p_estado === 'Activo' && !p.categoria) _err('Un producto activo debe tener categoría');
        _actualizarProducto(p_id_producto, { $set: { estado_producto: p_estado } });
        if (p_estado === 'Inactivo') {
            _actualizarVarios('clientes', { 'carrito.items.id_producto': p_id_producto },
                { $pull: { 'carrito.items': { id_producto: p_id_producto } } });
        }
    });
}

function _validarProporcion(producto, idMateria, proporcion) {
    if (proporcion === null) return;
    if (!/^[0-9]{1,3}%$/.test(proporcion) || parseInt(proporcion, 10) < 1 || parseInt(proporcion, 10) > 100) {
        _err('La proporción de uso debe tener el formato N% con N entre 1 y 100');
    }
    const suma = producto.materias_primas
        .filter(m => m.id_materia !== idMateria && m.proporcion_uso)
        .reduce((s, m) => s + parseInt(m.proporcion_uso, 10), 0);
    if (suma + parseInt(proporcion, 10) > 100) _err('La suma de proporciones de materia prima del producto supera el 100%');
}

function sp_asignar_materia_prima_producto(p_id_producto, p_id_materia, p_proporcion_uso) {
    return conTransaccion(() => {
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        const m = _col('materias_primas').findOne({ _id: p_id_materia });
        if (!m) _err('La materia prima no existe');
        const proporcion = _nulo(p_proporcion_uso === null || p_proporcion_uso === undefined
            ? null : String(p_proporcion_uso).replace(/ /g, ''));
        _validarProporcion(p, p_id_materia, proporcion);
        const existente = p.materias_primas.find(x => x.id_materia === p_id_materia);
        const clave = p_id_producto + '-' + p_id_materia;
        if (existente) {
            _actualizarProducto(p_id_producto, { $set: { 'materias_primas.$[m].proporcion_uso': proporcion } },
                { arrayFilters: [{ 'm.id_materia': p_id_materia }] });
            _bitacoraOperacion('productos.materias_primas', 'UPDATE', clave,
                'proporción: ' + (existente.proporcion_uso || 'sin proporción') + ' -> ' + (proporcion || 'sin proporción'));
        } else {
            _actualizarProducto(p_id_producto, { $push: { materias_primas: {
                id_materia: m._id, nombre_material: m.nombre_material, tipo_fibra: m.tipo_fibra, proporcion_uso: proporcion } } });
            _bitacoraOperacion('productos.materias_primas', 'INSERT', clave, 'Materia ' + p_id_materia +
                ' asignada al producto ' + p_id_producto + ' (' + (proporcion || 'sin proporción') + ')');
        }
    });
}

function sp_quitar_materia_prima_producto(p_id_producto, p_id_materia) {
    return conTransaccion(() => {
        const p = _col('productos').findOne({ _id: p_id_producto, 'materias_primas.id_materia': p_id_materia });
        if (!p) _err('El producto no usa esa materia prima');
        if (p.materias_primas.length === 1 && p.estado_producto === 'Activo') {
            _err('Un producto activo debe conservar al menos una materia prima');
        }
        _actualizarProducto(p_id_producto, { $pull: { materias_primas: { id_materia: p_id_materia } } });
        _bitacoraOperacion('productos.materias_primas', 'DELETE', p_id_producto + '-' + p_id_materia,
            'Materia ' + p_id_materia + ' retirada del producto ' + p_id_producto);
    });
}

function sp_definir_atributo_producto(p_id_producto, p_nombre_atributo, p_valor_atributo) {
    return conTransaccion(() => {
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        if (_vacio(p_nombre_atributo) || _vacio(p_valor_atributo)) _err('Nombre y valor del atributo son obligatorios');
        const nombre = _txt(p_nombre_atributo).toLowerCase(), valor = _txt(p_valor_atributo);
        if (!/^[a-z][a-z0-9_]*$/.test(nombre)) _err('El nombre del atributo solo admite minúsculas, números y guion bajo');
        const existente = p.atributos.find(x => x.nombre === nombre);
        if (existente) {
            _actualizarProducto(p_id_producto, { $set: { 'atributos.$[a].valor': valor } },
                { arrayFilters: [{ 'a.nombre': nombre }] });
            _bitacoraOperacion('productos.atributos', 'UPDATE', p_id_producto + '-' + nombre,
                'Producto ' + p_id_producto + ': ' + nombre + ' = ' + existente.valor + ' -> ' + valor);
        } else {
            _actualizarProducto(p_id_producto, { $push: { atributos: { nombre: nombre, valor: valor } } });
            _bitacoraOperacion('productos.atributos', 'INSERT', p_id_producto + '-' + nombre,
                'Producto ' + p_id_producto + ': ' + nombre + ' = ' + valor);
        }
    });
}

function sp_eliminar_atributo_producto(p_id_producto, p_nombre_atributo) {
    return conTransaccion(() => {
        const nombre = (_txt(p_nombre_atributo) || '').toLowerCase();
        const p = _col('productos').findOne({ _id: p_id_producto, 'atributos.nombre': nombre });
        if (!p) _err('El producto no tiene ese atributo');
        if (p.atributos.length === 1 && p.estado_producto === 'Activo') {
            _err('Un producto activo debe conservar al menos un atributo en su ficha');
        }
        const valor = p.atributos.find(x => x.nombre === nombre).valor;
        _actualizarProducto(p_id_producto, { $pull: { atributos: { nombre: nombre } } });
        _bitacoraOperacion('productos.atributos', 'DELETE', p_id_producto + '-' + nombre,
            'Producto ' + p_id_producto + ': eliminado ' + nombre + ' = ' + valor);
    });
}

function sp_actualizar_ubicacion_bodega(p_id_producto, p_ubicacion) {
    return conTransaccion(() => {
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        if (_vacio(p_ubicacion)) _err('La ubicación en bodega es obligatoria');
        const nueva = _txt(p_ubicacion);
        _actualizarProducto(p_id_producto, { $set: {
            'inventario.ubicacion_bodega': nueva, 'inventario.ultima_actualizacion': new Date() } });
        if (p.inventario.ubicacion_bodega !== nueva) {
            _bitacoraOperacion('productos.inventario', 'UPDATE', p_id_producto,
                'Producto ' + p_id_producto + ': ' + p.inventario.ubicacion_bodega + ' -> ' + nueva);
        }
    });
}

function sp_registrar_entrada_inventario(p_id_producto, p_cantidad, p_observacion) {
    return conTransaccion(() => {
        if (!_entero(p_cantidad) || p_cantidad <= 0) _err('La cantidad de entrada debe ser mayor que 0');
        if (!_col('productos').findOne({ _id: p_id_producto })) _err('El producto no existe');
        _actualizarProducto(p_id_producto, {
            $inc: { stock_actual: p_cantidad }, $set: { 'inventario.ultima_actualizacion': new Date() } });
        _registrarMovimiento(p_id_producto, 'Entrada', p_cantidad, _nulo(p_observacion) || 'Entrada desde taller');
    });
}

function sp_registrar_ajuste_inventario(p_id_producto, p_cantidad, p_observacion) {
    return conTransaccion(() => {
        if (!_entero(p_cantidad) || p_cantidad === 0) _err('La cantidad del ajuste no puede ser 0');
        if (_vacio(p_observacion)) _err('Todo ajuste debe indicar el motivo');
        if (!_col('productos').findOne({ _id: p_id_producto })) _err('El producto no existe');
        const r = _actualizarProductoSi(p_id_producto, { stock_actual: { $gte: -p_cantidad } }, {
            $inc: { stock_actual: p_cantidad }, $set: { 'inventario.ultima_actualizacion': new Date() } });
        if (!r) _err('El ajuste dejaría el stock en negativo');
        _registrarMovimiento(p_id_producto, 'Ajuste', p_cantidad, p_observacion);
    });
}

function _validarCliente(nombre, correo, telefono) {
    if (_vacio(nombre)) _err('El nombre del cliente es obligatorio');
    if (_vacio(correo) || !/^.+@.+\..+$/.test(_txt(correo).toLowerCase())) _err('El correo del cliente no es válido');
    if (!/^[^@\s]+@[^@\s]+\.[a-z]{2,}$/.test(_txt(correo).toLowerCase())) _err('El correo del cliente no tiene un formato válido');
    if (telefono !== null && !/^\+?[0-9]{7,15}$/.test(telefono)) _err('El teléfono debe tener entre 7 y 15 dígitos');
}
function _telefono(t) { return _nulo(t === null || t === undefined ? null : String(t).replace(/ /g, '')); }

function sp_registrar_cliente(p_nombre, p_correo, p_telefono) {
    return conTransaccion(() => {
        const telefono = _telefono(p_telefono);
        _validarCliente(p_nombre, p_correo, telefono);
        const correo = _txt(p_correo).toLowerCase();
        if (_col('clientes').findOne({ correo: correo })) _err('Ya existe un cliente con ese correo');
        const doc = {
            _id: _sig('clientes'), nombre_cliente: _txt(p_nombre), correo: correo, telefono: telefono,
            direcciones: [], carrito: { fecha_creacion: new Date(), items: [] }
        };
        _insertar('clientes', doc);
        _bitacoraOperacion('clientes', 'INSERT', doc._id, 'Alta de cliente: ' + doc.nombre_cliente + ' <' + correo + '>');
        _bitacoraOperacion('clientes.carrito', 'INSERT', doc._id, 'Carrito creado para el cliente ' + doc._id);
        return doc._id;
    });
}

function sp_actualizar_cliente(p_id_cliente, p_nombre, p_correo, p_telefono) {
    return conTransaccion(() => {
        if (!_col('clientes').findOne({ _id: p_id_cliente })) _err('El cliente no existe');
        const telefono = _telefono(p_telefono);
        _validarCliente(p_nombre, p_correo, telefono);
        const correo = _txt(p_correo).toLowerCase();
        if (_col('clientes').findOne({ correo: correo, _id: { $ne: p_id_cliente } })) _err('Ese correo ya pertenece a otro cliente');
        const r = _actualizar('clientes', p_id_cliente, { $set: { nombre_cliente: _txt(p_nombre), correo: correo, telefono: telefono } });
        _bitacoraOperacion('clientes', 'UPDATE', p_id_cliente,
            'nombre: ' + r.antes.nombre_cliente + ' -> ' + r.despues.nombre_cliente +
            ' | correo: ' + r.antes.correo + ' -> ' + r.despues.correo +
            ' | teléfono: ' + (r.antes.telefono || 'ninguno') + ' -> ' + (r.despues.telefono || 'ninguno'));
        if (r.antes.nombre_cliente !== r.despues.nombre_cliente) {
            _actualizarVarios('pedidos', { 'cliente.id_cliente': p_id_cliente },
                { $set: { 'cliente.nombre_cliente': r.despues.nombre_cliente } });
        }
    });
}

function sp_registrar_direccion_envio(p_id_cliente, p_direccion_exacta, p_id_municipio) {
    return conTransaccion(() => {
        const c = _col('clientes').findOne({ _id: p_id_cliente });
        if (!c) _err('El cliente no existe');
        if (_vacio(p_direccion_exacta)) _err('La dirección es obligatoria');
        const direccion = _txt(p_direccion_exacta);
        if (direccion.length < 5) _err('La dirección debe tener al menos 5 caracteres');
        if (c.direcciones.length >= 5) _err('Un cliente no puede tener más de 5 direcciones de envío');
        const mun = _municipio(p_id_municipio);
        const id = _sig('direcciones');
        _actualizar('clientes', p_id_cliente, { $push: { direcciones: {
            id_direccion: id, direccion_exacta: direccion, municipio: mun } } });
        _bitacoraOperacion('clientes.direcciones', 'INSERT', id,
            'Cliente ' + p_id_cliente + ': ' + direccion + ' (municipio ' + mun.id_municipio + ')');
        return id;
    });
}

function sp_agregar_item_carrito(p_id_cliente, p_id_producto, p_cantidad) {
    return conTransaccion(() => {
        if (!_entero(p_cantidad) || p_cantidad <= 0) _err('La cantidad debe ser mayor que 0');
        const c = _col('clientes').findOne({ _id: p_id_cliente });
        if (!c) _err('El cliente no existe');
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        if (p.estado_producto !== 'Activo') _err('El producto no está disponible para la venta');
        const item = c.carrito.items.find(x => x.id_producto === p_id_producto);
        const enCarrito = item ? item.cantidad_solicitada : 0;
        if (enCarrito + p_cantidad > p.stock_actual) _err('Stock insuficiente para la cantidad solicitada');
        if (item) {
            _actualizar('clientes', p_id_cliente, { $inc: { 'carrito.items.$[i].cantidad_solicitada': p_cantidad } },
                { arrayFilters: [{ 'i.id_producto': p_id_producto }] });
            _bitacoraOperacion('clientes.carrito', 'UPDATE', p_id_cliente + '-' + p_id_producto, 'Carrito ' + p_id_cliente +
                ': producto ' + p_id_producto + ' cantidad ' + enCarrito + ' -> ' + (enCarrito + p_cantidad));
        } else {
            _actualizar('clientes', p_id_cliente, { $push: { 'carrito.items': {
                id_producto: p_id_producto, cantidad_solicitada: p_cantidad } } });
            _bitacoraOperacion('clientes.carrito', 'INSERT', p_id_cliente + '-' + p_id_producto,
                'Carrito ' + p_id_cliente + ': producto ' + p_id_producto + ' x' + p_cantidad);
        }
    });
}

function sp_actualizar_item_carrito(p_id_cliente, p_id_producto, p_cantidad) {
    return conTransaccion(() => {
        const c = _col('clientes').findOne({ _id: p_id_cliente, 'carrito.items.id_producto': p_id_producto });
        if (!c) _err('El producto no está en el carrito del cliente');
        if (!_entero(p_cantidad) || p_cantidad < 0) _err('La cantidad no puede ser negativa');
        const anterior = c.carrito.items.find(x => x.id_producto === p_id_producto).cantidad_solicitada;
        const clave = p_id_cliente + '-' + p_id_producto;
        if (p_cantidad === 0) {
            _actualizar('clientes', p_id_cliente, { $pull: { 'carrito.items': { id_producto: p_id_producto } } });
            _bitacoraOperacion('clientes.carrito', 'DELETE', clave,
                'Carrito ' + p_id_cliente + ': retirado producto ' + p_id_producto + ' x' + anterior);
        } else {
            const p = _col('productos').findOne({ _id: p_id_producto });
            if (p_cantidad > p.stock_actual) _err('Stock insuficiente para la cantidad solicitada');
            _actualizar('clientes', p_id_cliente, { $set: { 'carrito.items.$[i].cantidad_solicitada': p_cantidad } },
                { arrayFilters: [{ 'i.id_producto': p_id_producto }] });
            _bitacoraOperacion('clientes.carrito', 'UPDATE', clave, 'Carrito ' + p_id_cliente +
                ': producto ' + p_id_producto + ' cantidad ' + anterior + ' -> ' + p_cantidad);
        }
    });
}

function sp_quitar_item_carrito(p_id_cliente, p_id_producto) {
    return sp_actualizar_item_carrito(p_id_cliente, p_id_producto, 0);
}

function sp_vaciar_carrito(p_id_cliente) {
    return conTransaccion(() => {
        const c = _col('clientes').findOne({ _id: p_id_cliente });
        if (!c) _err('El cliente no existe');
        if (c.carrito.items.length === 0) return;
        _actualizar('clientes', p_id_cliente, { $set: { 'carrito.items': [] } });
        c.carrito.items.forEach(i => _bitacoraOperacion('clientes.carrito', 'DELETE', p_id_cliente + '-' + i.id_producto,
            'Carrito ' + p_id_cliente + ': retirado producto ' + i.id_producto + ' x' + i.cantidad_solicitada));
    });
}

var ESTADOS_BASE = ['Pendiente', 'Enviado', 'Entregado', 'Cancelado'];

function sp_registrar_estado_pedido(p_nombre) {
    return conTransaccion(() => {
        if (_vacio(p_nombre)) _err('El nombre del estado es obligatorio');
        const nombre = _txt(p_nombre);
        if (/[0-9]/.test(nombre)) _err('Nombre de estado inválido: no puede estar vacío ni contener números');
        if (_col('estados_pedido').findOne({ nombre_estado: nombre })) _err('El estado de pedido ya existe');
        const id = _insertar('estados_pedido', { _id: _sig('estados_pedido'), nombre_estado: nombre });
        _bitacoraOperacion('estados_pedido', 'INSERT', id, 'Alta de estado: ' + nombre);
        return id;
    });
}

function sp_registrar_metodo_pago(p_tipo_pago, p_pasarela) {
    return conTransaccion(() => {
        if (_vacio(p_tipo_pago) || _vacio(p_pasarela)) _err('Tipo de pago y pasarela son obligatorios');
        const tipo = _txt(p_tipo_pago), pasarela = _txt(p_pasarela);
        if (_col('metodos_pago').findOne({ tipo_pago: tipo, pasarela: pasarela })) _err('El método de pago ya existe');
        const id = _insertar('metodos_pago', { _id: _sig('metodos_pago'), tipo_pago: tipo, pasarela: pasarela });
        _bitacoraOperacion('metodos_pago', 'INSERT', id, 'Alta de método de pago: ' + tipo + ' / ' + pasarela);
        return id;
    });
}

function _totalPedido(pedido) {
    return pedido.detalle.reduce((s, d) => s + d.cantidad * _num(d.precio_unitario_cop), 0);
}
function _pagadoPedido(pedido) {
    return pedido.pagos.filter(t => t.estado_transaccion === 'Aprobado').reduce((s, t) => s + _num(t.valor_pagado), 0);
}

function _crearPedido(cliente, idDireccion) {
    if (!_col('estados_pedido').findOne({ nombre_estado: 'Pendiente' })) _err('No está configurado el estado Pendiente');
    const dir = cliente.direcciones.find(d => d.id_direccion === idDireccion);
    const ahora = new Date();
    const doc = {
        _id: _sig('pedidos'),
        fecha_pedido: ahora,
        estado: 'Pendiente',
        cliente: { id_cliente: cliente._id, nombre_cliente: cliente.nombre_cliente },
        direccion_envio: {
            id_direccion: dir.id_direccion, direccion_exacta: dir.direccion_exacta,
            id_municipio: dir.municipio.id_municipio, nombre_municipio: dir.municipio.nombre_municipio,
            id_departamento: dir.municipio.id_departamento, nombre_departamento: dir.municipio.nombre_departamento
        },
        detalle: [],
        pagos: [],
        historial_estados: [{ estado: 'Pendiente', fecha: ahora }]
    };
    _insertar('pedidos', doc);
    _bitacoraOperacion('pedidos', 'INSERT', doc._id, 'Pedido creado con dirección ' + idDireccion);
    return doc._id;
}

function _lineaDetalle(p, cantidad) {
    return {
        id_detalle: _sig('detalle_pedido'),
        id_producto: p._id,
        nombre_producto: p.nombre_producto,
        id_categoria: p.categoria ? p.categoria.id_categoria : null,
        nombre_categoria: p.categoria ? p.categoria.nombre_categoria : null,
        id_artesano: p.artesano ? p.artesano.id_artesano : null,
        artesano: p.artesano ? p.artesano.nombre_completo : null,
        id_tecnica: p.tecnica ? p.tecnica.id_tecnica : null,
        tecnica: p.tecnica ? p.tecnica.nombre_tecnica : null,
        cantidad: cantidad,
        precio_unitario_cop: p.precio_cop
    };
}

function _descontarStock(idProducto, cantidad, idPedido) {
    const r = _actualizarProductoSi(idProducto, { stock_actual: { $gte: cantidad }, estado_producto: 'Activo' },
                                    { $inc: { stock_actual: -cantidad } });
    if (!r) _err('Stock insuficiente para confirmar la venta');
    _registrarMovimiento(idProducto, 'Salida', cantidad, 'Venta - pedido #' + idPedido);
}

function _agregarPago(idPedido, idMetodo, estado, valor) {
    if (['Aprobado', 'Rechazado', 'Pendiente'].indexOf(estado) < 0) {
        _err('Una transacción nueva solo puede ser Aprobado, Rechazado o Pendiente');
    }
    if (valor === null || valor === undefined || Number(valor) <= 0) _err('El valor pagado debe ser mayor que 0');
    const pedido = _col('pedidos').findOne({ _id: idPedido });
    if (pedido.estado === 'Cancelado') _err('No se pueden registrar pagos de un pedido cancelado');
    const metodo = _col('metodos_pago').findOne({ _id: idMetodo });
    if (!metodo) _err('El método de pago no existe');
    if (estado === 'Aprobado' && _pagadoPedido(pedido) + Number(valor) > _totalPedido(pedido) + 0.001) {
        _err('El pago aprobado supera el saldo pendiente del pedido');
    }
    const pago = {
        id_transaccion: _sig('transacciones'),
        metodo: { id_metodo: metodo._id, tipo_pago: metodo.tipo_pago, pasarela: metodo.pasarela },
        estado_transaccion: estado,
        valor_pagado: _dec(valor),
        fecha_pago: new Date()
    };
    _actualizar('pedidos', idPedido, { $push: { pagos: pago } });
    _bitacoraOperacion('pedidos.pagos', 'INSERT', pago.id_transaccion, 'Pedido ' + idPedido + ': pago ' + estado +
        ' por $' + pago.valor_pagado + ' con método ' + idMetodo);
    return pago.id_transaccion;
}

function sp_crear_cabecera_pedido(p_id_direccion) {
    return conTransaccion(() => {
        const c = _col('clientes').findOne({ 'direcciones.id_direccion': p_id_direccion });
        if (!c) _err('La dirección de envío no existe');
        return _crearPedido(c, p_id_direccion);
    });
}

function sp_agregar_item_artesanal(p_id_pedido, p_id_producto, p_cantidad) {
    return conTransaccion(() => {
        if (!_entero(p_cantidad) || p_cantidad <= 0) _err('La cantidad debe ser mayor que 0');
        const pedido = _col('pedidos').findOne({ _id: p_id_pedido });
        if (!pedido) _err('El pedido no existe');
        if (pedido.estado !== 'Pendiente') _err('Solo se pueden agregar productos a pedidos Pendientes');
        const p = _col('productos').findOne({ _id: p_id_producto });
        if (!p) _err('El producto no existe');
        if (p.estado_producto !== 'Activo') _err('El producto no está disponible para la venta');
        if (p.stock_actual < p_cantidad) _err('Stock insuficiente para confirmar la venta');

        const existente = pedido.detalle.find(d => d.id_producto === p_id_producto);
        if (existente) {
            _actualizar('pedidos', p_id_pedido, { $inc: { 'detalle.$[d].cantidad': p_cantidad } },
                { arrayFilters: [{ 'd.id_producto': p_id_producto }] });
            _bitacoraOperacion('pedidos.detalle', 'UPDATE', existente.id_detalle, 'Pedido ' + p_id_pedido + ': producto ' +
                p_id_producto + ' cantidad ' + existente.cantidad + ' -> ' + (existente.cantidad + p_cantidad));
        } else {
            const linea = _lineaDetalle(p, p_cantidad);
            _actualizar('pedidos', p_id_pedido, { $push: { detalle: linea } });
            _bitacoraOperacion('pedidos.detalle', 'INSERT', linea.id_detalle, 'Pedido ' + p_id_pedido + ': producto ' +
                p_id_producto + ' x' + p_cantidad + ' a $' + linea.precio_unitario_cop);
        }
        _descontarStock(p_id_producto, p_cantidad, p_id_pedido);
    });
}

function sp_procesar_compra_artesanal_integral(p_id_cliente, p_id_direccion, p_id_metodo) {
    try {
        return conTransaccion(() => {
            const c = _col('clientes').findOne({ _id: p_id_cliente, 'direcciones.id_direccion': p_id_direccion });
            if (!c) return { id_pedido: null, codigo_respuesta: 1, mensaje: 'El cliente no existe o la dirección no le pertenece' };
            if (!_col('metodos_pago').findOne({ _id: p_id_metodo })) {
                return { id_pedido: null, codigo_respuesta: 4, mensaje: 'El método de pago no existe' };
            }
            const items = c.carrito.items;
            if (items.length === 0) return { id_pedido: null, codigo_respuesta: 2, mensaje: 'El carrito está vacío' };

            const productos = items.map(i => ({ item: i, p: _col('productos').findOne({ _id: i.id_producto }) }));
            const fallas = productos
                .filter(x => !x.p || x.p.stock_actual < x.item.cantidad_solicitada || x.p.estado_producto !== 'Activo')
                .map(x => (x.p ? x.p.nombre_producto : 'producto ' + x.item.id_producto))
                .sort();
            if (fallas.length) {
                return { id_pedido: null, codigo_respuesta: 3,
                         mensaje: ('Stock insuficiente o producto no disponible: ' + fallas[0]).slice(0, 255) };
            }

            const idPedido = _crearPedido(c, p_id_direccion);
            const lineas = productos.map(x => _lineaDetalle(x.p, x.item.cantidad_solicitada));
            _actualizar('pedidos', idPedido, { $push: { detalle: { $each: lineas } } });
            lineas.forEach(l => {
                _bitacoraOperacion('pedidos.detalle', 'INSERT', l.id_detalle, 'Pedido ' + idPedido + ': producto ' +
                    l.id_producto + ' x' + l.cantidad + ' a $' + l.precio_unitario_cop);
                _descontarStock(l.id_producto, l.cantidad, idPedido);
            });
            const total = lineas.reduce((s, l) => s + l.cantidad * _num(l.precio_unitario_cop), 0);
            _agregarPago(idPedido, p_id_metodo, 'Aprobado', total);
            _actualizar('clientes', p_id_cliente, { $set: { 'carrito.items': [] } });

            return { id_pedido: idPedido, codigo_respuesta: 0,
                     mensaje: 'Compra registrada. Pedido #' + idPedido + ' por $' + _cop(total) + ' COP' };
        });
    } catch (e) {
        return { id_pedido: null, codigo_respuesta: 99, mensaje: ('Error: ' + e.message).slice(0, 255) };
    }
}

function sp_registrar_pago(p_id_pedido, p_id_metodo, p_estado_transaccion, p_valor_pagado) {
    return conTransaccion(() => {
        const pedido = _col('pedidos').findOne({ _id: p_id_pedido });
        if (!pedido) _err('El pedido no existe');
        if (pedido.estado === 'Cancelado') _err('No se pueden registrar pagos de un pedido cancelado');
        if (!_col('metodos_pago').findOne({ _id: p_id_metodo })) _err('El método de pago no existe');
        if (['Aprobado', 'Rechazado', 'Pendiente'].indexOf(p_estado_transaccion) < 0) {
            _err('Estado de transacción inválido: Aprobado, Rechazado o Pendiente');
        }
        if (p_valor_pagado === null || p_valor_pagado === undefined || Number(p_valor_pagado) <= 0) {
            _err('El valor pagado debe ser mayor que 0');
        }
        if (p_estado_transaccion === 'Aprobado' &&
            _pagadoPedido(pedido) + Number(p_valor_pagado) > _totalPedido(pedido) + 0.001) {
            _err('El pago supera el saldo pendiente del pedido');
        }
        return _agregarPago(p_id_pedido, p_id_metodo, p_estado_transaccion, p_valor_pagado);
    });
}

function sp_cambiar_estado_transaccion(p_id_transaccion, p_nuevo_estado) {
    return conTransaccion(() => {
        const pedido = _col('pedidos').findOne({ 'pagos.id_transaccion': p_id_transaccion });
        if (!pedido) _err('La transacción no existe');
        const actual = pedido.pagos.find(t => t.id_transaccion === p_id_transaccion).estado_transaccion;
        const permitida = (actual === 'Pendiente' && ['Aprobado', 'Rechazado'].indexOf(p_nuevo_estado) >= 0) ||
                          (actual === 'Aprobado' && p_nuevo_estado === 'Reembolso pendiente') ||
                          (actual === 'Reembolso pendiente' && p_nuevo_estado === 'Reembolsado');
        if (!permitida) _err('Transición de estado de la transacción no permitida');
        _actualizar('pedidos', pedido._id, { $set: { 'pagos.$[t].estado_transaccion': p_nuevo_estado } },
            { arrayFilters: [{ 't.id_transaccion': p_id_transaccion }] });
        _bitacoraOperacion('pedidos.pagos', 'UPDATE', p_id_transaccion,
            'Pedido ' + pedido._id + ': estado ' + actual + ' -> ' + p_nuevo_estado);
    });
}

function sp_cambiar_estado_pedido(p_id_pedido, p_nuevo_estado) {
    return conTransaccion(() => {
        if (!_col('estados_pedido').findOne({ nombre_estado: p_nuevo_estado })) _err('El estado de pedido no existe');
        const pedido = _col('pedidos').findOne({ _id: p_id_pedido });
        if (!pedido) _err('El pedido no existe');
        const actual = pedido.estado;
        const permitida = (actual === 'Pendiente' && (p_nuevo_estado === 'Enviado' || p_nuevo_estado === 'Cancelado')) ||
                          (actual === 'Enviado' && p_nuevo_estado === 'Entregado');
        if (!permitida) _err('Transición de estado no permitida');
        if (p_nuevo_estado === 'Enviado' && pedido.detalle.length === 0) _err('No se puede enviar un pedido sin productos');

        if (p_nuevo_estado === 'Cancelado') {
            pedido.detalle.forEach(d => {
                _actualizarProducto(d.id_producto, { $inc: { stock_actual: d.cantidad } });
                _registrarMovimiento(d.id_producto, 'Entrada', d.cantidad, 'Devolución por cancelación - pedido #' + p_id_pedido);
            });
            pedido.pagos.filter(t => t.estado_transaccion === 'Aprobado').forEach(t => {
                _actualizar('pedidos', p_id_pedido, { $set: { 'pagos.$[t].estado_transaccion': 'Reembolso pendiente' } },
                    { arrayFilters: [{ 't.id_transaccion': t.id_transaccion }] });
                _bitacoraOperacion('pedidos.pagos', 'UPDATE', t.id_transaccion,
                    'Pedido ' + p_id_pedido + ': estado Aprobado -> Reembolso pendiente');
            });
        }
        _actualizar('pedidos', p_id_pedido, {
            $set: { estado: p_nuevo_estado },
            $push: { historial_estados: { estado: p_nuevo_estado, fecha: new Date() } } });
        _bitacoraOperacion('pedidos', 'UPDATE', p_id_pedido, 'estado: ' + actual + ' -> ' + p_nuevo_estado +
            ' | dirección: ' + pedido.direccion_envio.id_direccion + ' -> ' + pedido.direccion_envio.id_direccion);
    });
}

function sp_registrar_resena(p_id_producto, p_id_cliente, p_calificacion, p_comentarios) {
    return conTransaccion(() => {
        if (!_entero(p_calificacion) || p_calificacion < 1 || p_calificacion > 5) {
            _err('La calificación debe estar entre 1 y 5 estrellas');
        }
        if (!_col('pedidos').findOne({ 'cliente.id_cliente': p_id_cliente, estado: 'Entregado', 'detalle.id_producto': p_id_producto })) {
            _err('Solo puede reseñar un cliente que recibió el producto');
        }
        if (_col('resenas').findOne({ id_producto: p_id_producto, id_cliente: p_id_cliente })) _err('El cliente ya reseñó este producto');
        const id = _insertar('resenas', { _id: _sig('resenas'), id_producto: p_id_producto, id_cliente: p_id_cliente,
            calificacion_estrellas: p_calificacion, comentarios: _nulo(p_comentarios), fecha_resena: new Date() });
        _bitacoraOperacion('resenas', 'INSERT', id, 'Cliente ' + p_id_cliente + ' calificó el producto ' +
            p_id_producto + ' con ' + p_calificacion + ' estrellas');
        return id;
    });
}

function sp_registrar_busqueda_semantica(p_id_cliente, p_texto_consulta, p_embedding) {
    return conTransaccion(() => {
        if (_vacio(p_texto_consulta)) _err('El texto de la consulta es obligatorio');
        const texto = _txt(p_texto_consulta);
        if (texto.length > 500) _err('El texto de la consulta debe tener entre 1 y 500 caracteres');
        if (p_id_cliente !== null && p_id_cliente !== undefined && !_col('clientes').findOne({ _id: p_id_cliente })) {
            _err('El cliente no existe');
        }
        let emb = p_embedding === undefined ? null : p_embedding;
        if (typeof emb === 'string') {
            try { emb = JSON.parse(emb); } catch (e) { _err('El embedding debe ser un arreglo JSON de números'); }
        }
        if (emb !== null) {
            if (!Array.isArray(emb) || emb.some(x => typeof x !== 'number')) _err('El embedding debe ser un arreglo JSON de números');
            if (emb.length === 0) _err('El embedding debe ser un arreglo JSON no vacío');
            emb = emb.map(x => Double(x));
        }
        const idCliente = p_id_cliente === undefined ? null : p_id_cliente;
        const id = _insertar('busquedas_semanticas', { _id: _sig('busquedas_semanticas'), id_cliente: idCliente,
            texto_consulta: texto, embedding: emb, fecha_busqueda: new Date() });
        _bitacoraOperacion('busquedas_semanticas', 'INSERT', id,
            'Cliente ' + (idCliente === null ? 'anónimo' : idCliente) + ': ' + texto.slice(0, 100));
        return id;
    });
}

function sp_asignar_origen_producto(p_id_producto, p_id_artesano, p_id_tecnica) {
    return conTransaccion(() => {
        if (!_col('productos').findOne({ _id: p_id_producto })) _err('El producto no existe');
        const a = _col('artesanos').findOne({ _id: p_id_artesano });
        if (!a) _err('El artesano no existe');
        const t = _col('tecnicas').findOne({ _id: p_id_tecnica });
        if (!t) _err('La técnica no existe');
        if (!a.tecnicas.some(x => x.id_tecnica === p_id_tecnica)) _err('El artesano no domina la técnica indicada');
        _actualizarProducto(p_id_producto, { $set: {
            artesano: _resumenArtesano(a), tecnica: { id_tecnica: t._id, nombre_tecnica: t.nombre_tecnica } } });
    });
}

function _registrarConsulta(nombre, parametro) {
    const ahora = new Date();
    _col('registro_consultas').insertOne({ _id: _sig('registro_consultas'), nombre_procedimiento: nombre,
        parametro: parametro === undefined ? null : parametro, usuario_bd: _usuario(), fecha_consulta: ahora });
    _col('estadisticas_consulta').updateOne({ _id: nombre },
        { $inc: { total_consultas: 1 }, $set: { ultima_consulta: ahora, ultimo_usuario: _usuario() } }, { upsert: true });
}

function sp_consultar_catalogo(p_id_categoria) {
    _registrarConsulta('sp_consultar_catalogo', p_id_categoria);
    const filtro = { estado_producto: 'Activo', stock_actual: { $gt: 0 } };
    if (p_id_categoria !== null && p_id_categoria !== undefined) filtro['categoria.id_categoria'] = p_id_categoria;
    return BD.productos.aggregate([
        { $match: filtro },
        { $lookup: { from: 'resenas', localField: '_id', foreignField: 'id_producto', as: 'r' } },
        { $project: { _id: 0, id_producto: '$_id', nombre_producto: 1, nombre_categoria: '$categoria.nombre_categoria',
                      precio_cop: 1, stock_actual: 1,
                      calificacion_promedio: { $round: [{ $avg: '$r.calificacion_estrellas' }, 1] } } },
        { $sort: { nombre_producto: 1 } }
    ]).toArray();
}

function sp_consultar_ficha_producto(p_id_producto) {
    _registrarConsulta('sp_consultar_ficha_producto', p_id_producto);
    const p = BD.productos.findOne({ _id: p_id_producto });
    if (!p) return { producto: null, atributos: [], materias_primas: [] };
    return {
        producto: p,
        atributos: p.atributos.slice().sort((x, y) => x.nombre.localeCompare(y.nombre))
                     .map(a => ({ nombre_atributo: a.nombre, valor_atributo: a.valor })),
        materias_primas: p.materias_primas.map(m => ({
            nombre_material: m.nombre_material, tipo_fibra: m.tipo_fibra, proporcion_uso: m.proporcion_uso }))
    };
}

function sp_consultar_carrito(p_id_cliente) {
    _registrarConsulta('sp_consultar_carrito', p_id_cliente);
    return BD.clientes.aggregate([
        { $match: { _id: p_id_cliente } },
        { $unwind: '$carrito.items' },
        { $lookup: { from: 'productos', localField: 'carrito.items.id_producto', foreignField: '_id', as: 'p' } },
        { $unwind: '$p' },
        { $project: { _id: 0, id_producto: '$p._id', nombre_producto: '$p.nombre_producto',
                      cantidad_solicitada: '$carrito.items.cantidad_solicitada', precio_cop: '$p.precio_cop',
                      subtotal_cop: { $multiply: ['$carrito.items.cantidad_solicitada', '$p.precio_cop'] },
                      disponible: { $and: [{ $gte: ['$p.stock_actual', '$carrito.items.cantidad_solicitada'] },
                                           { $eq: ['$p.estado_producto', 'Activo'] }] } } }
    ]).toArray();
}

function sp_consultar_pedido(p_id_pedido) {
    _registrarConsulta('sp_consultar_pedido', p_id_pedido);
    const cab = BD.vw_reporte_pedidos_cliente.findOne({ id_pedido: p_id_pedido });
    const p = BD.pedidos.findOne({ _id: p_id_pedido });
    if (!p) return { pedido: null, detalle: [], pagos: [] };
    return {
        pedido: cab,
        detalle: p.detalle.map(d => ({ id_producto: d.id_producto, nombre_producto: d.nombre_producto, cantidad: d.cantidad,
            precio_unitario_cop: d.precio_unitario_cop, subtotal_cop: _dec(d.cantidad * _num(d.precio_unitario_cop)) })),
        pagos: p.pagos.map(t => ({ id_transaccion: t.id_transaccion, tipo_pago: t.metodo.tipo_pago,
            pasarela: t.metodo.pasarela, estado_transaccion: t.estado_transaccion,
            valor_pagado: t.valor_pagado, fecha_pago: t.fecha_pago }))
    };
}

function sp_historial_pedidos_cliente(p_id_cliente) {
    _registrarConsulta('sp_historial_pedidos_cliente', p_id_cliente);
    return BD.vw_reporte_pedidos_cliente.find({ id_cliente: p_id_cliente }).sort({ fecha_pedido: -1 }).toArray();
}

function sp_consultar_kardex_producto(p_id_producto) {
    _registrarConsulta('sp_consultar_kardex_producto', p_id_producto);
    return BD.movimientos_inventario.aggregate([
        { $match: { id_producto: p_id_producto } },
        { $setWindowFields: {
            sortBy: { _id: 1 },
            output: { saldo: { $sum: { $cond: [{ $eq: ['$tipo_movimiento', 'Salida'] }, { $multiply: ['$cantidad', -1] }, '$cantidad'] },
                               window: { documents: ['unbounded', 'current'] } } } } },
        { $project: { _id: 0, id_movimiento: '$_id', fecha_movimiento: 1, tipo_movimiento: 1, cantidad: 1, observacion: 1, saldo: 1 } }
    ]).toArray();
}

function sp_consultar_bitacora(p_tabla, p_operacion, p_desde, p_hasta) {
    const f = {};
    if (p_tabla) f.tabla_afectada = p_tabla;
    if (p_operacion) f.operacion = p_operacion;
    if (p_desde || p_hasta) {
        f.fecha_operacion = {};
        if (p_desde) f.fecha_operacion.$gte = new Date(p_desde);
        if (p_hasta) f.fecha_operacion.$lte = new Date(p_hasta);
    }
    return BD.bitacora_bd.find(f).sort({ _id: -1 }).toArray();
}

function sp_historial_registro_bitacora(p_tabla, p_id_registro) {
    if (_vacio(p_tabla) || _vacio(p_id_registro)) _err('Debe indicar la tabla y el identificador del registro');
    return BD.bitacora_bd.find({ tabla_afectada: p_tabla, id_registro: String(p_id_registro) },
        { tabla_afectada: 0, id_registro: 0, roles_usuario: 0, cliente_conexion: 0 }).sort({ _id: 1 }).toArray();
}

print('Lógica de negocio cargada (procedimientos sp_* y funciones de consulta).');

db = db.getSiblingDB('artesanias_db');

function vista(nombre, origen, pipeline) {
    db.getCollection(nombre).drop();
    db.createView(nombre, origen, pipeline);
}

const NO_CANCELADO = { estado: { $ne: 'Cancelado' } };
const SUBTOTAL_LINEA = { $multiply: ['$detalle.cantidad', '$detalle.precio_unitario_cop'] };
const TOTAL_PEDIDO = {
    $reduce: { input: '$detalle', initialValue: NumberDecimal('0'),
               in: { $add: ['$$value', { $multiply: ['$$this.cantidad', '$$this.precio_unitario_cop'] }] } }
};
const NOMBRE_ARTESANO = { $concat: ['$nombre_artesano', ' ', '$apellido_artesano'] };
const DISTINTOS = campo => ({ $size: { $setUnion: [campo] } });
const DIAS_DESDE = campo => ({ $dateDiff: { startDate: campo, endDate: '$$NOW', unit: 'day' } });
const DIVIDIR = (a, b, dec) => ({ $cond: [{ $eq: [b, 0] }, null, { $round: [{ $divide: [a, b] }, dec] }] });

function lineasVendidas(campoDetalle) {
    return [
        { $match: NO_CANCELADO },
        { $unwind: '$detalle' },
        { $match: { $expr: { $eq: ['$detalle.' + campoDetalle, '$$id'] } } },
        { $project: { _id: 0, id_pedido: '$_id', id_cliente: '$cliente.id_cliente', fecha_pedido: 1,
                      cantidad: '$detalle.cantidad', subtotal: SUBTOTAL_LINEA } }
    ];
}

vista('vw_catalogo_activo', 'productos', [
    { $match: { estado_producto: 'Activo', stock_actual: { $gt: 0 } } },
    { $project: { _id: 0, id_producto: '$_id', nombre_producto: 1, precio_cop: 1, stock_actual: 1 } }
]);

vista('vw_reporte_pedidos_cliente', 'pedidos', [
    { $project: {
        _id: 0,
        id_cliente: '$cliente.id_cliente',
        nombre_cliente: '$cliente.nombre_cliente',
        id_pedido: '$_id',
        fecha_pedido: 1,
        nombre_estado: '$estado',
        ciudad_destino: '$direccion_envio.nombre_municipio',
        departamento_destino: '$direccion_envio.nombre_departamento',
        monto_total_cop: TOTAL_PEDIDO } }
]);

vista('vw_alerta_inventario_critico', 'productos', [
    { $match: { $expr: { $lte: ['$stock_actual', '$stock_minimo'] } } },
    { $project: { _id: 0, id_producto: '$_id', nombre_producto: 1, stock_actual: 1, stock_minimo: 1,
                  ubicacion_bodega: '$inventario.ubicacion_bodega',
                  situacion_stock: { $cond: [{ $eq: ['$stock_actual', 0] }, 'Agotado', 'Stock bajo'] } } }
]);

const CUENTA = op => ({ $sum: { $cond: [{ $eq: ['$operacion', op] }, 1, 0] } });
vista('vw_resumen_bitacora', 'bitacora_bd', [
    { $group: { _id: '$tabla_afectada', total_insert: CUENTA('INSERT'), total_update: CUENTA('UPDATE'),
                total_delete: CUENTA('DELETE'), total_operaciones: { $sum: 1 },
                ultima_operacion: { $max: '$fecha_operacion' } } },
    { $project: { _id: 0, tabla_afectada: '$_id', total_insert: 1, total_update: 1, total_delete: 1,
                  total_operaciones: 1, ultima_operacion: 1 } }
]);

vista('v_catalogo_artesanal_disponible', 'productos', [
    { $match: { estado_producto: 'Activo', stock_actual: { $gt: 0 } } },
    { $lookup: { from: 'resenas', localField: '_id', foreignField: 'id_producto', as: '_r' } },
    { $project: {
        _id: 0,
        id_producto: '$_id',
        nombre_producto: 1,
        nombre_categoria: '$categoria.nombre_categoria',
        precio_cop: 1,
        stock_actual: 1,
        artesano: '$artesano.nombre_completo',
        tecnica: '$tecnica.nombre_tecnica',
        taller: '$artesano.taller',
        municipio_origen: '$artesano.municipio_origen',
        departamento_origen: '$artesano.departamento_origen',
        materias_primas: { $map: {
            input: { $sortArray: { input: '$materias_primas', sortBy: { nombre_material: 1 } } },
            in: { $concat: ['$$this.nombre_material',
                            { $cond: [{ $ifNull: ['$$this.proporcion_uso', false] },
                                      { $concat: [' (', '$$this.proporcion_uso', ')'] }, ''] }] } } },
        atributos: { $arrayToObject: { $map: { input: '$atributos', in: { k: '$$this.nombre', v: '$$this.valor' } } } },
        calificacion_promedio: { $round: [{ $avg: '$_r.calificacion_estrellas' }, 1] },
        total_resenas: { $size: '$_r' } } }
]);

vista('v_resumen_ventas_artesanos', 'artesanos', [
    { $lookup: { from: 'productos', localField: '_id', foreignField: 'artesano.id_artesano', as: '_p' } },
    { $lookup: { from: 'pedidos', let: { id: '$_id' }, pipeline: lineasVendidas('id_artesano'), as: '_v' } },
    { $project: {
        _id: 0,
        id_artesano: '$_id',
        artesano: NOMBRE_ARTESANO,
        municipio_origen: '$municipio_origen.nombre_municipio',
        taller: '$taller.ubicacion',
        productos_catalogo: { $size: '$_p' },
        pedidos: DISTINTOS('$_v.id_pedido'),
        unidades_vendidas: { $sum: '$_v.cantidad' },
        total_ventas_cop: { $sum: '$_v.subtotal' },
        ultima_venta: { $max: '$_v.fecha_pedido' } } },
    { $addFields: { ticket_promedio_cop: { $ifNull: [DIVIDIR('$total_ventas_cop', '$pedidos', 2), 0] } } }
]);

const INV_PROMEDIO = { $divide: [{ $add: ['$entradas_taller', '$stock_actual'] }, 2] };
const INDICE = { $cond: [{ $eq: [INV_PROMEDIO, 0] }, null, { $divide: ['$unidades_vendidas', INV_PROMEDIO] }] };
vista('v_kpi_rotacion_inventario', 'productos', [
    { $lookup: { from: 'movimientos_inventario', localField: '_id', foreignField: 'id_producto', as: '_m' } },
    { $lookup: { from: 'pedidos', let: { id: '$_id' }, pipeline: lineasVendidas('id_producto'), as: '_v' } },
    { $project: {
        _id: 0,
        id_producto: '$_id',
        nombre_producto: 1,
        nombre_categoria: '$categoria.nombre_categoria',
        stock_actual: 1,
        stock_minimo: 1,
        valor_inventario_cop: { $multiply: ['$precio_cop', '$stock_actual'] },
        entradas_taller: { $sum: { $map: {
            input: { $filter: { input: '$_m', cond: { $and: [
                { $eq: ['$$this.tipo_movimiento', 'Entrada'] },
                { $not: [{ $regexMatch: { input: { $ifNull: ['$$this.observacion', ''] }, regex: /^Devolución/ } }] }] } } },
            in: '$$this.cantidad' } } },
        unidades_vendidas: { $sum: '$_v.cantidad' },
        dias_activo: { $max: [1, DIAS_DESDE({ $min: '$_m.fecha_movimiento' })] } } },
    { $addFields: {
        tasa_venta_pct: DIVIDIR({ $multiply: ['$unidades_vendidas', 100] }, '$entradas_taller', 2),
        indice_rotacion: { $cond: [{ $eq: [INDICE, null] }, null, { $round: [INDICE, 2] }] },
        dias_cobertura: { $cond: [{ $eq: ['$unidades_vendidas', 0] }, null,
            { $round: [{ $divide: ['$stock_actual', { $divide: ['$unidades_vendidas', '$dias_activo'] }] }, 1] }] },
        clasificacion_rotacion: { $switch: { branches: [
            { case: { $eq: ['$unidades_vendidas', 0] }, then: 'Sin ventas' },
            { case: { $gte: [INDICE, 1] }, then: 'Alta' },
            { case: { $gte: [INDICE, 0.3] }, then: 'Media' }], default: 'Baja' } } } },
    { $project: { dias_activo: 0 } }
]);

vista('v_detalle_pedidos', 'pedidos', [
    { $unwind: '$detalle' },
    { $project: {
        _id: 0,
        id_pedido: '$_id',
        fecha_pedido: 1,
        estado_pedido: '$estado',
        id_cliente: '$cliente.id_cliente',
        nombre_cliente: '$cliente.nombre_cliente',
        direccion_exacta: '$direccion_envio.direccion_exacta',
        municipio_destino: '$direccion_envio.nombre_municipio',
        departamento_destino: '$direccion_envio.nombre_departamento',
        id_detalle: '$detalle.id_detalle',
        id_producto: '$detalle.id_producto',
        nombre_producto: '$detalle.nombre_producto',
        id_categoria: '$detalle.id_categoria',
        nombre_categoria: '$detalle.nombre_categoria',
        id_artesano: '$detalle.id_artesano',
        artesano: '$detalle.artesano',
        id_tecnica: '$detalle.id_tecnica',
        tecnica: '$detalle.tecnica',
        cantidad: '$detalle.cantidad',
        precio_unitario_cop: '$detalle.precio_unitario_cop',
        subtotal_cop: SUBTOTAL_LINEA } }
]);

vista('v_ventas_mensuales', 'v_detalle_pedidos', [
    { $match: { estado_pedido: { $ne: 'Cancelado' } } },
    { $group: { _id: { $dateToString: { date: '$fecha_pedido', format: '%Y-%m' } },
                _pedidos: { $addToSet: '$id_pedido' }, _clientes: { $addToSet: '$id_cliente' },
                unidades_vendidas: { $sum: '$cantidad' }, total_ventas_cop: { $sum: '$subtotal_cop' } } },
    { $project: { _id: 0, periodo: '$_id', pedidos: { $size: '$_pedidos' }, clientes: { $size: '$_clientes' },
                  unidades_vendidas: 1, total_ventas_cop: 1,
                  ticket_promedio_cop: { $round: [{ $divide: ['$total_ventas_cop', { $size: '$_pedidos' }] }, 2] } } }
]);

vista('v_ventas_por_categoria', 'categorias', [
    { $lookup: { from: 'productos', localField: '_id', foreignField: 'categoria.id_categoria', as: '_p' } },
    { $lookup: { from: 'pedidos', let: { id: '$_id' }, pipeline: lineasVendidas('id_categoria'), as: '_v' } },
    { $project: { _id: 0, id_categoria: '$_id', nombre_categoria: 1, productos: { $size: '$_p' },
                  pedidos: DISTINTOS('$_v.id_pedido'), unidades_vendidas: { $sum: '$_v.cantidad' },
                  total_ventas_cop: { $sum: '$_v.subtotal' } } },
    { $setWindowFields: { output: { _total: { $sum: '$total_ventas_cop' } } } },
    { $addFields: { participacion_pct: DIVIDIR({ $multiply: [100, '$total_ventas_cop'] }, '$_total', 2) } },
    { $project: { _total: 0 } }
]);

vista('v_ventas_por_destino', 'v_detalle_pedidos', [
    { $match: { estado_pedido: { $ne: 'Cancelado' } } },
    { $group: { _id: { departamento_destino: '$departamento_destino', municipio_destino: '$municipio_destino' },
                _pedidos: { $addToSet: '$id_pedido' }, _clientes: { $addToSet: '$id_cliente' },
                unidades_vendidas: { $sum: '$cantidad' }, total_ventas_cop: { $sum: '$subtotal_cop' } } },
    { $project: { _id: 0, departamento_destino: '$_id.departamento_destino', municipio_destino: '$_id.municipio_destino',
                  pedidos: { $size: '$_pedidos' }, clientes: { $size: '$_clientes' }, unidades_vendidas: 1, total_ventas_cop: 1 } }
]);

vista('v_top_productos_vendidos', 'v_detalle_pedidos', [
    { $match: { estado_pedido: { $ne: 'Cancelado' } } },
    { $group: { _id: '$id_producto', nombre_producto: { $last: '$nombre_producto' },
                nombre_categoria: { $last: '$nombre_categoria' }, artesano: { $last: '$artesano' },
                _pedidos: { $addToSet: '$id_pedido' }, unidades_vendidas: { $sum: '$cantidad' },
                total_ventas_cop: { $sum: '$subtotal_cop' } } },
    { $setWindowFields: { sortBy: { total_ventas_cop: -1 }, output: { puesto: { $rank: {} } } } },
    { $project: { _id: 0, puesto: 1, id_producto: '$_id', nombre_producto: 1, nombre_categoria: 1, artesano: 1,
                  pedidos: { $size: '$_pedidos' }, unidades_vendidas: 1, total_ventas_cop: 1 } }
]);

vista('v_productos_sin_ventas', 'productos', [
    { $lookup: { from: 'pedidos', let: { id: '$_id' },
                 pipeline: lineasVendidas('id_producto').concat([{ $limit: 1 }]), as: '_v' } },
    { $match: { _v: { $size: 0 } } },
    { $lookup: { from: 'movimientos_inventario', localField: '_id', foreignField: 'id_producto', as: '_m' } },
    { $project: { _id: 0, id_producto: '$_id', nombre_producto: 1, nombre_categoria: '$categoria.nombre_categoria',
                  artesano: '$artesano.nombre_completo', estado_producto: 1, stock_actual: 1, precio_cop: 1,
                  valor_inmovilizado_cop: { $multiply: ['$precio_cop', '$stock_actual'] },
                  en_inventario_desde: { $min: '$_m.fecha_movimiento' } } }
]);

vista('v_ventas_por_tecnica', 'tecnicas', [
    { $lookup: { from: 'artesanos', localField: '_id', foreignField: 'tecnicas.id_tecnica', as: '_a' } },
    { $lookup: { from: 'productos', localField: '_id', foreignField: 'tecnica.id_tecnica', as: '_p' } },
    { $lookup: { from: 'pedidos', let: { id: '$_id' }, pipeline: lineasVendidas('id_tecnica'), as: '_v' } },
    { $project: { _id: 0, id_tecnica: '$_id', nombre_tecnica: 1, artesanos_que_la_dominan: { $size: '$_a' },
                  productos: { $size: '$_p' }, pedidos: DISTINTOS('$_v.id_pedido'),
                  unidades_vendidas: { $sum: '$_v.cantidad' }, total_ventas_cop: { $sum: '$_v.subtotal' } } }
]);

const APROBADOS = { $filter: { input: '$pagos', cond: { $eq: ['$$this.estado_transaccion', 'Aprobado'] } } };
vista('v_estado_pagos_pedido', 'pedidos', [
    { $project: {
        _id: 0,
        id_pedido: '$_id',
        fecha_pedido: 1,
        nombre_cliente: '$cliente.nombre_cliente',
        estado_pedido: '$estado',
        total_pedido_cop: TOTAL_PEDIDO,
        total_pagado_cop: { $sum: { $map: { input: APROBADOS, in: '$$this.valor_pagado' } } },
        _reembolsos: { $size: { $filter: { input: '$pagos', cond: { $eq: ['$$this.estado_transaccion', 'Reembolso pendiente'] } } } },
        metodos_pago: { $setUnion: [{ $map: { input: '$pagos',
                        in: { $concat: ['$$this.metodo.tipo_pago', ' - ', '$$this.metodo.pasarela'] } } }] },
        ultimo_pago: { $max: '$pagos.fecha_pago' } } },
    { $addFields: {
        saldo_pendiente_cop: { $subtract: ['$total_pedido_cop', '$total_pagado_cop'] },
        estado_pago: { $switch: { branches: [
            { case: { $gt: ['$_reembolsos', 0] }, then: 'Reembolso pendiente' },
            { case: { $eq: ['$estado_pedido', 'Cancelado'] }, then: 'Cancelado sin pago' },
            { case: { $and: [{ $gt: ['$total_pedido_cop', 0] }, { $gte: ['$total_pagado_cop', '$total_pedido_cop'] }] }, then: 'Pagado' },
            { case: { $gt: ['$total_pagado_cop', 0] }, then: 'Pago parcial' }], default: 'Sin pago' } } } },
    { $project: { _reembolsos: 0 } }
]);

const CUENTA_PAGOS = estado => ({ $size: { $filter: { input: '$_t', cond: { $eq: ['$$this.estado_transaccion', estado] } } } });
vista('v_recaudo_por_metodo_pago', 'metodos_pago', [
    { $lookup: { from: 'pedidos', let: { id: '$_id' }, pipeline: [
        { $unwind: '$pagos' },
        { $match: { $expr: { $eq: ['$pagos.metodo.id_metodo', '$$id'] } } },
        { $replaceRoot: { newRoot: '$pagos' } }], as: '_t' } },
    { $project: { _id: 0, id_metodo: '$_id', tipo_pago: 1, pasarela: 1, transacciones: { $size: '$_t' },
                  aprobadas: CUENTA_PAGOS('Aprobado'), rechazadas: CUENTA_PAGOS('Rechazado'),
                  reembolsos_pendientes: CUENTA_PAGOS('Reembolso pendiente'),
                  total_recaudado_cop: { $sum: { $map: {
                      input: { $filter: { input: '$_t', cond: { $eq: ['$$this.estado_transaccion', 'Aprobado'] } } },
                      in: '$$this.valor_pagado' } } } } }
]);

vista('v_resumen_clientes', 'clientes', [
    { $lookup: { from: 'pedidos', let: { id: '$_id' }, pipeline: [
        { $match: NO_CANCELADO },
        { $match: { $expr: { $eq: ['$cliente.id_cliente', '$$id'] } } },
        { $unwind: '$detalle' },
        { $project: { _id: 0, id_pedido: '$_id', fecha_pedido: 1, cantidad: '$detalle.cantidad', subtotal: SUBTOTAL_LINEA } }],
        as: '_v' } },
    { $lookup: { from: 'resenas', localField: '_id', foreignField: 'id_cliente', as: '_r' } },
    { $project: {
        _id: 0, id_cliente: '$_id', nombre_cliente: 1, correo: 1, telefono: 1,
        direcciones: { $size: '$direcciones' },
        pedidos: DISTINTOS('$_v.id_pedido'),
        unidades_compradas: { $sum: '$_v.cantidad' },
        total_comprado_cop: { $sum: '$_v.subtotal' },
        primera_compra: { $min: '$_v.fecha_pedido' },
        ultima_compra: { $max: '$_v.fecha_pedido' },
        resenas_escritas: { $size: '$_r' } } },
    { $addFields: {
        ticket_promedio_cop: DIVIDIR('$total_comprado_cop', '$pedidos', 2),
        dias_desde_ultima_compra: { $cond: [{ $eq: ['$ultima_compra', null] }, null, DIAS_DESDE('$ultima_compra')] },
        segmento: { $switch: { branches: [
            { case: { $eq: ['$pedidos', 0] }, then: 'Sin compras' },
            { case: { $gte: ['$total_comprado_cop', 500000] }, then: 'Premium' },
            { case: { $gte: ['$pedidos', 2] }, then: 'Recurrente' }], default: 'Ocasional' } } } }
]);

vista('v_carritos_activos', 'clientes', [
    { $match: { 'carrito.items.0': { $exists: true } } },
    { $unwind: '$carrito.items' },
    { $lookup: { from: 'productos', localField: 'carrito.items.id_producto', foreignField: '_id', as: '_p' } },
    { $unwind: '$_p' },
    { $group: {
        _id: '$_id', nombre_cliente: { $first: '$nombre_cliente' }, fecha_creacion: { $first: '$carrito.fecha_creacion' },
        items: { $sum: 1 }, unidades: { $sum: '$carrito.items.cantidad_solicitada' },
        valor_estimado_cop: { $sum: { $multiply: ['$carrito.items.cantidad_solicitada', '$_p.precio_cop'] } },
        items_no_disponibles: { $sum: { $cond: [{ $or: [
            { $ne: ['$_p.estado_producto', 'Activo'] },
            { $gt: ['$carrito.items.cantidad_solicitada', '$_p.stock_actual'] }] }, 1, 0] } } } },
    { $project: { _id: 0, id_carrito: '$_id', id_cliente: '$_id', nombre_cliente: 1, fecha_creacion: 1,
                  dias_abierto: DIAS_DESDE('$fecha_creacion'), items: 1, unidades: 1, valor_estimado_cop: 1,
                  items_no_disponibles: 1 } }
]);

const ESTRELLAS = n => ({ $size: { $filter: { input: '$_r', cond: { $eq: ['$$this.calificacion_estrellas', n] } } } });
vista('v_calificacion_productos', 'productos', [
    { $lookup: { from: 'resenas', localField: '_id', foreignField: 'id_producto', as: '_r' } },
    { $project: { _id: 0, id_producto: '$_id', nombre_producto: 1, artesano: '$artesano.nombre_completo',
                  total_resenas: { $size: '$_r' },
                  calificacion_promedio: { $round: [{ $avg: '$_r.calificacion_estrellas' }, 2] },
                  cinco_estrellas: ESTRELLAS(5), cuatro_estrellas: ESTRELLAS(4), tres_estrellas: ESTRELLAS(3),
                  dos_estrellas: ESTRELLAS(2), una_estrella: ESTRELLAS(1),
                  ultima_resena: { $max: '$_r.fecha_resena' } } }
]);

vista('v_resenas_detalle', 'resenas', [
    { $lookup: { from: 'productos', localField: 'id_producto', foreignField: '_id', as: '_p' } },
    { $lookup: { from: 'clientes', localField: 'id_cliente', foreignField: '_id', as: '_c' } },
    { $unwind: '$_p' },
    { $unwind: '$_c' },
    { $project: { _id: 0, id_resena: '$_id', fecha_resena: 1, id_producto: 1, nombre_producto: '$_p.nombre_producto',
                  nombre_cliente: '$_c.nombre_cliente', calificacion_estrellas: 1, comentarios: 1 } }
]);

vista('v_busquedas_clientes', 'busquedas_semanticas', [
    { $lookup: { from: 'clientes', localField: 'id_cliente', foreignField: '_id', as: '_c' } },
    { $project: { _id: 0, id_busqueda: '$_id', fecha_busqueda: 1,
                  cliente: { $ifNull: [{ $first: '$_c.nombre_cliente' }, 'Anónimo'] },
                  texto_consulta: 1,
                  tiene_embedding: { $isArray: '$embedding' },
                  dimensiones_embedding: { $cond: [{ $isArray: '$embedding' }, { $size: '$embedding' }, null] } } }
]);

vista('v_kardex_inventario', 'movimientos_inventario', [
    { $lookup: { from: 'productos', localField: 'id_producto', foreignField: '_id', as: '_p' } },
    { $addFields: { efecto_stock: { $cond: [{ $eq: ['$tipo_movimiento', 'Salida'] }, { $multiply: ['$cantidad', -1] }, '$cantidad'] } } },
    { $setWindowFields: { partitionBy: '$id_producto', sortBy: { fecha_movimiento: 1, _id: 1 },
                          output: { saldo_acumulado: { $sum: '$efecto_stock', window: { documents: ['unbounded', 'current'] } } } } },
    { $project: { _id: 0, id_movimiento: '$_id', id_producto: 1, nombre_producto: { $first: '$_p.nombre_producto' },
                  fecha_movimiento: 1, tipo_movimiento: 1, cantidad: 1, efecto_stock: 1, saldo_acumulado: 1, observacion: 1 } }
]);

vista('v_alertas_stock_pendientes', 'alertas_stock', [
    { $match: { atendida: false } },
    { $lookup: { from: 'productos', localField: 'id_producto', foreignField: '_id', as: '_p' } },
    { $unwind: '$_p' },
    { $project: { _id: 0, id_alerta: '$_id', fecha_alerta: 1, dias_abierta: DIAS_DESDE('$fecha_alerta'), tipo_alerta: 1,
                  id_producto: 1, nombre_producto: '$_p.nombre_producto', stock_al_alertar: '$stock_actual',
                  stock_hoy: '$_p.stock_actual', stock_minimo: '$_p.stock_minimo',
                  unidades_para_minimo: { $max: [{ $subtract: ['$_p.stock_minimo', '$_p.stock_actual'] }, 0] },
                  ubicacion_bodega: '$_p.inventario.ubicacion_bodega',
                  artesano_a_contactar: '$_p.artesano.nombre_completo', taller: '$_p.artesano.taller' } }
]);

vista('v_inventario_por_bodega', 'productos', [
    { $group: { _id: '$inventario.ubicacion_bodega', productos: { $sum: 1 }, unidades: { $sum: '$stock_actual' },
                valor_inventario_cop: { $sum: { $multiply: ['$precio_cop', '$stock_actual'] } },
                productos_en_alerta: { $sum: { $cond: [{ $lte: ['$stock_actual', '$stock_minimo'] }, 1, 0] } },
                ultima_actualizacion: { $max: '$inventario.ultima_actualizacion' } } },
    { $project: { _id: 0, ubicacion_bodega: '$_id', productos: 1, unidades: 1, valor_inventario_cop: 1,
                  productos_en_alerta: 1, ultima_actualizacion: 1 } }
]);

vista('v_historial_precios', 'auditoria_precios', [
    { $lookup: { from: 'productos', localField: 'id_producto', foreignField: '_id', as: '_p' } },
    { $project: { _id: 0, id_auditoria: '$_id', id_producto: 1, nombre_producto: { $first: '$_p.nombre_producto' },
                  precio_anterior_cop: 1, precio_nuevo_cop: 1,
                  diferencia_cop: { $subtract: ['$precio_nuevo_cop', '$precio_anterior_cop'] },
                  variacion_pct: { $cond: [{ $in: ['$precio_anterior_cop', [null, 0]] }, null,
                      { $round: [{ $divide: [{ $multiply: [100, { $subtract: ['$precio_nuevo_cop', '$precio_anterior_cop'] }] },
                                             '$precio_anterior_cop'] }, 2] }] },
                  fecha_cambio: 1, usuario_db: 1 } }
]);

vista('v_materias_primas_uso', 'materias_primas', [
    { $lookup: { from: 'productos', localField: '_id', foreignField: 'materias_primas.id_materia', as: '_p' } },
    { $project: {
        _id: 0, id_materia: '$_id', nombre_material: 1, tipo_fibra: 1, productos: { $size: '$_p' },
        productos_que_la_usan: { $map: {
            input: { $sortArray: { input: '$_p', sortBy: { nombre_producto: 1 } } }, as: 'p',
            in: { $let: { vars: { uso: { $first: { $filter: { input: '$$p.materias_primas', as: 'm',
                                                              cond: { $eq: ['$$m.id_materia', '$_id'] } } } } },
                          in: { $concat: ['$$p.nombre_producto', { $cond: [{ $ifNull: ['$$uso.proporcion_uso', false] },
                                          { $concat: [' (', '$$uso.proporcion_uso', ')'] }, ''] }] } } } } },
        unidades_en_stock: { $sum: '$_p.stock_actual' } } }
]);

vista('v_perfil_artesanos', 'artesanos', [
    { $lookup: { from: 'productos', localField: '_id', foreignField: 'artesano.id_artesano', as: '_p' } },
    { $lookup: { from: 'ferias', localField: '_id', foreignField: 'participantes.id_artesano', as: '_f' } },
    { $project: {
        _id: 0, id_artesano: '$_id', artesano: NOMBRE_ARTESANO, documento: 1,
        municipio_origen: '$municipio_origen.nombre_municipio', departamento_origen: '$municipio_origen.nombre_departamento',
        taller: '$taller.ubicacion', municipio_taller: '$taller.nombre_municipio',
        tecnicas: { $sortArray: { input: '$tecnicas.nombre_tecnica', sortBy: 1 } },
        productos: { $size: '$_p' },
        productos_disponibles: { $size: { $filter: { input: '$_p', cond: { $and: [
            { $eq: ['$$this.estado_producto', 'Activo'] }, { $gt: ['$$this.stock_actual', 0] }] } } } },
        ferias: { $size: '$_f' } } }
]);

vista('v_talleres_resumen', 'talleres', [
    { $lookup: { from: 'productos', localField: '_id', foreignField: 'artesano.id_taller', as: '_p' } },
    { $lookup: { from: 'artesanos', localField: '_id', foreignField: 'taller.id_taller', as: '_a' } },
    { $project: { _id: 0, id_taller: '$_id', ubicacion: 1, nombre_municipio: '$municipio.nombre_municipio',
                  nombre_departamento: '$municipio.nombre_departamento', capacidad_productiva: 1,
                  artesanos: { $size: '$_a' }, productos: { $size: '$_p' }, stock_en_bodega: { $sum: '$_p.stock_actual' } } },
    { $addFields: { stock_vs_capacidad_pct: DIVIDIR({ $multiply: [100, '$stock_en_bodega'] }, '$capacidad_productiva', 2) } }
]);

vista('v_artesanos_por_region', 'municipios', [
    { $lookup: { from: 'artesanos', localField: '_id', foreignField: 'municipio_origen.id_municipio', as: '_a' } },
    { $lookup: { from: 'talleres', localField: '_id', foreignField: 'municipio.id_municipio', as: '_t' } },
    { $project: { _id: 0, nombre_departamento: '$departamento.nombre_departamento', nombre_municipio: 1,
                  artesanos: { $size: '$_a' }, talleres: { $size: '$_t' } } }
]);

vista('v_ferias_participacion', 'ferias', [
    { $lookup: { from: 'artesanos', localField: 'participantes.id_artesano', foreignField: '_id', as: '_a' } },
    { $project: {
        _id: 0, id_feria: '$_id', nombre_feria: 1, fecha_inicio: 1, fecha_fin: 1,
        dias_duracion: { $add: [{ $dateDiff: { startDate: '$fecha_inicio', endDate: '$fecha_fin', unit: 'day' } }, 1] },
        estado_feria: { $switch: { branches: [
            { case: { $lt: ['$$NOW', '$fecha_inicio'] }, then: 'Próxima' },
            { case: { $gt: [{ $dateTrunc: { date: '$$NOW', unit: 'day' } }, '$fecha_fin'] }, then: 'Finalizada' }],
            default: 'En curso' } },
        artesanos_inscritos: { $size: '$participantes' },
        artesanos: { $map: { input: { $sortArray: { input: '$_a', sortBy: { apellido_artesano: 1 } } },
                             in: { $concat: ['$$this.nombre_artesano', ' ', '$$this.apellido_artesano'] } } },
        tecnicas_representadas: { $sortArray: { input: { $setUnion: [{ $reduce: { input: '$_a.tecnicas.nombre_tecnica',
            initialValue: [], in: { $concatArrays: ['$$value', '$$this'] } } }] }, sortBy: 1 } } } }
]);

vista('v_uso_procedimientos', 'estadisticas_consulta', [
    { $project: { _id: 0, nombre_procedimiento: '$_id', total_consultas: 1, ultima_consulta: 1, ultimo_usuario: 1 } }
]);

print('Vistas creadas: ' + db.getCollectionInfos({ type: 'view' }).length);

const dep_sucre     = sp_registrar_departamento('Sucre');
const dep_antioquia = sp_registrar_departamento('Antioquia');

const mun_since      = sp_registrar_municipio('Sincé', dep_sucre);
const mun_morroa     = sp_registrar_municipio('Morroa', dep_sucre);
const mun_san_marcos = sp_registrar_municipio('San Marcos', dep_sucre);
const mun_sincelejo  = sp_registrar_municipio('Sincelejo', dep_sucre);
const mun_medellin   = sp_registrar_municipio('Medellín', dep_antioquia);

const taller_since  = sp_registrar_taller('Km 2 Vía Principal Sincé', 150, mun_since);
const taller_morroa = sp_registrar_taller('Calle del Artesano #12-45 Morroa', 200, mun_morroa);

const art_maria  = sp_registrar_artesano('María', 'Pérez', '1065123456', mun_morroa, taller_morroa);
const art_carlos = sp_registrar_artesano('Carlos', 'Gómez', '1065654321', mun_since, taller_since);

const tec_telar    = sp_registrar_tecnica('Tejido en telar', 'Tejido de hamacas en telar vertical tradicional');
const tec_trenzado = sp_registrar_tecnica('Trenzado de caña flecha', 'Trenzado de fibra de caña flecha para sombreros');
const tec_barro    = sp_registrar_tecnica('Modelado en barro', 'Modelado a mano y cocción de piezas de barro');

sp_asignar_tecnica_artesano(art_maria, tec_telar);
sp_asignar_tecnica_artesano(art_carlos, tec_trenzado);
sp_asignar_tecnica_artesano(art_carlos, tec_barro);

const feria_sucre = sp_registrar_feria('Feria Artesanal de Sucre', '2026-12-10', '2026-12-14');
sp_inscribir_artesano_feria(feria_sucre, art_maria);
sp_inscribir_artesano_feria(feria_sucre, art_carlos);

const cat_tejidos  = sp_registrar_categoria('Tejidos', 'Productos elaborados a mano con fibras naturales');
const cat_ceramica = sp_registrar_categoria('Cerámica', 'Piezas de barro modelado y horneado');

const mp_cana    = sp_registrar_materia_prima('Caña flecha', 'Fibra vegetal', 'Fibra extraída de la hoja de la caña flecha');
const mp_algodon = sp_registrar_materia_prima('Algodón', 'Fibra natural', 'Hilo de algodón para telar');
const mp_barro   = sp_registrar_materia_prima('Barro', null, 'Arcilla local de Morroa');

const prod_hamaca   = sp_registrar_producto_completo('Hamaca de Cañaflecha Tradicional', 250000.00, 25, 5, cat_tejidos, 'Bodega A - Estante 1');
const prod_sombrero = sp_registrar_producto_completo('Sombrero Vueltiao 21 Vueltas', 180000.00, 40, 10, cat_tejidos, 'Bodega A - Estante 2');
const prod_jarron   = sp_registrar_producto_completo('Jarrón de Barro Decorativo', 75000.00, 12, 3, cat_ceramica, 'Bodega B - Estante 1');

sp_asignar_materia_prima_producto(prod_hamaca, mp_algodon, '70%');
sp_asignar_materia_prima_producto(prod_hamaca, mp_cana, '30%');
sp_asignar_materia_prima_producto(prod_sombrero, mp_cana, '100%');
sp_asignar_materia_prima_producto(prod_jarron, mp_barro, '100%');

sp_definir_atributo_producto(prod_hamaca, 'color', 'Natural con franjas negras');
sp_definir_atributo_producto(prod_hamaca, 'largo_cm', '280');
sp_definir_atributo_producto(prod_sombrero, 'vueltas', '21');
sp_definir_atributo_producto(prod_jarron, 'alto_cm', '40');

sp_asignar_origen_producto(prod_hamaca, art_maria, tec_telar);
sp_asignar_origen_producto(prod_sombrero, art_carlos, tec_trenzado);
sp_asignar_origen_producto(prod_jarron, art_carlos, tec_barro);

sp_registrar_entrada_inventario(prod_jarron, 8, 'Lote de diciembre - taller Morroa');
sp_registrar_ajuste_inventario(prod_jarron, -1, 'Pieza rota en transporte');

const cli_laura = sp_registrar_cliente('Laura Restrepo', 'laura.restrepo@email.com', '3001234567');
const cli_juan  = sp_registrar_cliente('Juan Galíndez', 'juan.galindez@email.com', '3109876543');

const dir_laura = sp_registrar_direccion_envio(cli_laura, 'Cra 45 #23-10', mun_medellin);
const dir_juan  = sp_registrar_direccion_envio(cli_juan, 'Calle 15 #8-30', mun_sincelejo);

sp_registrar_estado_pedido('Pendiente');
sp_registrar_estado_pedido('Enviado');
sp_registrar_estado_pedido('Entregado');
sp_registrar_estado_pedido('Cancelado');

const mp_tarjeta  = sp_registrar_metodo_pago('Tarjeta de crédito', 'Wompi');
const mp_pse      = sp_registrar_metodo_pago('PSE', 'Wompi');
const mp_efectivo = sp_registrar_metodo_pago('Efectivo', 'Contraentrega');

const ped_asistido = sp_crear_cabecera_pedido(dir_laura);
sp_agregar_item_artesanal(ped_asistido, prod_hamaca, 1);
sp_registrar_pago(ped_asistido, mp_efectivo, 'Aprobado', 250000.00);

sp_agregar_item_carrito(cli_juan, prod_sombrero, 2);
sp_agregar_item_carrito(cli_juan, prod_jarron, 1);
const compra_juan = sp_procesar_compra_artesanal_integral(cli_juan, dir_juan, mp_pse);
print('Compra Juan -> ' + EJSON.stringify(compra_juan));

sp_cambiar_estado_pedido(compra_juan.id_pedido, 'Enviado');
sp_cambiar_estado_pedido(compra_juan.id_pedido, 'Entregado');
sp_registrar_resena(prod_sombrero, cli_juan, 5, 'Excelente acabado, auténtico vueltiao.');

sp_agregar_item_carrito(cli_laura, prod_jarron, 18);
sp_registrar_ajuste_inventario(prod_jarron, -5, 'Conteo físico: faltante');
const compra_fallida = sp_procesar_compra_artesanal_integral(cli_laura, dir_laura, mp_tarjeta);
print('Compra Laura sin stock -> ' + EJSON.stringify(compra_fallida));
sp_vaciar_carrito(cli_laura);

sp_agregar_item_carrito(cli_laura, prod_sombrero, 3);
const compra_cancelada = sp_procesar_compra_artesanal_integral(cli_laura, dir_laura, mp_tarjeta);
sp_cambiar_estado_pedido(compra_cancelada.id_pedido, 'Cancelado');

sp_cambiar_precio_producto(prod_sombrero, 195000.00);

sp_registrar_busqueda_semantica(cli_laura, 'hamaca tejida para regalo', [0.12, -0.08, 0.33]);

print('Datos de prueba cargados.');

db = db.getSiblingDB('artesanias_db');
const BDN = 'artesanias_db';

['admin_artesanias', 'vendedor_artesanias', 'bodega_artesanias'].forEach(u => { if (db.getUser(u)) db.dropUser(u); });
['rol_catalogo_publico', 'rol_gestor_ventas', 'rol_bodega_artesanal', 'rol_admin_artesanias']
    .forEach(r => { if (db.getRole(r)) db.dropRole(r); });

const LEER = c => ({ resource: { db: BDN, collection: c }, actions: ['find'] });
const ANEXAR = c => ({ resource: { db: BDN, collection: c }, actions: ['find', 'insert'] });
const ESCRIBIR = c => ({ resource: { db: BDN, collection: c }, actions: ['find', 'insert', 'update'] });

const COMUNES = [
    ESCRIBIR('contadores'),
    ANEXAR('bitacora_operaciones'), ANEXAR('bitacora_bd'), ANEXAR('registro_consultas'),
    ESCRIBIR('estadisticas_consulta')
];

db.createRole({
    role: 'rol_catalogo_publico',
    privileges: COMUNES.concat([
        LEER('vw_catalogo_activo'), LEER('v_catalogo_artesanal_disponible'), LEER('v_calificacion_productos'),
        LEER('v_resenas_detalle'), LEER('v_ferias_participacion'), LEER('vw_reporte_pedidos_cliente'),
        LEER('municipios'), LEER('metodos_pago'), LEER('estados_pedido'),
        ESCRIBIR('clientes'), ESCRIBIR('productos'), ESCRIBIR('pedidos'),
        ANEXAR('movimientos_inventario'), ANEXAR('alertas_stock'), ANEXAR('auditoria_precios'),
        ANEXAR('resenas'), ANEXAR('busquedas_semanticas')
    ]),
    roles: []
});

db.createRole({
    role: 'rol_gestor_ventas',
    privileges: COMUNES.concat([
        'vw_catalogo_activo', 'vw_reporte_pedidos_cliente', 'v_catalogo_artesanal_disponible', 'v_resumen_ventas_artesanos',
        'v_detalle_pedidos', 'v_ventas_mensuales', 'v_ventas_por_categoria', 'v_ventas_por_destino',
        'v_top_productos_vendidos', 'v_ventas_por_tecnica', 'v_estado_pagos_pedido', 'v_recaudo_por_metodo_pago',
        'v_resumen_clientes', 'v_carritos_activos', 'v_calificacion_productos', 'v_resenas_detalle', 'v_busquedas_clientes'
    ].map(LEER)).concat([
        LEER('municipios'), LEER('metodos_pago'), LEER('estados_pedido'), LEER('resenas'),
        ESCRIBIR('clientes'), ESCRIBIR('productos'), ESCRIBIR('pedidos'),
        ANEXAR('movimientos_inventario'), ANEXAR('alertas_stock'), ANEXAR('auditoria_precios')
    ]),
    roles: []
});

db.createRole({
    role: 'rol_bodega_artesanal',
    privileges: COMUNES.concat([
        'vw_alerta_inventario_critico', 'alertas_stock', 'v_kpi_rotacion_inventario', 'v_kardex_inventario',
        'v_alertas_stock_pendientes', 'v_inventario_por_bodega', 'v_productos_sin_ventas', 'v_historial_precios',
        'v_materias_primas_uso', 'v_perfil_artesanos', 'v_talleres_resumen', 'v_artesanos_por_region'
    ].map(LEER)).concat([
        LEER('categorias'), LEER('materias_primas'), LEER('artesanos'), LEER('tecnicas'),
        ESCRIBIR('productos'), ESCRIBIR('clientes'),
        ANEXAR('movimientos_inventario'), ANEXAR('alertas_stock'), ANEXAR('auditoria_precios')
    ]),
    roles: []
});

const SOLO_INSERCION = ['bitacora_operaciones', 'bitacora_bd', 'registro_consultas', 'auditoria_precios',
                        'auditoria_artesanos', 'movimientos_inventario'];
const NEGOCIO = db.getCollectionInfos({ type: 'collection' }).map(c => c.name)
    .filter(n => SOLO_INSERCION.indexOf(n) < 0);
const VISTAS = db.getCollectionInfos({ type: 'view' }).map(c => c.name);

db.createRole({
    role: 'rol_admin_artesanias',
    privileges: NEGOCIO.map(c => ({ resource: { db: BDN, collection: c }, actions: ['find', 'insert', 'update', 'remove'] }))
        .concat(SOLO_INSERCION.map(ANEXAR))
        .concat(VISTAS.map(LEER)),
    roles: []
});

db.createUser({ user: 'admin_artesanias',    pwd: 'AdminPass123!',    roles: ['rol_admin_artesanias'] });
db.createUser({ user: 'vendedor_artesanias', pwd: 'VendedorPass123!', roles: ['rol_gestor_ventas'] });
db.createUser({ user: 'bodega_artesanias',   pwd: 'BodegaPass123!',   roles: ['rol_bodega_artesanal'] });

print('Roles y usuarios creados.');

db = db.getSiblingDB('artesanias_db');

function mostrar(titulo, datos) {
    print('\n===== ' + titulo + ' =====');
    printjson(datos);
}
const ver = (vista, orden) => db.getCollection(vista).find().sort(orden || {}).toArray();

const idSombrero = db.productos.findOne({ nombre_producto: /^Sombrero/ })._id;
const idJarron   = db.productos.findOne({ nombre_producto: /^Jarrón/ })._id;
const idJuan     = db.clientes.findOne({ correo: 'juan.galindez@email.com' })._id;

mostrar('sp_consultar_catalogo(null)', sp_consultar_catalogo(null));
mostrar('sp_consultar_kardex_producto(jarrón)', sp_consultar_kardex_producto(idJarron));
mostrar('sp_historial_pedidos_cliente(Juan)', sp_historial_pedidos_cliente(idJuan));

mostrar('Productos con su categoría', db.productos.find({},
    { _id: 0, id_producto: '$_id', nombre_producto: 1, nombre_categoria: '$categoria.nombre_categoria', precio_cop: 1 }).toArray());

mostrar('Artesanos con su taller y origen', db.artesanos.find({},
    { _id: 0, nombre_artesano: 1, apellido_artesano: 1, taller_ubicacion: '$taller.ubicacion',
      nombre_municipio: '$municipio_origen.nombre_municipio',
      nombre_departamento: '$municipio_origen.nombre_departamento' }).toArray());

mostrar('Unidades y recaudo por producto (sin cancelados)', db.pedidos.aggregate([
    { $match: { estado: { $ne: 'Cancelado' } } },
    { $unwind: '$detalle' },
    { $group: { _id: '$detalle.nombre_producto', total_unidades_vendidas: { $sum: '$detalle.cantidad' },
                total_recaudado: { $sum: { $multiply: ['$detalle.cantidad', '$detalle.precio_unitario_cop'] } } } },
    { $sort: { total_recaudado: -1 } }
]).toArray());

mostrar('Productos de más de $100.000', db.productos.find({ precio_cop: { $gt: NumberDecimal('100000') } },
    { _id: 0, nombre_producto: 1, precio_cop: 1 }).sort({ precio_cop: -1 }).toArray());

mostrar('Clientes con pedidos entregados', db.pedidos.aggregate([
    { $match: { estado: 'Entregado' } },
    { $group: { _id: '$cliente.id_cliente' } },
    { $lookup: { from: 'clientes', localField: '_id', foreignField: '_id', as: 'c' } },
    { $unwind: '$c' },
    { $project: { _id: 0, nombre_cliente: '$c.nombre_cliente', correo: '$c.correo' } }
]).toArray());

mostrar('Artesanos inscritos en ferias', db.artesanos.find(
    { _id: { $in: db.ferias.distinct('participantes.id_artesano') } },
    { _id: 0, nombre_artesano: 1, apellido_artesano: 1 }).toArray());

mostrar('v_catalogo_artesanal_disponible', ver('v_catalogo_artesanal_disponible', { nombre_producto: 1 }));
mostrar('v_resumen_ventas_artesanos', ver('v_resumen_ventas_artesanos', { total_ventas_cop: -1 }));
mostrar('v_kpi_rotacion_inventario', ver('v_kpi_rotacion_inventario', { indice_rotacion: -1 }));

[
    ['v_detalle_pedidos', { id_pedido: 1, id_detalle: 1 }],
    ['v_ventas_mensuales', { periodo: 1 }],
    ['v_ventas_por_categoria', { total_ventas_cop: -1 }],
    ['v_ventas_por_destino', { total_ventas_cop: -1 }],
    ['v_top_productos_vendidos', { puesto: 1 }],
    ['v_productos_sin_ventas'],
    ['v_ventas_por_tecnica', { total_ventas_cop: -1 }],
    ['v_estado_pagos_pedido', { id_pedido: 1 }],
    ['v_recaudo_por_metodo_pago', { total_recaudado_cop: -1 }],
    ['v_resumen_clientes', { total_comprado_cop: -1 }],
    ['v_carritos_activos'],
    ['v_calificacion_productos', { calificacion_promedio: -1 }],
    ['v_resenas_detalle', { fecha_resena: -1 }],
    ['v_busquedas_clientes', { fecha_busqueda: -1 }],
    ['v_kardex_inventario', { id_producto: 1, fecha_movimiento: 1, id_movimiento: 1 }],
    ['v_alertas_stock_pendientes', { fecha_alerta: 1 }],
    ['v_inventario_por_bodega'],
    ['v_historial_precios', { fecha_cambio: -1 }],
    ['v_materias_primas_uso'],
    ['v_perfil_artesanos'],
    ['v_talleres_resumen'],
    ['v_artesanos_por_region'],
    ['v_ferias_participacion'],
    ['v_uso_procedimientos', { total_consultas: -1 }]
].forEach(([nombre, orden]) => mostrar(nombre, ver(nombre, orden)));

mostrar('vw_resumen_bitacora', ver('vw_resumen_bitacora', { total_operaciones: -1 }));
mostrar('Cambios de productos (UPDATE)', sp_consultar_bitacora('productos', 'UPDATE', null, null)
    .map(b => ({ id_registro: b.id_registro, columnas_modificadas: b.columnas_modificadas, fecha: b.fecha_operacion })));
const pedidoCancelado = db.pedidos.findOne({ estado: 'Cancelado' });
if (pedidoCancelado) {
    mostrar('Historial del pedido cancelado #' + pedidoCancelado._id,
        sp_historial_registro_bitacora('pedidos', pedidoCancelado._id)
            .map(b => ({ operacion: b.operacion, columnas_modificadas: b.columnas_modificadas, fecha: b.fecha_operacion })));
}
