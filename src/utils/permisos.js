const MAPA_PAGINAS = {
  OrdenesCompraInventario: "compras.cargar",
  DashboardGeneral: "dashboard.ver",
  Usuarios: "usuarios.administrar",
  DetalleUsuarios: "usuarios.administrar",
  Permisos: "usuarios.administrar",

  Despachos: "despachos.ver",
  DetalleDespacho: "despachos.ver",
  NuevoDespacho: "despachos.gestionar",
  CargadeDatos: "despachos.gestionar",
  InformesDespacho: "despachos.informes",
  InformesHome: "despachos.informes",
  InformeRutaEspecialConsolidadoView: "despachos.informes",
  InformeRutaTranzabilidad: "despachos.informes",
  DespachosRoldanillo: "despachos.ver",
  DetalleDespachoRoldanillo: "despachos.ver",
  NuevoDespachoRoldanillo: "despachos.gestionar",
  InformesHomeRoldanillo: "despachos.informes",
  InformeRutaTranzabilidadRoldanillo: "despachos.informes",
  InformesDespachoRoldanillo: "despachos.informes",

  BodegasInventario: "inventario.catalogos.bodegas",
  CrearBodegaInventario: "inventario.catalogos.bodegas",
  EditarBodegaInventario: "inventario.catalogos.bodegas",
  UbicacionesInventario: "inventario.catalogos.ubicaciones",
  CrearUbicacionInventario: "inventario.catalogos.ubicaciones",
  EditarUbicacionInventario: "inventario.catalogos.ubicaciones",
  TiposProductoInventario: "inventario.catalogos.tipos_producto",
  CrearTipoProductoInventario: "inventario.catalogos.tipos_producto",
  EditarTipoProductoInventario: "inventario.catalogos.tipos_producto",
  ProductosInventario: "inventario.catalogos.productos",
  CrearProductoInventario: "inventario.catalogos.productos",
  EditarProductoInventario: "inventario.catalogos.productos",
  EmbalajesInventario: "inventario.catalogos.embalajes",
  CrearEmbalajeInventario: "inventario.catalogos.embalajes",
  EditarEmbalajeInventario: "inventario.catalogos.embalajes",
  CodigosBarrasInventario: "inventario.catalogos.codigos_barras",
  CrearCodigoBarrasInventario: "inventario.catalogos.codigos_barras",
  EditarCodigoBarrasInventario: "inventario.catalogos.codigos_barras",

  EntradasInventario: "inventario.entradas.ver",
  DetalleEntradaInventario: "inventario.entradas.ver",
  CrearEntradaInventario: "inventario.entradas.gestionar",
  SalidasInventario: "inventario.operacion.salidas",
  DetalleSalidaInventario: "inventario.operacion.salidas",
  CrearSalidaInventario: "inventario.operacion.salidas",
  TrasladosInventario: "inventario.operacion.traslados",
  CrearTrasladoInventario: "inventario.operacion.traslados",
  EditarTrasladoInventario: "inventario.operacion.traslados",
  AjustesInventario: "inventario.operacion.ajustes",
  CrearAjusteInventario: "inventario.operacion.ajustes",
  InventarioInicial: "inventario.operacion.inicial",
  CrearInventarioInicial: "inventario.operacion.inicial",

  ExistenciasInventario: "inventario.control.existencias",
  MovimientosInventario: "inventario.control.kardex",
  LotesVencimientosInventario: "inventario.control.lotes",
  TiposDocumentoInventario: "inventario.configuracion.tipos_documento",
  CrearTipoDocumentoInventario: "inventario.configuracion.tipos_documento",
  EditarTipoDocumentoInventario: "inventario.configuracion.tipos_documento",
  OperadoresInventario: "inventario.configuracion.operadores",
  CrearOperadorInventario: "inventario.configuracion.operadores",
  EditarOperadorInventario: "inventario.configuracion.operadores",

  OrdenesAlistamientoInventario: "alistamiento.administrar",
  DetalleOrdenAlistamientoInventario: "alistamiento.administrar",
  MisOrdenesAlistamientoInventario: "alistamiento.ejecutar",
  AlistarOrdenInventario: "alistamiento.ejecutar",
  ConteosFisicosInventario: "conteos.administrar",
  CrearConteoFisicoInventario: "conteos.administrar",
  DetalleConteoFisicoInventario: "conteos.administrar",
  AnalisisConteoFisicoInventario: "conteos.administrar",
  AjustesConteoFisicoInventario: "conteos.administrar",
  ConteoBodegaInventario: "conteos.ejecutar",
  ConteosAsignadosInventario: "conteos.ejecutar",
};

export const permisosUsuario = (usuario) => Array.isArray(usuario?.permisos) ? usuario.permisos : [];

export const tienePermiso = (usuario, permiso) => {
  if (!permiso) return true;
  if (usuario?.esAdministrador || Number(usuario?.rol || 0) === 1) return true;
  return permisosUsuario(usuario).includes(permiso);
};

export const permisoDePagina = (pagina) => MAPA_PAGINAS[pagina] || null;

export const puedeAbrirPagina = (usuario, pagina) => tienePermiso(usuario, permisoDePagina(pagina));

export const primeraPaginaPermitida = (usuario) => {
  const candidatas = ["DashboardGeneral", "MisOrdenesAlistamientoInventario", "ConteosAsignadosInventario", "Despachos", "ExistenciasInventario"];
  return candidatas.find((pagina) => puedeAbrirPagina(usuario, pagina)) || "DashboardGeneral";
};
