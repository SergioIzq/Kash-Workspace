-- Datos que apuntan a un elemento de otro usuario. Solo lectura: no cambia nada.
-- Sin filas, no hay nada cruzado. Un programado que salga aquí dejará de ejecutarse tras el cambio.
SELECT 'conceptos' AS tabla, 'id_categoria' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM conceptos t JOIN categorias r ON r.id = t.id_categoria WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos' AS tabla, 'id_concepto' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos t JOIN conceptos r ON r.id = t.id_concepto WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos' AS tabla, 'id_persona' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos t JOIN personas r ON r.id = t.id_persona WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos' AS tabla, 'id_cuenta' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos t JOIN cuentas r ON r.id = t.id_cuenta WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos' AS tabla, 'id_forma_pago' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos t JOIN formas_pago r ON r.id = t.id_forma_pago WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos' AS tabla, 'id_proveedor' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos t JOIN proveedores r ON r.id = t.id_proveedor WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos_programados' AS tabla, 'id_concepto' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos_programados t JOIN conceptos r ON r.id = t.id_concepto WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos_programados' AS tabla, 'id_persona' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos_programados t JOIN personas r ON r.id = t.id_persona WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos_programados' AS tabla, 'id_cuenta' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos_programados t JOIN cuentas r ON r.id = t.id_cuenta WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos_programados' AS tabla, 'id_forma_pago' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos_programados t JOIN formas_pago r ON r.id = t.id_forma_pago WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'gastos_programados' AS tabla, 'id_proveedor' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM gastos_programados t JOIN proveedores r ON r.id = t.id_proveedor WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos' AS tabla, 'id_concepto' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos t JOIN conceptos r ON r.id = t.id_concepto WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos' AS tabla, 'id_persona' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos t JOIN personas r ON r.id = t.id_persona WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos' AS tabla, 'id_cuenta' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos t JOIN cuentas r ON r.id = t.id_cuenta WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos' AS tabla, 'id_forma_pago' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos t JOIN formas_pago r ON r.id = t.id_forma_pago WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos' AS tabla, 'id_cliente' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos t JOIN clientes r ON r.id = t.id_cliente WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos_programados' AS tabla, 'id_concepto' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos_programados t JOIN conceptos r ON r.id = t.id_concepto WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos_programados' AS tabla, 'id_persona' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos_programados t JOIN personas r ON r.id = t.id_persona WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos_programados' AS tabla, 'id_cuenta' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos_programados t JOIN cuentas r ON r.id = t.id_cuenta WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos_programados' AS tabla, 'id_forma_pago' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos_programados t JOIN formas_pago r ON r.id = t.id_forma_pago WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'ingresos_programados' AS tabla, 'id_cliente' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM ingresos_programados t JOIN clientes r ON r.id = t.id_cliente WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'traspasos' AS tabla, 'id_cuenta_origen' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM traspasos t JOIN cuentas r ON r.id = t.id_cuenta_origen WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'traspasos' AS tabla, 'id_cuenta_destino' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM traspasos t JOIN cuentas r ON r.id = t.id_cuenta_destino WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'traspasos_programados' AS tabla, 'id_cuenta_origen' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM traspasos_programados t JOIN cuentas r ON r.id = t.id_cuenta_origen WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'traspasos_programados' AS tabla, 'id_cuenta_destino' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM traspasos_programados t JOIN cuentas r ON r.id = t.id_cuenta_destino WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'presupuestos_categoria' AS tabla, 'id_categoria' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM presupuestos_categoria t JOIN categorias r ON r.id = t.id_categoria WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'objetivos_ahorro' AS tabla, 'id_cuenta' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM objetivos_ahorro t JOIN cuentas r ON r.id = t.id_cuenta WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'movimientos_extra' AS tabla, 'id_persona' AS referencia, HEX(t.id_movimiento) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM movimientos_extra t JOIN personas r ON r.id = t.id_persona WHERE r.id_usuario <> t.id_usuario
UNION ALL
SELECT 'banca_cuentas' AS tabla, 'id_cuenta_kash' AS referencia, HEX(t.id) AS fila, HEX(t.id_usuario) AS usuario, HEX(r.id_usuario) AS usuario_referencia
  FROM banca_cuentas t JOIN cuentas r ON r.id = t.id_cuenta_kash WHERE r.id_usuario <> t.id_usuario
ORDER BY tabla, referencia;
