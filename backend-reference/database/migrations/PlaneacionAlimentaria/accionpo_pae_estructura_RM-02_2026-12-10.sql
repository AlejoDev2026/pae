-- REFERENCIA ESTRUCTURAL PAE / RM-02 - 2026-12-10
-- Origen: exportacion accionpo_pae (6).sql + metadata real de 103 filas.
-- Consolidacion documental: 18 CHECK y 17 motores/cotejamientos omitidos.
-- 85 tablas base, 1 vista. Sin datos. NO IMPORTAR EN PRODUCCION.
-- No es una migracion ni respaldo de datos; no ejecutar sobre una BD existente.
-- Vista conserva DEFINER original; revisar permisos solo en entorno aislado.
-- Revision estatica; restauracion y pruebas funcionales no ejecutadas.

-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 10-12-2026 a las 19:47:22
-- Versión del servidor: 11.4.13-MariaDB-cll-lve
-- Versión de PHP: 8.4.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `accionpo_pae`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `BodegasInventario`
--

CREATE TABLE `BodegasInventario` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CargasExcelDespacho`
--

CREATE TABLE `CargasExcelDespacho` (
  `id` int(11) NOT NULL,
  `idJornada` int(11) DEFAULT NULL,
  `idDespacho` int(11) DEFAULT NULL,
  `nombreArchivo` varchar(255) NOT NULL,
  `hojasDetectadas` int(11) NOT NULL DEFAULT 0,
  `rutasDetectadas` int(11) NOT NULL DEFAULT 0,
  `estado` enum('PROCESANDO','LISTO','ERROR') NOT NULL DEFAULT 'PROCESANDO',
  `mensajeError` text DEFAULT NULL,
  `observacion` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `CategoriasProducto`
--

CREATE TABLE `CategoriasProducto` (
  `id` int(11) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `idEstado` int(11) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ColegiosDespacho`
--

CREATE TABLE `ColegiosDespacho` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) DEFAULT NULL,
  `nombre` varchar(255) NOT NULL,
  `observacion` varchar(255) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `DespachoArchivos`
--

CREATE TABLE `DespachoArchivos` (
  `id` int(11) NOT NULL,
  `idDespacho` int(11) NOT NULL,
  `tipoArchivo` enum('AM','PM','JORNADA_UNICA') NOT NULL,
  `nombreArchivo` varchar(255) NOT NULL,
  `hashArchivo` varchar(100) DEFAULT NULL,
  `hojasDetectadas` int(11) NOT NULL DEFAULT 0,
  `rutasDetectadas` int(11) NOT NULL DEFAULT 0,
  `idEstado` int(11) NOT NULL,
  `mensajeError` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `DespachosInforme`
--

CREATE TABLE `DespachosInforme` (
  `id` int(11) NOT NULL,
  `idJornada` int(11) DEFAULT NULL,
  `codigo` varchar(50) NOT NULL,
  `fechaDespacho` date NOT NULL,
  `fechaConsumoDesde` date DEFAULT NULL,
  `fechaConsumoHasta` date DEFAULT NULL,
  `contrato` varchar(120) DEFAULT NULL,
  `tipoDespacho` varchar(50) DEFAULT 'CLASICO',
  `tipoPeriodo` enum('DIARIO','SEMANAL','MENSUAL') NOT NULL DEFAULT 'DIARIO',
  `descripcion` varchar(150) DEFAULT NULL,
  `idEstado` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `DetalleRutaProducto`
--

CREATE TABLE `DetalleRutaProducto` (
  `id` bigint(20) NOT NULL,
  `idDespacho` int(11) NOT NULL,
  `idDespachoArchivo` int(11) DEFAULT NULL,
  `idCarga` int(11) DEFAULT NULL,
  `idRuta` int(11) NOT NULL,
  `idColegio` int(11) DEFAULT NULL,
  `idSede` int(11) DEFAULT NULL,
  `idProducto` int(11) NOT NULL,
  `productoExcel` varchar(255) DEFAULT NULL,
  `unidadCoberturaExcel` varchar(150) DEFAULT NULL,
  `descripcionMostrada` varchar(350) DEFAULT NULL,
  `consecutivo` int(11) DEFAULT NULL,
  `cantidad` decimal(18,2) NOT NULL DEFAULT 0.00,
  `totalCoberturaRuta` decimal(18,2) NOT NULL DEFAULT 0.00,
  `cajasPacas` decimal(18,2) NOT NULL DEFAULT 0.00,
  `unidades` decimal(18,2) NOT NULL DEFAULT 0.00,
  `observacion` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `EmbalajeCatalogo`
--

CREATE TABLE `EmbalajeCatalogo` (
  `id` int(11) NOT NULL,
  `producto_base` varchar(180) NOT NULL,
  `presentacion` varchar(120) DEFAULT NULL,
  `embalaje` varchar(180) DEFAULT NULL,
  `uni/caja` varchar(50) NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `Estados`
--

CREATE TABLE `Estados` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `GruposProducto`
--

CREATE TABLE `GruposProducto` (
  `id` int(11) NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `idCategoria` int(11) NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioConteoDetalle`
--

CREATE TABLE `InventarioConteoDetalle` (
  `id` int(11) NOT NULL,
  `idSolicitudConteo` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `idLote` int(11) DEFAULT NULL,
  `idBodega` int(11) DEFAULT NULL,
  `idUbicacion` int(11) DEFAULT NULL,
  `cantidadSistema` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadDisponibleSistema` decimal(14,3) DEFAULT NULL,
  `cantidadReservadaSistema` decimal(14,3) DEFAULT NULL,
  `cantidadBloqueadaSistema` decimal(14,3) DEFAULT NULL,
  `cantidadTotalSistema` decimal(14,3) DEFAULT NULL,
  `cantidadFisica` decimal(14,3) NOT NULL DEFAULT 0.000,
  `diferencia` decimal(14,3) NOT NULL DEFAULT 0.000,
  `conteoRealizado` tinyint(1) NOT NULL DEFAULT 0,
  `fechaConteo` datetime DEFAULT NULL,
  `idUsuarioCuenta` int(11) DEFAULT NULL,
  `idOperadorCuenta` int(10) UNSIGNED DEFAULT NULL,
  `tipoDiferencia` enum('PENDIENTE','SIN_DIFERENCIA','SOBRANTE','FALTANTE') DEFAULT NULL,
  `estadoAnalisis` enum('PENDIENTE','VALIDADO','OBSERVADO','AJUSTADO') DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `observacionAnalisis` text DEFAULT NULL,
  `idUsuarioAnaliza` int(11) DEFAULT NULL,
  `fechaAnalisis` datetime DEFAULT NULL,
  `cantidadAjuste` decimal(14,3) DEFAULT NULL,
  `idDocumentoDetalleAjuste` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioConteoHistorial`
--

CREATE TABLE `InventarioConteoHistorial` (
  `id` bigint(20) NOT NULL,
  `idOrdenConteo` int(11) DEFAULT NULL,
  `idSolicitudConteo` int(11) DEFAULT NULL,
  `idDetalleConteo` int(11) DEFAULT NULL,
  `accion` varchar(80) NOT NULL,
  `estadoAnterior` varchar(50) DEFAULT NULL,
  `estadoNuevo` varchar(50) DEFAULT NULL,
  `descripcion` text DEFAULT NULL,
  `datos` longtext DEFAULT NULL,
  `idUsuario` int(11) DEFAULT NULL,
  `idOperador` int(10) UNSIGNED DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioConteoResponsables`
--

CREATE TABLE `InventarioConteoResponsables` (
  `id` int(11) NOT NULL,
  `idSolicitudConteo` int(11) NOT NULL,
  `idOperador` int(10) UNSIGNED NOT NULL,
  `esPrincipal` tinyint(1) NOT NULL DEFAULT 0,
  `puedeFinalizar` tinyint(1) NOT NULL DEFAULT 0,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioDocumentoDetalle`
--

CREATE TABLE `InventarioDocumentoDetalle` (
  `id` int(11) NOT NULL,
  `idDocumento` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `cantidadSolicitada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadProcesada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `unidad` varchar(50) NOT NULL DEFAULT 'UND',
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_inv_doc_det_cantidades` CHECK (`cantidadSolicitada` >= 0 and `cantidadProcesada` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioDocumentoDetalleLotes`
--

CREATE TABLE `InventarioDocumentoDetalleLotes` (
  `id` int(11) NOT NULL,
  `idDocumentoDetalle` int(11) NOT NULL,
  `idLote` int(11) DEFAULT NULL,
  `idBodega` int(11) NOT NULL,
  `idUbicacion` int(11) DEFAULT NULL,
  `cantidad` decimal(14,3) NOT NULL DEFAULT 0.000,
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  CONSTRAINT `chk_inv_doc_det_lote_cantidad` CHECK (`cantidad` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioDocumentos`
--

CREATE TABLE `InventarioDocumentos` (
  `id` int(11) NOT NULL,
  `idTipoDocumento` int(11) NOT NULL,
  `idUsuarioRegistro` int(11) DEFAULT NULL,
  `idOperador` int(10) UNSIGNED DEFAULT NULL,
  `consecutivo` varchar(80) NOT NULL,
  `fechaDocumento` date NOT NULL,
  `idResponsable` int(11) DEFAULT NULL,
  `idOperadorAsignado` int(11) DEFAULT NULL,
  `idEstado` int(11) DEFAULT NULL,
  `idDespachoInforme` int(11) DEFAULT NULL,
  `tipoOrigen` varchar(50) DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `estadoProceso` enum('BORRADOR','FINALIZADA','ANULADA') NOT NULL DEFAULT 'BORRADOR',
  `fechaFinalizacion` datetime DEFAULT NULL,
  `idUsuarioFinaliza` int(11) DEFAULT NULL,
  `idBodegaOrigen` int(11) DEFAULT NULL,
  `idUbicacionOrigen` int(11) DEFAULT NULL,
  `idBodegaDestino` int(11) DEFAULT NULL,
  `idUbicacionDestino` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioEntradaCompra`
--

CREATE TABLE `InventarioEntradaCompra` (
  `idDocumento` int(11) NOT NULL,
  `idOrdenCompra` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioEntradaCompraDetalle`
--

CREATE TABLE `InventarioEntradaCompraDetalle` (
  `idDocumentoDetalle` int(11) NOT NULL,
  `idDocumento` int(11) NOT NULL,
  `idOrdenCompraDetalle` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioExistencias`
--

CREATE TABLE `InventarioExistencias` (
  `id` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `idLote` int(11) DEFAULT NULL,
  `idBodega` int(11) NOT NULL,
  `idUbicacion` int(11) DEFAULT NULL,
  `cantidadDisponible` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadReservada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadBloqueada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_existencia_cantidades` CHECK (`cantidadDisponible` >= 0 and `cantidadReservada` >= 0 and `cantidadBloqueada` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioLotes`
--

CREATE TABLE `InventarioLotes` (
  `id` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `lote` varchar(120) NOT NULL,
  `fechaFabricacion` date DEFAULT NULL,
  `fechaVencimiento` date DEFAULT NULL,
  `fechaIngreso` date DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioMovimientos`
--

CREATE TABLE `InventarioMovimientos` (
  `id` bigint(20) NOT NULL,
  `idDocumento` int(11) DEFAULT NULL,
  `idDocumentoDetalle` int(11) DEFAULT NULL,
  `idProducto` int(11) NOT NULL,
  `idLote` int(11) DEFAULT NULL,
  `idBodega` int(11) NOT NULL,
  `idUbicacion` int(11) DEFAULT NULL,
  `tipoMovimiento` varchar(60) NOT NULL,
  `cantidad` decimal(14,3) NOT NULL DEFAULT 0.000,
  `saldoAnterior` decimal(14,3) NOT NULL DEFAULT 0.000,
  `saldoNuevo` decimal(14,3) NOT NULL DEFAULT 0.000,
  `idUsuario` int(11) DEFAULT NULL,
  `fechaMovimiento` datetime NOT NULL DEFAULT current_timestamp(),
  `observacion` text DEFAULT NULL,
  `idUsuarioRegistro` int(11) DEFAULT NULL,
  `idOperador` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOperadores`
--

CREATE TABLE `InventarioOperadores` (
  `id` int(10) UNSIGNED NOT NULL,
  `idUsuario` int(11) DEFAULT NULL,
  `codigo` varchar(50) DEFAULT NULL,
  `tipoDocumento` varchar(30) NOT NULL DEFAULT 'CC',
  `documento` varchar(50) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `apellido` varchar(120) DEFAULT NULL,
  `nombreCompleto` varchar(250) DEFAULT NULL,
  `telefono` varchar(50) DEFAULT NULL,
  `correo` varchar(150) DEFAULT NULL,
  `cargo` varchar(80) NOT NULL DEFAULT 'OPERADOR',
  `usuario` varchar(80) DEFAULT NULL,
  `clave` varchar(255) DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamiento`
--

CREATE TABLE `InventarioOrdenesAlistamiento` (
  `id` int(11) NOT NULL,
  `consecutivo` varchar(80) NOT NULL,
  `idDespachoInforme` int(11) NOT NULL,
  `tipoInforme` varchar(60) NOT NULL DEFAULT 'TOTAL_JORNADA_CONTRATO',
  `alcance` varchar(30) NOT NULL DEFAULT 'TODAS',
  `hashFuente` char(64) NOT NULL,
  `idEstadoAlistamiento` int(11) NOT NULL,
  `idEstadoLogistica` int(11) NOT NULL,
  `idOperadorAsignado` int(10) UNSIGNED DEFAULT NULL,
  `idUsuarioRegistro` int(11) DEFAULT NULL,
  `idUsuarioUltimaAsignacion` int(11) DEFAULT NULL,
  `fechaGeneracion` datetime NOT NULL DEFAULT current_timestamp(),
  `fechaUltimaAsignacion` datetime DEFAULT NULL,
  `fechaInicioAlistamiento` datetime DEFAULT NULL,
  `fechaFinalizacionAlistamiento` datetime DEFAULT NULL,
  `fechaPrimerEnvioLogistica` datetime DEFAULT NULL,
  `fechaUltimoEnvioLogistica` datetime DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `versionRegistro` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_inv_oa_fuente` CHECK (`tipoInforme` = 'TOTAL_JORNADA_CONTRATO' and `alcance` = 'TODAS')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamientoAsignaciones`
--

CREATE TABLE `InventarioOrdenesAlistamientoAsignaciones` (
  `id` bigint(20) NOT NULL,
  `idOrdenAlistamiento` int(11) NOT NULL,
  `idOperador` int(10) UNSIGNED NOT NULL,
  `idUsuarioAsigna` int(11) DEFAULT NULL,
  `estadoAsignacion` enum('ASIGNADA','EN_PROCESO','FINALIZADA','REASIGNADA','CANCELADA') NOT NULL DEFAULT 'ASIGNADA',
  `esAsignacionActiva` tinyint(1) GENERATED ALWAYS AS (case when `estadoAsignacion` in ('ASIGNADA','EN_PROCESO') then 1 else NULL end) STORED,
  `fechaAsignacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fechaInicio` datetime DEFAULT NULL,
  `fechaCierre` datetime DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamientoDetalle`
--

CREATE TABLE `InventarioOrdenesAlistamientoDetalle` (
  `id` bigint(20) NOT NULL,
  `idOrdenAlistamiento` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `codigoProductoSnapshot` varchar(30) NOT NULL,
  `productoSnapshot` varchar(255) NOT NULL,
  `categoriaSnapshot` varchar(150) DEFAULT NULL,
  `unidadSnapshot` varchar(150) NOT NULL DEFAULT 'UND',
  `presentacionSnapshot` varchar(150) DEFAULT NULL,
  `embalajeSnapshot` varchar(255) DEFAULT NULL,
  `uniCajaSnapshot` decimal(14,3) DEFAULT NULL,
  `pacSolicitado` decimal(14,3) NOT NULL DEFAULT 0.000,
  `undSolicitado` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadSolicitada` decimal(14,3) NOT NULL,
  `cantidadReservada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadAlistada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadEnviada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadPendiente` decimal(14,3) GENERATED ALWAYS AS (greatest(`cantidadSolicitada` - `cantidadAlistada`,0)) STORED,
  `cantidadExcedente` decimal(14,3) GENERATED ALWAYS AS (greatest(`cantidadAlistada` - `cantidadSolicitada`,0)) STORED,
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_inv_oa_det_cantidades` CHECK (`cantidadSolicitada` > 0 and `cantidadReservada` >= 0 and `cantidadAlistada` >= 0 and `cantidadEnviada` >= 0 and `cantidadAlistada` <= `cantidadReservada` and `cantidadEnviada` <= `cantidadAlistada`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamientoEnvioDetalle`
--

CREATE TABLE `InventarioOrdenesAlistamientoEnvioDetalle` (
  `id` bigint(20) NOT NULL,
  `idEnvio` bigint(20) NOT NULL,
  `idDetalleOrden` bigint(20) NOT NULL,
  `idReservaAlistamiento` bigint(20) NOT NULL,
  `idDocumentoDetalle` int(11) NOT NULL,
  `idDocumentoDetalleLote` int(11) NOT NULL,
  `cantidadEnviada` decimal(14,3) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  CONSTRAINT `chk_inv_oa_env_det_cantidad` CHECK (`cantidadEnviada` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamientoEnvios`
--

CREATE TABLE `InventarioOrdenesAlistamientoEnvios` (
  `id` bigint(20) NOT NULL,
  `consecutivo` varchar(80) NOT NULL,
  `idOrdenAlistamiento` int(11) NOT NULL,
  `idDocumentoInventario` int(11) NOT NULL,
  `idBodegaOrigen` int(11) NOT NULL,
  `estadoEnvio` enum('BORRADOR','EN_LOGISTICA','ANULADO') NOT NULL DEFAULT 'BORRADOR',
  `cantidadTotal` decimal(14,3) NOT NULL DEFAULT 0.000,
  `idUsuarioGenera` int(11) DEFAULT NULL,
  `fechaGeneracion` datetime NOT NULL DEFAULT current_timestamp(),
  `fechaEnvioLogistica` datetime DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_inv_oa_envio_cantidad` CHECK (`cantidadTotal` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamientoHistorial`
--

CREATE TABLE `InventarioOrdenesAlistamientoHistorial` (
  `id` bigint(20) NOT NULL,
  `idOrdenAlistamiento` int(11) NOT NULL,
  `idDetalleOrden` bigint(20) DEFAULT NULL,
  `idAsignacion` bigint(20) DEFAULT NULL,
  `idReservaAlistamiento` bigint(20) DEFAULT NULL,
  `idEnvio` bigint(20) DEFAULT NULL,
  `idMovimientoInventario` bigint(20) DEFAULT NULL,
  `evento` varchar(60) NOT NULL,
  `idEstadoAlistamientoAnterior` int(11) DEFAULT NULL,
  `idEstadoAlistamientoNuevo` int(11) DEFAULT NULL,
  `idEstadoLogisticaAnterior` int(11) DEFAULT NULL,
  `idEstadoLogisticaNuevo` int(11) DEFAULT NULL,
  `cantidad` decimal(14,3) DEFAULT NULL,
  `idUsuario` int(11) DEFAULT NULL,
  `idOperador` int(10) UNSIGNED DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `datos` longtext DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesAlistamientoReservas`
--

CREATE TABLE `InventarioOrdenesAlistamientoReservas` (
  `id` bigint(20) NOT NULL,
  `idDetalleOrden` bigint(20) NOT NULL,
  `idExistencia` int(11) NOT NULL,
  `idBodega` int(11) NOT NULL,
  `idUbicacion` int(11) DEFAULT NULL,
  `idLote` int(11) DEFAULT NULL,
  `cantidadReservada` decimal(14,3) NOT NULL,
  `cantidadAlistada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadLiberada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `cantidadEnviada` decimal(14,3) NOT NULL DEFAULT 0.000,
  `saldoReserva` decimal(14,3) GENERATED ALWAYS AS (`cantidadReservada` - `cantidadLiberada` - `cantidadEnviada`) STORED,
  `estadoReserva` enum('RESERVADA','ALISTAMIENTO_PARCIAL','ALISTADA','LIBERADA','EN_LOGISTICA','CANCELADA') NOT NULL DEFAULT 'RESERVADA',
  `idUsuarioReserva` int(11) DEFAULT NULL,
  `idUsuarioActualiza` int(11) DEFAULT NULL,
  `versionRegistro` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_inv_oa_res_cantidades` CHECK (`cantidadReservada` > 0 and `cantidadAlistada` >= 0 and `cantidadLiberada` >= 0 and `cantidadEnviada` >= 0 and `cantidadAlistada` + `cantidadLiberada` <= `cantidadReservada` and `cantidadEnviada` <= `cantidadAlistada` and `cantidadEnviada` + `cantidadLiberada` <= `cantidadReservada`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesCompra`
--

CREATE TABLE `InventarioOrdenesCompra` (
  `id` int(11) NOT NULL,
  `empresa` varchar(255) NOT NULL,
  `nitEmpresa` varchar(30) NOT NULL,
  `direccionEmpresa` varchar(255) NOT NULL,
  `tipoDocumento` varchar(30) NOT NULL,
  `numero` varchar(80) NOT NULL,
  `estadoOrigen` varchar(60) NOT NULL,
  `fecha` date NOT NULL,
  `vencimiento` date NOT NULL,
  `impresion` varchar(150) NOT NULL,
  `proveedor` varchar(255) NOT NULL,
  `nitProveedor` varchar(30) NOT NULL,
  `telefono` varchar(80) NOT NULL,
  `ciudad` varchar(120) NOT NULL,
  `observacion` text NOT NULL,
  `subtotal` decimal(18,2) NOT NULL,
  `descuento` decimal(18,2) NOT NULL,
  `subtotalDescuento` decimal(18,2) NOT NULL,
  `iva` decimal(18,2) NOT NULL,
  `retefuente` decimal(18,2) NOT NULL,
  `reteica` decimal(18,2) NOT NULL,
  `reteiva` decimal(18,2) NOT NULL,
  `retecree` decimal(18,2) NOT NULL,
  `total` decimal(18,2) NOT NULL,
  `archivoNombre` varchar(255) NOT NULL,
  `archivoHash` char(64) NOT NULL,
  `archivoContenido` mediumblob NOT NULL,
  `idUsuarioRegistro` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesCompraDetalle`
--

CREATE TABLE `InventarioOrdenesCompraDetalle` (
  `id` int(11) NOT NULL,
  `idOrdenCompra` int(11) NOT NULL,
  `renglon` int(11) NOT NULL,
  `filaArchivo` int(11) NOT NULL,
  `codigo` varchar(80) NOT NULL,
  `ubicacionOrigen` varchar(80) NOT NULL,
  `descripcion` varchar(500) NOT NULL,
  `costo` decimal(18,2) NOT NULL,
  `peso` decimal(18,3) NOT NULL,
  `cantidad` decimal(18,3) NOT NULL,
  `valorUnitario` decimal(18,2) NOT NULL,
  `valorTotal` decimal(18,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioOrdenesConteo`
--

CREATE TABLE `InventarioOrdenesConteo` (
  `id` int(11) NOT NULL,
  `codigo` varchar(80) NOT NULL,
  `nombre` varchar(180) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `fechaCorte` datetime NOT NULL,
  `fechaInicio` datetime DEFAULT NULL,
  `fechaLimite` datetime DEFAULT NULL,
  `tipoConteo` enum('CIEGO','GUIADO') NOT NULL DEFAULT 'CIEGO',
  `estadoProceso` enum('BORRADOR','PROGRAMADA','ABIERTA','EN_CONTEO','EN_ANALISIS','FINALIZADA','ANULADA') NOT NULL DEFAULT 'BORRADOR',
  `mostrarResultadoBodegas` tinyint(1) NOT NULL DEFAULT 0,
  `fechaInicioAnalisis` datetime DEFAULT NULL,
  `fechaFinalizacionAnalisis` datetime DEFAULT NULL,
  `fechaPublicacionResultados` datetime DEFAULT NULL,
  `idUsuarioRegistro` int(11) DEFAULT NULL,
  `idUsuarioAnaliza` int(11) DEFAULT NULL,
  `idUsuarioFinaliza` int(11) DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `InventarioSolicitudesConteo`
--

CREATE TABLE `InventarioSolicitudesConteo` (
  `id` int(11) NOT NULL,
  `idOrdenConteo` int(11) DEFAULT NULL,
  `codigo` varchar(80) NOT NULL,
  `origenConteo` enum('ORDEN','EXTRAORDINARIO') DEFAULT NULL,
  `fechaSolicitud` date NOT NULL,
  `fechaCorteAplicada` datetime DEFAULT NULL,
  `fechaInicioConteo` datetime DEFAULT NULL,
  `fechaUltimoGuardado` datetime DEFAULT NULL,
  `fechaEnvio` datetime DEFAULT NULL,
  `fechaRevision` datetime DEFAULT NULL,
  `fechaFinalizacion` datetime DEFAULT NULL,
  `idResponsable` int(11) DEFAULT NULL,
  `idOperadorAsignado` int(11) DEFAULT NULL,
  `idBodega` int(11) DEFAULT NULL,
  `idEstado` int(11) DEFAULT NULL,
  `estadoProceso` enum('PENDIENTE','EN_PROCESO','ENVIADO','DEVUELTO','APROBADO','FINALIZADO','ANULADO') DEFAULT NULL,
  `observacion` text DEFAULT NULL,
  `observacionRevision` text DEFAULT NULL,
  `numeroRevision` int(11) NOT NULL DEFAULT 0,
  `resultadoVisible` tinyint(1) NOT NULL DEFAULT 0,
  `idDocumentoAjuste` int(11) DEFAULT NULL,
  `ajusteGenerado` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `idUsuarioRegistro` int(11) DEFAULT NULL,
  `idOperador` int(10) UNSIGNED DEFAULT NULL,
  `idUsuarioRevisa` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `JornadasDespacho`
--

CREATE TABLE `JornadasDespacho` (
  `id` int(11) NOT NULL,
  `fecha` date NOT NULL,
  `descripcion` varchar(150) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `idEstado` int(11) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `parametros`
--

CREATE TABLE `parametros` (
  `id` int(11) NOT NULL,
  `parametro` varchar(120) NOT NULL,
  `color` varchar(10) NOT NULL,
  `tipoParametro` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `Permisos`
--

CREATE TABLE `Permisos` (
  `id` int(11) NOT NULL,
  `codigo` varchar(100) NOT NULL,
  `modulo` varchar(60) NOT NULL,
  `accion` varchar(40) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionCoberturas`
--

CREATE TABLE `PlaneacionCoberturas` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `sedeId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `grupoBeneficiarioId` int(10) UNSIGNED NOT NULL,
  `cantidad` int(10) UNSIGNED NOT NULL,
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionCoberturasHistorial`
--

CREATE TABLE `PlaneacionCoberturasHistorial` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `coberturaId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `sedeId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `grupoBeneficiarioId` int(10) UNSIGNED NOT NULL,
  `cantidadAnterior` int(10) UNSIGNED DEFAULT NULL,
  `cantidadNueva` int(10) UNSIGNED NOT NULL,
  `versionAnterior` int(10) UNSIGNED DEFAULT NULL,
  `versionNueva` int(10) UNSIGNED NOT NULL,
  `accion` enum('CREACION','ACTUALIZACION') NOT NULL,
  `origen` enum('MANUAL','IMPORTACION') NOT NULL,
  `motivo` varchar(500) NOT NULL,
  `usuarioId` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionDepartamentos`
--

CREATE TABLE `PlaneacionDepartamentos` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigoDane` char(2) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionGruposBeneficiarios`
--

CREATE TABLE `PlaneacionGruposBeneficiarios` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionIngredientes`
--

CREATE TABLE `PlaneacionIngredientes` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(180) NOT NULL,
  `nombreNormalizado` varchar(180) NOT NULL,
  `grupoProductoId` int(11) NOT NULL,
  `unidadBaseId` int(10) UNSIGNED NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionIngredientesEquivalencias`
--

CREATE TABLE `PlaneacionIngredientesEquivalencias` (
  `id` int(10) UNSIGNED NOT NULL,
  `ingredienteId` int(10) UNSIGNED NOT NULL,
  `presentacionId` int(10) UNSIGNED NOT NULL,
  `productoId` int(11) NOT NULL,
  `unidadSalidaId` int(10) UNSIGNED NOT NULL,
  `tipoCantidadSalida` enum('ENTERA','DECIMAL') NOT NULL,
  `cantidadSalidaPorPresentacion` decimal(20,9) NOT NULL DEFAULT 1.000000000,
  `factorEspecialBase` decimal(20,9) DEFAULT NULL,
  `justificacionFactor` varchar(500) DEFAULT NULL,
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `cancelada` tinyint(1) NOT NULL DEFAULT 0,
  `vigenciaDesde` date NOT NULL,
  `vigenciaHasta` date DEFAULT NULL,
  `canceladaAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionInstitucionesEducativas`
--

CREATE TABLE `PlaneacionInstitucionesEducativas` (
  `id` int(10) UNSIGNED NOT NULL,
  `municipioId` int(10) UNSIGNED NOT NULL,
  `codigoDane` char(12) DEFAULT NULL,
  `nombre` varchar(200) NOT NULL,
  `tipoZona` enum('RURAL','URBANO') NOT NULL,
  `direccion` varchar(250) DEFAULT NULL,
  `telefono` varchar(40) DEFAULT NULL,
  `correoInstitucional` varchar(160) DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionModalidadesAlimentarias`
--

CREATE TABLE `PlaneacionModalidadesAlimentarias` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionMunicipios`
--

CREATE TABLE `PlaneacionMunicipios` (
  `id` int(10) UNSIGNED NOT NULL,
  `departamentoId` int(10) UNSIGNED NOT NULL,
  `codigoDane` char(5) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionPreparaciones`
--

CREATE TABLE `PlaneacionPreparaciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(180) NOT NULL,
  `nombreNormalizado` varchar(180) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionPreparacionesProductos`
--

CREATE TABLE `PlaneacionPreparacionesProductos` (
  `id` int(10) UNSIGNED NOT NULL,
  `preparacionId` int(10) UNSIGNED NOT NULL,
  `productoId` int(11) NOT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionPresentaciones`
--

CREATE TABLE `PlaneacionPresentaciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `nombreNormalizado` varchar(160) NOT NULL,
  `cantidadContenido` decimal(20,9) NOT NULL,
  `unidadMedidaId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProductosUnidadesGramaje`
--

CREATE TABLE `PlaneacionProductosUnidadesGramaje` (
  `productoId` int(11) NOT NULL,
  `unidadMedidaId` int(10) UNSIGNED NOT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaCiclos`
--

CREATE TABLE `PlaneacionProgramaCiclos` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `duracion` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaCiclosMenus`
--

CREATE TABLE `PlaneacionProgramaCiclosMenus` (
  `id` int(10) UNSIGNED NOT NULL,
  `cicloId` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `posicion` int(10) UNSIGNED NOT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `menuModalidadId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `retiradoAt` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaDepartamentos`
--

CREATE TABLE `PlaneacionProgramaDepartamentos` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `departamentoId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `createdBy` int(10) UNSIGNED DEFAULT NULL,
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `updatedBy` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaGramajes`
--

CREATE TABLE `PlaneacionProgramaGramajes` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `grupoBeneficiarioId` int(10) UNSIGNED NOT NULL,
  `preparacionId` int(10) UNSIGNED NOT NULL,
  `productoId` int(11) NOT NULL,
  `cantidadBrutaPorBeneficiario` decimal(20,9) DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PlaneacionProgramaGramajes_cantidad` CHECK (`cantidadBrutaPorBeneficiario` is null or `cantidadBrutaPorBeneficiario` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaInstituciones`
--

CREATE TABLE `PlaneacionProgramaInstituciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `institucionId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `vinculadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMenus`
--

CREATE TABLE `PlaneacionProgramaMenus` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED DEFAULT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED DEFAULT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PPMenu_contexto_historico_completo` CHECK (`programaModalidadId` is null and `modalidadId` is null or `programaModalidadId` is not null and `modalidadId` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMenusModalidades`
--

CREATE TABLE `PlaneacionProgramaMenusModalidades` (
  `id` int(10) UNSIGNED NOT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `origenMigracion` tinyint(1) NOT NULL DEFAULT 0,
  `asociadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PPMenuModalidad_vigencia` CHECK (`estado` = 1 and `vigente` is not null and `vigente` = 1 and `desvinculadoAt` is null or `estado` = 0 and `vigente` is null and (`desvinculadoAt` is not null or `origenMigracion` = 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMenusPreparaciones`
--

CREATE TABLE `PlaneacionProgramaMenusPreparaciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED DEFAULT NULL,
  `programaModalidadPreparacionId` int(10) UNSIGNED DEFAULT NULL,
  `preparacionId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  CONSTRAINT `chk_PPMenuPreparacion_contexto_historico_completo` CHECK (`programaModalidadId` is null and `programaModalidadPreparacionId` is null or `programaModalidadId` is not null and `programaModalidadPreparacionId` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMenusPreparacionesConfirmaciones`
--

CREATE TABLE `PlaneacionProgramaMenusPreparacionesConfirmaciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `menuPreparacionId` int(10) UNSIGNED NOT NULL,
  `menuModalidadId` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `confirmadaAt` datetime NOT NULL DEFAULT current_timestamp(),
  `confirmadaBy` int(11) DEFAULT NULL,
  `observacion` varchar(500) DEFAULT NULL,
  `anuladaAt` datetime DEFAULT NULL,
  `anuladaBy` int(11) DEFAULT NULL,
  `motivoAnulacion` varchar(500) DEFAULT NULL,
  `configuracionHash` char(64) NOT NULL,
  `configuracionConfirmada` longtext NOT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PPMenuPrepConfirmacion_vigencia` CHECK (`estado` = 1 and `vigente` is not null and `vigente` = 1 and `anuladaAt` is null and `motivoAnulacion` is null or `estado` = 0 and `vigente` is null and `anuladaAt` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMenusPreparacionesGramajes`
--

CREATE TABLE `PlaneacionProgramaMenusPreparacionesGramajes` (
  `id` int(10) UNSIGNED NOT NULL,
  `gramajeOrigenId` int(10) UNSIGNED DEFAULT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `menuPreparacionId` int(10) UNSIGNED NOT NULL,
  `menuPreparacionProductoId` int(10) UNSIGNED NOT NULL,
  `productoId` int(11) NOT NULL,
  `menuModalidadId` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `programaModalidadGrupoId` int(10) UNSIGNED NOT NULL,
  `grupoBeneficiarioId` int(10) UNSIGNED NOT NULL,
  `cantidadBrutaPorBeneficiario` decimal(20,9) DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PPMenuPrepGramaje_cantidad` CHECK (`cantidadBrutaPorBeneficiario` is null or `cantidadBrutaPorBeneficiario` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMenusPreparacionesProductos`
--

CREATE TABLE `PlaneacionProgramaMenusPreparacionesProductos` (
  `id` int(10) UNSIGNED NOT NULL,
  `menuPreparacionId` int(10) UNSIGNED NOT NULL,
  `menuId` int(10) UNSIGNED NOT NULL,
  `productoId` int(11) NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `origenMigracion` tinyint(1) NOT NULL DEFAULT 0,
  `agregadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `retiradoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PPMenuPrepProducto_vigencia` CHECK (`estado` = 1 and `vigente` is not null and `vigente` = 1 and `retiradoAt` is null or `estado` = 0 and `vigente` is null and (`retiradoAt` is not null or `origenMigracion` = 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaModalidades`
--

CREATE TABLE `PlaneacionProgramaModalidades` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `vinculadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaModalidadGrupoRangosEdad`
--

CREATE TABLE `PlaneacionProgramaModalidadGrupoRangosEdad` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaModalidadGrupoId` int(10) UNSIGNED NOT NULL,
  `edadMinima` smallint(5) UNSIGNED NOT NULL,
  `edadMaxima` smallint(5) UNSIGNED NOT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaModalidadGruposBeneficiarios`
--

CREATE TABLE `PlaneacionProgramaModalidadGruposBeneficiarios` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `grupoBeneficiarioId` int(10) UNSIGNED NOT NULL,
  `grupoCodigo` varchar(40) NOT NULL,
  `grupoNombre` varchar(160) NOT NULL,
  `vigenciaDesde` date NOT NULL,
  `vigenciaHasta` date DEFAULT NULL,
  `fechaReferenciaEdad` date NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `cancelada` tinyint(1) NOT NULL DEFAULT 0,
  `vigente` tinyint(1) DEFAULT 1,
  `configuradoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `cerradoAt` datetime DEFAULT NULL,
  `canceladaAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaModalidadPreparaciones`
--

CREATE TABLE `PlaneacionProgramaModalidadPreparaciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaModalidadId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `modalidadId` int(10) UNSIGNED NOT NULL,
  `preparacionId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `vinculadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaMunicipios`
--

CREATE TABLE `PlaneacionProgramaMunicipios` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `municipioId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `createdBy` int(10) UNSIGNED DEFAULT NULL,
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `updatedBy` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramas`
--

CREATE TABLE `PlaneacionProgramas` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `anioEscolar` smallint(5) UNSIGNED NOT NULL,
  `fechaInicio` date NOT NULL,
  `fechaFin` date NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_PlaneacionProgramas_estado` CHECK (`estado` in (0,1)),
  CONSTRAINT `chk_PlaneacionProgramas_fechas` CHECK (`fechaFin` >= `fechaInicio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionProgramaSedes`
--

CREATE TABLE `PlaneacionProgramaSedes` (
  `id` int(10) UNSIGNED NOT NULL,
  `programaInstitucionId` int(10) UNSIGNED NOT NULL,
  `programaId` int(10) UNSIGNED NOT NULL,
  `institucionId` int(10) UNSIGNED NOT NULL,
  `sedeId` int(10) UNSIGNED NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `vinculadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionSedesEducativas`
--

CREATE TABLE `PlaneacionSedesEducativas` (
  `id` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(200) NOT NULL,
  `codigoDane` varchar(50) DEFAULT NULL COMMENT 'Codigo Dane suministrado por la fuente; preservar texto original',
  `codigoInterface` varchar(50) DEFAULT NULL COMMENT 'Codigo Interface suministrado por la fuente; preservar texto original',
  `municipioId` int(10) UNSIGNED NOT NULL,
  `tipoZona` enum('RURAL','URBANO') NOT NULL,
  `direccion` varchar(250) DEFAULT NULL,
  `telefono` varchar(40) DEFAULT NULL,
  `contacto` varchar(160) DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionSedesInstituciones`
--

CREATE TABLE `PlaneacionSedesInstituciones` (
  `id` int(10) UNSIGNED NOT NULL,
  `sedeId` int(10) UNSIGNED NOT NULL,
  `institucionId` int(10) UNSIGNED NOT NULL,
  `fechaInicio` date NOT NULL,
  `fechaFin` date DEFAULT NULL,
  `motivoCambio` varchar(500) DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  CONSTRAINT `chk_planeacion_sede_institucion_fechas` CHECK (`fechaFin` is null or `fechaFin` >= `fechaInicio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `PlaneacionUnidadesMedida`
--

CREATE TABLE `PlaneacionUnidadesMedida` (
  `id` int(10) UNSIGNED NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `simbolo` varchar(20) NOT NULL,
  `dimension` enum('MASA','VOLUMEN','CANTIDAD') NOT NULL,
  `factorBase` decimal(20,9) NOT NULL,
  `esUnidadBase` tinyint(1) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ProductosCatalogo`
--

CREATE TABLE `ProductosCatalogo` (
  `id` int(11) NOT NULL,
  `codigo` varchar(30) NOT NULL,
  `descripcion` varchar(255) NOT NULL,
  `idGrupo` int(11) NOT NULL,
  `idEmbalaje` int(11) DEFAULT NULL,
  `observacion` varchar(255) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `idEstado` int(11) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ProductosCodigosBarras`
--

CREATE TABLE `ProductosCodigosBarras` (
  `id` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `codigoBarras` varchar(100) NOT NULL,
  `tipoCodigo` varchar(50) NOT NULL DEFAULT 'UNIDAD',
  `principal` tinyint(1) NOT NULL DEFAULT 0,
  `observacion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ProductosInventarioConfig`
--

CREATE TABLE `ProductosInventarioConfig` (
  `id` int(11) NOT NULL,
  `idProducto` int(11) NOT NULL,
  `idTipoProductoInventario` int(11) DEFAULT NULL,
  `manejaLote` tinyint(1) NOT NULL DEFAULT 1,
  `manejaVencimiento` tinyint(1) NOT NULL DEFAULT 1,
  `stockMinimo` decimal(14,3) NOT NULL DEFAULT 0.000,
  `stockMaximo` decimal(14,3) DEFAULT NULL,
  `unidadBaseInventario` varchar(50) NOT NULL DEFAULT 'UND',
  `observacion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `Roles`
--

CREATE TABLE `Roles` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `color` varchar(10) NOT NULL DEFAULT '#1D4ED8',
  `esAdministrador` tinyint(1) NOT NULL DEFAULT 0,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RolesPermisos`
--

CREATE TABLE `RolesPermisos` (
  `idRol` int(11) NOT NULL,
  `idPermiso` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RutasAgrupadas`
--

CREATE TABLE `RutasAgrupadas` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(255) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `estado` tinyint(4) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RutasAgrupadasColegios`
--

CREATE TABLE `RutasAgrupadasColegios` (
  `id` int(11) NOT NULL,
  `idRutaAgrupada` int(11) NOT NULL,
  `codigoColegio` varchar(50) NOT NULL,
  `nombreColegio` varchar(255) DEFAULT NULL,
  `direccion` varchar(255) DEFAULT NULL,
  `estado` tinyint(4) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `RutasDespacho`
--

CREATE TABLE `RutasDespacho` (
  `id` int(11) NOT NULL,
  `idDespacho` int(11) NOT NULL,
  `idJornada` int(11) NOT NULL,
  `nombreRuta` varchar(100) NOT NULL,
  `ordenRuta` int(11) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `idEstado` int(11) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `SedesDespacho`
--

CREATE TABLE `SedesDespacho` (
  `id` int(11) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `codigo` varchar(50) DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `TiposDocumentoInventario`
--

CREATE TABLE `TiposDocumentoInventario` (
  `id` int(11) NOT NULL,
  `codigo` varchar(60) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `naturaleza` enum('ENTRADA','SALIDA','TRASLADO','AJUSTE','INVENTARIO_INICIAL','NEUTRO') NOT NULL DEFAULT 'ENTRADA',
  `tipoMovimiento` varchar(40) NOT NULL DEFAULT 'ENTRADA',
  `afectaInventario` tinyint(1) NOT NULL DEFAULT 1,
  `requiereOrigen` tinyint(1) NOT NULL DEFAULT 0,
  `requiereDestino` tinyint(1) NOT NULL DEFAULT 0,
  `permiteManual` tinyint(1) NOT NULL DEFAULT 1,
  `permiteLoteVencido` tinyint(1) NOT NULL DEFAULT 0,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tiposParametros`
--

CREATE TABLE `tiposParametros` (
  `id` int(11) NOT NULL,
  `tipoParametro` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `TiposProductoInventario`
--

CREATE TABLE `TiposProductoInventario` (
  `id` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `manejaLote` tinyint(1) NOT NULL DEFAULT 1,
  `manejaVencimiento` tinyint(1) NOT NULL DEFAULT 1,
  `requiereFechaVencimiento` tinyint(1) NOT NULL DEFAULT 1,
  `requiereBodegaFria` tinyint(1) NOT NULL DEFAULT 0,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `UbicacionesInventario`
--

CREATE TABLE `UbicacionesInventario` (
  `id` int(11) NOT NULL,
  `idBodega` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(150) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(11) NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `telefono` varchar(30) NOT NULL,
  `correo` varchar(120) NOT NULL,
  `rol` int(11) NOT NULL,
  `contrasena` varchar(500) NOT NULL,
  `estado` int(11) NOT NULL,
  `tokenSesion` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `UsuariosPermisos`
--

CREATE TABLE `UsuariosPermisos` (
  `idUsuario` int(11) NOT NULL,
  `idPermiso` int(11) NOT NULL,
  `permitido` tinyint(1) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_ValidacionProductosInventarioDespacho`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_ValidacionProductosInventarioDespacho` (
`idDespacho` int(11)
,`idProducto` int(11)
,`codigo` varchar(30)
,`descripcion` varchar(255)
,`estadoCatalogo` tinyint(1)
,`idEstado` int(11)
,`idConfiguracionInventario` int(11)
,`estadoConfiguracion` tinyint(1)
,`idCategoria` int(11)
,`motivo` varchar(38)
);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `BodegasInventario`
--
ALTER TABLE `BodegasInventario`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_bodega_codigo` (`codigo`),
  ADD KEY `idx_bodega_nombre` (`nombre`),
  ADD KEY `idx_bodega_estado` (`estado`);

--
-- Indices de la tabla `CargasExcelDespacho`
--
ALTER TABLE `CargasExcelDespacho`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_carga_jornada` (`idJornada`),
  ADD KEY `idx_cargas_excel_idDespacho` (`idDespacho`);

--
-- Indices de la tabla `CategoriasProducto`
--
ALTER TABLE `CategoriasProducto`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_categoria_nombre` (`nombre`),
  ADD KEY `fk_categoria_estado` (`idEstado`);

--
-- Indices de la tabla `ColegiosDespacho`
--
ALTER TABLE `ColegiosDespacho`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `DespachoArchivos`
--
ALTER TABLE `DespachoArchivos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_despacho_archivo_estado` (`idEstado`),
  ADD KEY `idx_despacho_archivos_hashArchivo` (`hashArchivo`),
  ADD KEY `idx_despacho_archivos_idDespacho_tipoArchivo` (`idDespacho`,`tipoArchivo`);

--
-- Indices de la tabla `DespachosInforme`
--
ALTER TABLE `DespachosInforme`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `codigo` (`codigo`),
  ADD KEY `fk_despacho_estado` (`idEstado`),
  ADD KEY `idx_despachos_informe_idJornada` (`idJornada`);

--
-- Indices de la tabla `DetalleRutaProducto`
--
ALTER TABLE `DetalleRutaProducto`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_detalle_archivo_ruta_colegio_producto_consecutivo` (`idDespachoArchivo`,`idRuta`,`idColegio`,`idProducto`,`consecutivo`),
  ADD KEY `idx_detalle_carga` (`idCarga`),
  ADD KEY `idx_detalle_ruta` (`idRuta`),
  ADD KEY `idx_detalle_sede` (`idSede`),
  ADD KEY `idx_detalle_producto` (`idProducto`),
  ADD KEY `idx_detalle_consecutivo` (`consecutivo`),
  ADD KEY `idx_detalle_ruta_producto_idDespacho` (`idDespacho`),
  ADD KEY `idx_detalle_ruta_producto_idDespachoArchivo` (`idDespachoArchivo`),
  ADD KEY `idx_detalle_ruta_producto_idCarga` (`idCarga`),
  ADD KEY `idx_detalle_ruta_producto_idRuta` (`idRuta`),
  ADD KEY `idx_detalle_ruta_producto_idSede` (`idSede`),
  ADD KEY `idx_detalle_ruta_producto_idProducto` (`idProducto`),
  ADD KEY `fk_detalle_ruta_producto_colegio` (`idColegio`);

--
-- Indices de la tabla `EmbalajeCatalogo`
--
ALTER TABLE `EmbalajeCatalogo`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_embalaje_producto_base` (`producto_base`),
  ADD KEY `idx_embalaje_presentacion` (`presentacion`);

--
-- Indices de la tabla `Estados`
--
ALTER TABLE `Estados`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_estado_codigo` (`codigo`);

--
-- Indices de la tabla `GruposProducto`
--
ALTER TABLE `GruposProducto`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_grupo_categoria` (`idCategoria`);

--
-- Indices de la tabla `InventarioConteoDetalle`
--
ALTER TABLE `InventarioConteoDetalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_conteo_det_solicitud` (`idSolicitudConteo`),
  ADD KEY `idx_inv_conteo_det_producto` (`idProducto`),
  ADD KEY `idx_inv_conteo_det_lote` (`idLote`),
  ADD KEY `idx_inv_conteo_det_bodega` (`idBodega`),
  ADD KEY `fk_inv_conteo_det_ubicacion` (`idUbicacion`),
  ADD KEY `idx_inv_conteo_det_clave` (`idSolicitudConteo`,`idProducto`,`idLote`,`idBodega`,`idUbicacion`),
  ADD KEY `idx_inv_conteo_det_realizado` (`idSolicitudConteo`,`conteoRealizado`),
  ADD KEY `idx_inv_conteo_det_tipo_diferencia` (`tipoDiferencia`),
  ADD KEY `idx_inv_conteo_det_estado_analisis` (`estadoAnalisis`),
  ADD KEY `idx_inv_conteo_det_usuario_cuenta` (`idUsuarioCuenta`),
  ADD KEY `idx_inv_conteo_det_operador_cuenta` (`idOperadorCuenta`),
  ADD KEY `idx_inv_conteo_det_usuario_analiza` (`idUsuarioAnaliza`),
  ADD KEY `idx_inv_conteo_det_doc_det_ajuste` (`idDocumentoDetalleAjuste`);

--
-- Indices de la tabla `InventarioConteoHistorial`
--
ALTER TABLE `InventarioConteoHistorial`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_conteo_hist_orden` (`idOrdenConteo`),
  ADD KEY `idx_inv_conteo_hist_solicitud` (`idSolicitudConteo`),
  ADD KEY `idx_inv_conteo_hist_detalle` (`idDetalleConteo`),
  ADD KEY `idx_inv_conteo_hist_accion` (`accion`),
  ADD KEY `idx_inv_conteo_hist_fecha` (`created_at`),
  ADD KEY `idx_inv_conteo_hist_usuario` (`idUsuario`),
  ADD KEY `idx_inv_conteo_hist_operador` (`idOperador`);

--
-- Indices de la tabla `InventarioConteoResponsables`
--
ALTER TABLE `InventarioConteoResponsables`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_conteo_resp_solicitud_operador` (`idSolicitudConteo`,`idOperador`),
  ADD KEY `idx_inv_conteo_resp_solicitud` (`idSolicitudConteo`),
  ADD KEY `idx_inv_conteo_resp_operador` (`idOperador`),
  ADD KEY `idx_inv_conteo_resp_estado` (`estado`);

--
-- Indices de la tabla `InventarioDocumentoDetalle`
--
ALTER TABLE `InventarioDocumentoDetalle`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_doc_det_documento` (`idDocumento`),
  ADD KEY `idx_inv_doc_det_producto` (`idProducto`);

--
-- Indices de la tabla `InventarioDocumentoDetalleLotes`
--
ALTER TABLE `InventarioDocumentoDetalleLotes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_doc_det_lote_detalle` (`idDocumentoDetalle`),
  ADD KEY `idx_inv_doc_det_lote_lote` (`idLote`),
  ADD KEY `idx_inv_doc_det_lote_bodega` (`idBodega`),
  ADD KEY `idx_inv_doc_det_lote_ubicacion` (`idUbicacion`);

--
-- Indices de la tabla `InventarioDocumentos`
--
ALTER TABLE `InventarioDocumentos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inventario_documento_consecutivo` (`consecutivo`),
  ADD KEY `idx_inv_doc_tipo` (`idTipoDocumento`),
  ADD KEY `idx_inv_doc_fecha` (`fechaDocumento`),
  ADD KEY `idx_inv_doc_estado` (`idEstado`),
  ADD KEY `idx_inv_doc_responsable` (`idResponsable`),
  ADD KEY `idx_inv_doc_operador` (`idOperadorAsignado`),
  ADD KEY `idx_inv_doc_despacho` (`idDespachoInforme`),
  ADD KEY `idx_inv_doc_idResponsable` (`idResponsable`),
  ADD KEY `idx_inv_doc_idOperadorAsignado` (`idOperadorAsignado`),
  ADD KEY `idx_inv_doc_idUsuarioRegistro` (`idUsuarioRegistro`),
  ADD KEY `idx_inv_doc_idOperador` (`idOperador`),
  ADD KEY `idx_inv_doc_estadoProceso` (`estadoProceso`),
  ADD KEY `idx_inv_doc_fechaFinalizacion` (`fechaFinalizacion`);

--
-- Indices de la tabla `InventarioEntradaCompra`
--
ALTER TABLE `InventarioEntradaCompra`
  ADD PRIMARY KEY (`idDocumento`),
  ADD KEY `idx_entrada_compra` (`idOrdenCompra`);

--
-- Indices de la tabla `InventarioEntradaCompraDetalle`
--
ALTER TABLE `InventarioEntradaCompraDetalle`
  ADD PRIMARY KEY (`idDocumentoDetalle`),
  ADD KEY `idx_compra_recepcion` (`idOrdenCompraDetalle`),
  ADD KEY `idx_compra_documento` (`idDocumento`);

--
-- Indices de la tabla `InventarioExistencias`
--
ALTER TABLE `InventarioExistencias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_existencia_producto_lote_bodega_ubicacion` (`idProducto`,`idLote`,`idBodega`,`idUbicacion`),
  ADD KEY `idx_existencia_producto` (`idProducto`),
  ADD KEY `idx_existencia_lote` (`idLote`),
  ADD KEY `idx_existencia_bodega` (`idBodega`),
  ADD KEY `idx_existencia_ubicacion` (`idUbicacion`);

--
-- Indices de la tabla `InventarioLotes`
--
ALTER TABLE `InventarioLotes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_lote_producto_vencimiento` (`idProducto`,`lote`,`fechaVencimiento`),
  ADD KEY `idx_lote_producto` (`idProducto`),
  ADD KEY `idx_lote_codigo` (`lote`),
  ADD KEY `idx_lote_vencimiento` (`fechaVencimiento`),
  ADD KEY `idx_lote_estado` (`estado`);

--
-- Indices de la tabla `InventarioMovimientos`
--
ALTER TABLE `InventarioMovimientos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_mov_documento` (`idDocumento`),
  ADD KEY `idx_inv_mov_detalle` (`idDocumentoDetalle`),
  ADD KEY `idx_inv_mov_producto` (`idProducto`),
  ADD KEY `idx_inv_mov_lote` (`idLote`),
  ADD KEY `idx_inv_mov_bodega` (`idBodega`),
  ADD KEY `idx_inv_mov_fecha` (`fechaMovimiento`),
  ADD KEY `idx_inv_mov_tipo` (`tipoMovimiento`),
  ADD KEY `fk_inv_mov_ubicacion` (`idUbicacion`),
  ADD KEY `idx_inv_mov_idUsuarioRegistro` (`idUsuarioRegistro`),
  ADD KEY `idx_inv_mov_idOperador` (`idOperador`),
  ADD KEY `idx_movimientos_fecha` (`fechaMovimiento`,`id`),
  ADD KEY `idx_movimientos_producto_bodega_lote_ubicacion_fecha` (`idProducto`,`idBodega`,`idLote`,`idUbicacion`,`fechaMovimiento`,`id`),
  ADD KEY `idx_movimientos_documento` (`idDocumento`,`idDocumentoDetalle`),
  ADD KEY `idx_movimientos_tipo` (`tipoMovimiento`);

--
-- Indices de la tabla `InventarioOperadores`
--
ALTER TABLE `InventarioOperadores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inventario_operadores_documento` (`documento`),
  ADD UNIQUE KEY `uq_inventario_operadores_idUsuario` (`idUsuario`),
  ADD KEY `idx_inventario_operadores_codigo` (`codigo`),
  ADD KEY `idx_inventario_operadores_nombre` (`nombre`),
  ADD KEY `idx_inventario_operadores_cargo` (`cargo`),
  ADD KEY `idx_inventario_operadores_estado` (`estado`),
  ADD KEY `idx_inventario_operadores_usuario` (`usuario`),
  ADD KEY `idx_inventario_operadores_correo` (`correo`),
  ADD KEY `idx_inventario_operadores_idUsuario` (`idUsuario`);

--
-- Indices de la tabla `InventarioOrdenesAlistamiento`
--
ALTER TABLE `InventarioOrdenesAlistamiento`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_oa_consecutivo` (`consecutivo`),
  ADD UNIQUE KEY `uq_inv_oa_fuente` (`idDespachoInforme`,`tipoInforme`,`alcance`),
  ADD KEY `idx_inv_oa_estado_alistamiento` (`idEstadoAlistamiento`),
  ADD KEY `idx_inv_oa_estado_logistica` (`idEstadoLogistica`),
  ADD KEY `idx_inv_oa_operador` (`idOperadorAsignado`),
  ADD KEY `idx_inv_oa_fecha` (`fechaGeneracion`),
  ADD KEY `idx_inv_oa_usuario_registro` (`idUsuarioRegistro`),
  ADD KEY `idx_inv_oa_usuario_asigna` (`idUsuarioUltimaAsignacion`);

--
-- Indices de la tabla `InventarioOrdenesAlistamientoAsignaciones`
--
ALTER TABLE `InventarioOrdenesAlistamientoAsignaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_oa_asignacion_activa` (`idOrdenAlistamiento`,`esAsignacionActiva`),
  ADD KEY `idx_inv_oa_asig_orden` (`idOrdenAlistamiento`),
  ADD KEY `idx_inv_oa_asig_operador` (`idOperador`),
  ADD KEY `idx_inv_oa_asig_usuario` (`idUsuarioAsigna`),
  ADD KEY `idx_inv_oa_asig_estado` (`estadoAsignacion`);

--
-- Indices de la tabla `InventarioOrdenesAlistamientoDetalle`
--
ALTER TABLE `InventarioOrdenesAlistamientoDetalle`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_oa_det_producto` (`idOrdenAlistamiento`,`idProducto`),
  ADD KEY `idx_inv_oa_det_producto` (`idProducto`),
  ADD KEY `idx_inv_oa_det_pendiente` (`cantidadPendiente`);

--
-- Indices de la tabla `InventarioOrdenesAlistamientoEnvioDetalle`
--
ALTER TABLE `InventarioOrdenesAlistamientoEnvioDetalle`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_oa_env_det_reserva_lote` (`idEnvio`,`idReservaAlistamiento`,`idDocumentoDetalleLote`),
  ADD KEY `idx_inv_oa_env_det_detalle` (`idDetalleOrden`),
  ADD KEY `idx_inv_oa_env_det_reserva` (`idReservaAlistamiento`),
  ADD KEY `idx_inv_oa_env_det_doc_det` (`idDocumentoDetalle`),
  ADD KEY `idx_inv_oa_env_det_doc_lote` (`idDocumentoDetalleLote`);

--
-- Indices de la tabla `InventarioOrdenesAlistamientoEnvios`
--
ALTER TABLE `InventarioOrdenesAlistamientoEnvios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_oa_envio_consecutivo` (`consecutivo`),
  ADD UNIQUE KEY `uq_inv_oa_envio_documento` (`idDocumentoInventario`),
  ADD KEY `idx_inv_oa_envio_orden` (`idOrdenAlistamiento`),
  ADD KEY `idx_inv_oa_envio_bodega` (`idBodegaOrigen`),
  ADD KEY `idx_inv_oa_envio_estado` (`estadoEnvio`),
  ADD KEY `idx_inv_oa_envio_usuario` (`idUsuarioGenera`);

--
-- Indices de la tabla `InventarioOrdenesAlistamientoHistorial`
--
ALTER TABLE `InventarioOrdenesAlistamientoHistorial`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_oa_hist_orden_fecha` (`idOrdenAlistamiento`,`created_at`),
  ADD KEY `idx_inv_oa_hist_evento` (`evento`),
  ADD KEY `idx_inv_oa_hist_detalle` (`idDetalleOrden`),
  ADD KEY `idx_inv_oa_hist_asignacion` (`idAsignacion`),
  ADD KEY `idx_inv_oa_hist_reserva` (`idReservaAlistamiento`),
  ADD KEY `idx_inv_oa_hist_envio` (`idEnvio`),
  ADD KEY `idx_inv_oa_hist_movimiento` (`idMovimientoInventario`),
  ADD KEY `idx_inv_oa_hist_usuario` (`idUsuario`),
  ADD KEY `idx_inv_oa_hist_operador` (`idOperador`),
  ADD KEY `fk_inv_oa_hist_estado_alist_anterior` (`idEstadoAlistamientoAnterior`),
  ADD KEY `fk_inv_oa_hist_estado_alist_nuevo` (`idEstadoAlistamientoNuevo`),
  ADD KEY `fk_inv_oa_hist_estado_log_anterior` (`idEstadoLogisticaAnterior`),
  ADD KEY `fk_inv_oa_hist_estado_log_nuevo` (`idEstadoLogisticaNuevo`);

--
-- Indices de la tabla `InventarioOrdenesAlistamientoReservas`
--
ALTER TABLE `InventarioOrdenesAlistamientoReservas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_inv_oa_res_detalle` (`idDetalleOrden`),
  ADD KEY `idx_inv_oa_res_existencia` (`idExistencia`),
  ADD KEY `idx_inv_oa_res_posicion` (`idBodega`,`idUbicacion`,`idLote`),
  ADD KEY `idx_inv_oa_res_estado` (`estadoReserva`),
  ADD KEY `idx_inv_oa_res_usuario_reserva` (`idUsuarioReserva`),
  ADD KEY `idx_inv_oa_res_usuario_actualiza` (`idUsuarioActualiza`),
  ADD KEY `fk_inv_oa_res_ubicacion` (`idUbicacion`),
  ADD KEY `fk_inv_oa_res_lote` (`idLote`);

--
-- Indices de la tabla `InventarioOrdenesCompra`
--
ALTER TABLE `InventarioOrdenesCompra`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_compra_documento` (`nitEmpresa`,`tipoDocumento`,`numero`),
  ADD UNIQUE KEY `uq_compra_archivo` (`archivoHash`),
  ADD KEY `idx_compra_fecha` (`fecha`);

--
-- Indices de la tabla `InventarioOrdenesCompraDetalle`
--
ALTER TABLE `InventarioOrdenesCompraDetalle`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_compra_renglon` (`idOrdenCompra`,`renglon`);

--
-- Indices de la tabla `InventarioOrdenesConteo`
--
ALTER TABLE `InventarioOrdenesConteo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_orden_conteo_codigo` (`codigo`),
  ADD KEY `idx_inv_orden_conteo_estado` (`estadoProceso`),
  ADD KEY `idx_inv_orden_conteo_fecha_corte` (`fechaCorte`),
  ADD KEY `idx_inv_orden_conteo_fecha_limite` (`fechaLimite`),
  ADD KEY `idx_inv_orden_conteo_usuario_registro` (`idUsuarioRegistro`),
  ADD KEY `idx_inv_orden_conteo_usuario_analiza` (`idUsuarioAnaliza`),
  ADD KEY `idx_inv_orden_conteo_usuario_finaliza` (`idUsuarioFinaliza`);

--
-- Indices de la tabla `InventarioSolicitudesConteo`
--
ALTER TABLE `InventarioSolicitudesConteo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_inv_conteo_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_inv_sol_conteo_orden_bodega` (`idOrdenConteo`,`idBodega`),
  ADD KEY `idx_inv_conteo_fecha` (`fechaSolicitud`),
  ADD KEY `idx_inv_conteo_bodega` (`idBodega`),
  ADD KEY `idx_inv_conteo_estado` (`idEstado`),
  ADD KEY `idx_inv_sol_conteo_idResponsable` (`idResponsable`),
  ADD KEY `idx_inv_sol_conteo_idOperadorAsignado` (`idOperadorAsignado`),
  ADD KEY `idx_inv_sol_conteo_orden` (`idOrdenConteo`),
  ADD KEY `idx_inv_sol_conteo_estado_proceso` (`estadoProceso`),
  ADD KEY `idx_inv_sol_conteo_fecha_envio` (`fechaEnvio`),
  ADD KEY `idx_inv_sol_conteo_usuario_revisa` (`idUsuarioRevisa`),
  ADD KEY `idx_inv_sol_conteo_documento_ajuste` (`idDocumentoAjuste`);

--
-- Indices de la tabla `JornadasDespacho`
--
ALTER TABLE `JornadasDespacho`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_jornada_fecha` (`fecha`),
  ADD KEY `fk_jornada_estado` (`idEstado`);

--
-- Indices de la tabla `parametros`
--
ALTER TABLE `parametros`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tipoParametro` (`tipoParametro`);

--
-- Indices de la tabla `Permisos`
--
ALTER TABLE `Permisos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_permisos_codigo` (`codigo`),
  ADD KEY `idx_permisos_modulo` (`modulo`);

--
-- Indices de la tabla `PlaneacionCoberturas`
--
ALTER TABLE `PlaneacionCoberturas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionCoberturas_contexto` (`programaId`,`sedeId`,`modalidadId`,`grupoBeneficiarioId`),
  ADD KEY `idx_PlaneacionCoberturas_programa_modalidad` (`programaId`,`modalidadId`),
  ADD KEY `idx_PlaneacionCoberturas_sede` (`sedeId`),
  ADD KEY `idx_PlaneacionCoberturas_grupo` (`grupoBeneficiarioId`),
  ADD KEY `fk_PlaneacionCoberturas_modalidad` (`modalidadId`);

--
-- Indices de la tabla `PlaneacionCoberturasHistorial`
--
ALTER TABLE `PlaneacionCoberturasHistorial`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_PlaneacionCoberturasHistorial_cobertura_fecha` (`coberturaId`,`createdAt`),
  ADD KEY `idx_PlaneacionCoberturasHistorial_contexto_fecha` (`programaId`,`sedeId`,`modalidadId`,`grupoBeneficiarioId`,`createdAt`),
  ADD KEY `idx_PlaneacionCoberturasHistorial_usuario_fecha` (`usuarioId`,`createdAt`),
  ADD KEY `fk_PlaneacionCoberturasHistorial_sede` (`sedeId`),
  ADD KEY `fk_PlaneacionCoberturasHistorial_modalidad` (`modalidadId`),
  ADD KEY `fk_PlaneacionCoberturasHistorial_grupo` (`grupoBeneficiarioId`);

--
-- Indices de la tabla `PlaneacionDepartamentos`
--
ALTER TABLE `PlaneacionDepartamentos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionDepartamentos_codigoDane` (`codigoDane`),
  ADD KEY `idx_PlaneacionDepartamentos_nombre` (`nombre`);

--
-- Indices de la tabla `PlaneacionGruposBeneficiarios`
--
ALTER TABLE `PlaneacionGruposBeneficiarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionGruposBeneficiarios_codigo` (`codigo`),
  ADD KEY `idx_PlaneacionGruposBeneficiarios_estado_nombre` (`estado`,`nombre`);

--
-- Indices de la tabla `PlaneacionIngredientes`
--
ALTER TABLE `PlaneacionIngredientes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionIngredientes_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_PlaneacionIngredientes_grupo_nombre_unidad` (`grupoProductoId`,`nombreNormalizado`,`unidadBaseId`),
  ADD KEY `idx_PlaneacionIngredientes_grupo_estado` (`grupoProductoId`,`estado`),
  ADD KEY `idx_PlaneacionIngredientes_unidad_estado` (`unidadBaseId`,`estado`);

--
-- Indices de la tabla `PlaneacionIngredientesEquivalencias`
--
ALTER TABLE `PlaneacionIngredientesEquivalencias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionIngredientesEquivalencias_version` (`ingredienteId`,`productoId`,`version`),
  ADD KEY `idx_PlaneacionIngredientesEquivalencias_vigencias` (`ingredienteId`,`productoId`,`cancelada`,`vigenciaDesde`,`vigenciaHasta`),
  ADD KEY `idx_PlaneacionIngredientesEquivalencias_producto_estado` (`productoId`,`estado`,`cancelada`),
  ADD KEY `idx_PlaneacionIngredientesEquivalencias_presentacion` (`presentacionId`),
  ADD KEY `fk_PlaneacionIngredientesEquivalencias_unidadSalida` (`unidadSalidaId`);

--
-- Indices de la tabla `PlaneacionInstitucionesEducativas`
--
ALTER TABLE `PlaneacionInstitucionesEducativas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_planeacion_instituciones_municipio_nombre` (`municipioId`,`nombre`),
  ADD UNIQUE KEY `uq_planeacion_instituciones_codigo_dane` (`codigoDane`),
  ADD KEY `idx_planeacion_instituciones_municipio` (`municipioId`),
  ADD KEY `idx_planeacion_instituciones_zona_estado` (`tipoZona`,`estado`);

--
-- Indices de la tabla `PlaneacionModalidadesAlimentarias`
--
ALTER TABLE `PlaneacionModalidadesAlimentarias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionModalidadesAlimentarias_codigo` (`codigo`),
  ADD KEY `idx_PlaneacionModalidadesAlimentarias_estado_nombre` (`estado`,`nombre`);

--
-- Indices de la tabla `PlaneacionMunicipios`
--
ALTER TABLE `PlaneacionMunicipios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionMunicipios_codigoDane` (`codigoDane`),
  ADD KEY `idx_PlaneacionMunicipios_departamento_nombre` (`departamentoId`,`nombre`);

--
-- Indices de la tabla `PlaneacionPreparaciones`
--
ALTER TABLE `PlaneacionPreparaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionPreparaciones_nombreNormalizado` (`nombreNormalizado`),
  ADD KEY `idx_PlaneacionPreparaciones_estado` (`estado`);

--
-- Indices de la tabla `PlaneacionPreparacionesProductos`
--
ALTER TABLE `PlaneacionPreparacionesProductos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionPreparacionesProductos_preparacion_producto` (`preparacionId`,`productoId`),
  ADD KEY `idx_PlaneacionPreparacionesProductos_producto` (`productoId`);

--
-- Indices de la tabla `PlaneacionPresentaciones`
--
ALTER TABLE `PlaneacionPresentaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionPresentaciones_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_PlaneacionPresentaciones_contenido_nombre` (`cantidadContenido`,`unidadMedidaId`,`nombreNormalizado`),
  ADD KEY `idx_PlaneacionPresentaciones_unidad_estado` (`unidadMedidaId`,`estado`);

--
-- Indices de la tabla `PlaneacionProductosUnidadesGramaje`
--
ALTER TABLE `PlaneacionProductosUnidadesGramaje`
  ADD PRIMARY KEY (`productoId`),
  ADD KEY `idx_PlaneacionProductosUnidadesGramaje_unidad` (`unidadMedidaId`);

--
-- Indices de la tabla `PlaneacionProgramaCiclos`
--
ALTER TABLE `PlaneacionProgramaCiclos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPCiclo_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_PPCiclo_nombre_contexto` (`programaModalidadId`,`nombre`),
  ADD UNIQUE KEY `uq_PPCiclo_id_contexto` (`id`,`programaModalidadId`),
  ADD KEY `idx_PPCiclo_contexto` (`programaId`,`modalidadId`,`estado`),
  ADD KEY `fk_PPCiclo_contexto` (`programaModalidadId`,`programaId`,`modalidadId`);

--
-- Indices de la tabla `PlaneacionProgramaCiclosMenus`
--
ALTER TABLE `PlaneacionProgramaCiclosMenus`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPCiclo_posicion_vigente` (`cicloId`,`posicion`,`vigente`),
  ADD KEY `idx_PPCicloMenu_menu` (`menuId`),
  ADD KEY `fk_PPCicloMenu_ciclo` (`cicloId`,`programaModalidadId`),
  ADD KEY `fk_PPCicloMenu_menu` (`menuId`,`programaModalidadId`),
  ADD KEY `idx_PPCicloMenu_menu_modalidad` (`menuModalidadId`,`menuId`,`programaModalidadId`);

--
-- Indices de la tabla `PlaneacionProgramaDepartamentos`
--
ALTER TABLE `PlaneacionProgramaDepartamentos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaDepartamentos_programa_departamento` (`programaId`,`departamentoId`),
  ADD KEY `idx_PlaneacionProgramaDepartamentos_programa_estado` (`programaId`,`estado`),
  ADD KEY `fk_PlaneacionProgramaDepartamentos_departamento` (`departamentoId`);

--
-- Indices de la tabla `PlaneacionProgramaGramajes`
--
ALTER TABLE `PlaneacionProgramaGramajes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaGramajes_contexto` (`programaId`,`modalidadId`,`grupoBeneficiarioId`,`preparacionId`,`productoId`),
  ADD KEY `idx_PlaneacionProgramaGramajes_modalidad` (`modalidadId`),
  ADD KEY `idx_PlaneacionProgramaGramajes_grupo` (`grupoBeneficiarioId`),
  ADD KEY `idx_PlaneacionProgramaGramajes_preparacion_producto` (`preparacionId`,`productoId`),
  ADD KEY `idx_PlaneacionProgramaGramajes_producto` (`productoId`);

--
-- Indices de la tabla `PlaneacionProgramaInstituciones`
--
ALTER TABLE `PlaneacionProgramaInstituciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaInstituciones_id_programa_institucion` (`id`,`programaId`,`institucionId`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaInstituciones_activa` (`programaId`,`institucionId`,`vigente`),
  ADD KEY `idx_PlaneacionProgramaInstituciones_programa_estado` (`programaId`,`estado`),
  ADD KEY `idx_PlaneacionProgramaInstituciones_institucion_estado` (`institucionId`,`estado`);

--
-- Indices de la tabla `PlaneacionProgramaMenus`
--
ALTER TABLE `PlaneacionProgramaMenus`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPMenu_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_PPMenu_nombre_programa` (`programaId`,`nombre`),
  ADD UNIQUE KEY `uq_PPMenu_id_programa` (`id`,`programaId`),
  ADD UNIQUE KEY `uq_PPMenu_nombre_contexto` (`programaModalidadId`,`nombre`),
  ADD UNIQUE KEY `uq_PPMenu_id_contexto` (`id`,`programaModalidadId`),
  ADD KEY `idx_PPMenu_contexto` (`programaId`,`modalidadId`,`estado`),
  ADD KEY `fk_PPMenu_contexto` (`programaModalidadId`,`programaId`,`modalidadId`),
  ADD KEY `idx_PPMenu_programa_estado` (`programaId`,`estado`);

--
-- Indices de la tabla `PlaneacionProgramaMenusModalidades`
--
ALTER TABLE `PlaneacionProgramaMenusModalidades`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPMenuModalidad_id_contexto` (`id`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`),
  ADD UNIQUE KEY `uq_PPMenuModalidad_vigente` (`menuId`,`programaModalidadId`,`vigente`),
  ADD UNIQUE KEY `uq_PPMenuModalidad_modalidad_vigente` (`menuId`,`modalidadId`,`vigente`),
  ADD KEY `idx_PPMenuModalidad_programa_modalidad_estado` (`programaId`,`modalidadId`,`estado`),
  ADD KEY `fk_PPMenuModalidad_menu_programa` (`menuId`,`programaId`),
  ADD KEY `fk_PPMenuModalidad_contexto` (`programaModalidadId`,`programaId`,`modalidadId`);

--
-- Indices de la tabla `PlaneacionProgramaMenusPreparaciones`
--
ALTER TABLE `PlaneacionProgramaMenusPreparaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPMenuPreparacion_id_menu` (`id`,`menuId`),
  ADD UNIQUE KEY `uq_PPMenuPreparacion_vigente` (`menuId`,`preparacionId`,`vigente`),
  ADD KEY `idx_PPMenuPreparacion_preparacion` (`preparacionId`),
  ADD KEY `fk_PPMenuPreparacion_menu` (`menuId`,`programaModalidadId`),
  ADD KEY `fk_PPMenuPreparacion_vinculo` (`programaModalidadPreparacionId`,`programaModalidadId`,`preparacionId`),
  ADD KEY `idx_PPMenuPreparacion_menu_estado` (`menuId`,`estado`);

--
-- Indices de la tabla `PlaneacionProgramaMenusPreparacionesConfirmaciones`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesConfirmaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPMenuPrepConfirmacion_vigente` (`menuPreparacionId`,`menuModalidadId`,`vigente`),
  ADD KEY `idx_PPMenuPrepConfirmacion_menu` (`menuId`,`estado`),
  ADD KEY `fk_PPMenuPrepConfirmacion_preparacion` (`menuPreparacionId`,`menuId`),
  ADD KEY `fk_PPMenuPrepConfirmacion_modalidad` (`menuModalidadId`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`);

--
-- Indices de la tabla `PlaneacionProgramaMenusPreparacionesGramajes`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesGramajes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPMenuPrepGramaje_contexto` (`menuPreparacionProductoId`,`menuModalidadId`,`programaModalidadGrupoId`),
  ADD UNIQUE KEY `uq_PPMenuPrepGramaje_origen_menuPreparacion` (`gramajeOrigenId`,`menuPreparacionId`),
  ADD KEY `idx_PPMenuPrepGramaje_menu_modalidad` (`menuId`,`modalidadId`),
  ADD KEY `idx_PPMenuPrepGramaje_producto_grupo` (`productoId`,`grupoBeneficiarioId`),
  ADD KEY `fk_PPMenuPrepGramaje_producto_contexto` (`menuPreparacionProductoId`,`menuPreparacionId`,`menuId`,`productoId`),
  ADD KEY `fk_PPMenuPrepGramaje_modalidad_contexto` (`menuModalidadId`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`),
  ADD KEY `fk_PPMenuPrepGramaje_grupo_contexto` (`programaModalidadGrupoId`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`);

--
-- Indices de la tabla `PlaneacionProgramaMenusPreparacionesProductos`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesProductos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PPMenuPrepProducto_id_contexto` (`id`,`menuPreparacionId`,`menuId`,`productoId`),
  ADD UNIQUE KEY `uq_PPMenuPrepProducto_vigente` (`menuPreparacionId`,`productoId`,`vigente`),
  ADD KEY `idx_PPMenuPrepProducto_menu_producto` (`menuId`,`productoId`),
  ADD KEY `fk_PPMenuPrepProducto_preparacion_menu` (`menuPreparacionId`,`menuId`),
  ADD KEY `fk_PPMenuPrepProducto_producto` (`productoId`);

--
-- Indices de la tabla `PlaneacionProgramaModalidades`
--
ALTER TABLE `PlaneacionProgramaModalidades`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaModalidades_id_programa_modalidad` (`id`,`programaId`,`modalidadId`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaModalidades_activa` (`programaId`,`modalidadId`,`vigente`),
  ADD KEY `idx_PlaneacionProgramaModalidades_programa_estado` (`programaId`,`estado`),
  ADD KEY `idx_PlaneacionProgramaModalidades_modalidad_estado` (`modalidadId`,`estado`);

--
-- Indices de la tabla `PlaneacionProgramaModalidadGrupoRangosEdad`
--
ALTER TABLE `PlaneacionProgramaModalidadGrupoRangosEdad`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupoRangos_intervalo` (`programaModalidadGrupoId`,`edadMinima`,`edadMaxima`),
  ADD KEY `idx_PlaneacionProgramaModalidadGrupoRangos_grupo` (`programaModalidadGrupoId`);

--
-- Indices de la tabla `PlaneacionProgramaModalidadGruposBeneficiarios`
--
ALTER TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupos_id_contexto` (`id`,`programaModalidadId`,`programaId`,`modalidadId`),
  ADD UNIQUE KEY `uq_PPModalidadGrupo_id_contexto_completo` (`id`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`),
  ADD KEY `idx_PlaneacionProgramaModalidadGrupos_programa_modalidad_estado` (`programaId`,`modalidadId`,`estado`),
  ADD KEY `idx_PlaneacionProgramaModalidadGrupos_activacion` (`vigente`,`vigenciaDesde`),
  ADD KEY `idx_PlaneacionProgramaModalidadGrupos_grupo_estado` (`grupoBeneficiarioId`,`estado`),
  ADD KEY `fk_PlaneacionProgramaModalidadGrupos_ciclo_modalidad` (`programaModalidadId`,`programaId`,`modalidadId`),
  ADD KEY `idx_PlaneacionProgramaModalidadGrupos_aplicacion` (`programaModalidadId`,`grupoBeneficiarioId`,`cancelada`,`vigenciaDesde`,`vigenciaHasta`),
  ADD KEY `idx_PlaneacionProgramaModalidadGrupos_ciclo_fecha` (`programaModalidadId`,`cancelada`,`vigenciaDesde`,`vigenciaHasta`);

--
-- Indices de la tabla `PlaneacionProgramaModalidadPreparaciones`
--
ALTER TABLE `PlaneacionProgramaModalidadPreparaciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaModalidadPreparaciones_id_contexto` (`id`,`programaModalidadId`,`programaId`,`modalidadId`),
  ADD UNIQUE KEY `uq_PPMP_id_programaModalidad_preparacion` (`id`,`programaModalidadId`,`preparacionId`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaModalidadPreparaciones_activa` (`programaModalidadId`,`preparacionId`,`vigente`),
  ADD KEY `idx_PMP_programa_modalidad_estado` (`programaId`,`modalidadId`,`estado`),
  ADD KEY `idx_PlaneacionProgramaModalidadPreparaciones_preparacion_estado` (`preparacionId`,`estado`),
  ADD KEY `fk_PlaneacionProgramaModalidadPreparaciones_ciclo` (`programaModalidadId`,`programaId`,`modalidadId`);

--
-- Indices de la tabla `PlaneacionProgramaMunicipios`
--
ALTER TABLE `PlaneacionProgramaMunicipios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaMunicipios_programa_municipio` (`programaId`,`municipioId`),
  ADD KEY `idx_PlaneacionProgramaMunicipios_programa_estado` (`programaId`,`estado`),
  ADD KEY `fk_PlaneacionProgramaMunicipios_municipio` (`municipioId`);

--
-- Indices de la tabla `PlaneacionProgramas`
--
ALTER TABLE `PlaneacionProgramas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramas_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_PlaneacionProgramas_nombre_anio` (`nombre`,`anioEscolar`),
  ADD KEY `idx_PlaneacionProgramas_anio_estado` (`anioEscolar`,`estado`),
  ADD KEY `idx_PlaneacionProgramas_nombre` (`nombre`);

--
-- Indices de la tabla `PlaneacionProgramaSedes`
--
ALTER TABLE `PlaneacionProgramaSedes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionProgramaSedes_activa` (`programaId`,`sedeId`,`vigente`),
  ADD KEY `idx_PlaneacionProgramaSedes_programaInstitucion` (`programaInstitucionId`),
  ADD KEY `idx_PlaneacionProgramaSedes_programa_institucion_estado` (`programaId`,`institucionId`,`estado`),
  ADD KEY `idx_PlaneacionProgramaSedes_institucion_sede` (`institucionId`,`sedeId`),
  ADD KEY `fk_PlaneacionProgramaSedes_vinculo_padre` (`programaInstitucionId`,`programaId`,`institucionId`),
  ADD KEY `fk_PlaneacionProgramaSedes_sede` (`sedeId`);

--
-- Indices de la tabla `PlaneacionSedesEducativas`
--
ALTER TABLE `PlaneacionSedesEducativas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_planeacion_sedes_municipio` (`municipioId`),
  ADD KEY `idx_planeacion_sedes_nombre_municipio` (`nombre`,`municipioId`),
  ADD KEY `idx_planeacion_sedes_zona_estado` (`tipoZona`,`estado`);

--
-- Indices de la tabla `PlaneacionSedesInstituciones`
--
ALTER TABLE `PlaneacionSedesInstituciones`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_planeacion_sedes_instituciones_vigente` (`sedeId`,`fechaFin`),
  ADD KEY `idx_planeacion_sedes_instituciones_institucion` (`institucionId`);

--
-- Indices de la tabla `PlaneacionUnidadesMedida`
--
ALTER TABLE `PlaneacionUnidadesMedida`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_PlaneacionUnidadesMedida_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_PlaneacionUnidadesMedida_dimension_base` (`dimension`,`esUnidadBase`),
  ADD KEY `idx_PlaneacionUnidadesMedida_dimension_estado` (`dimension`,`estado`);

--
-- Indices de la tabla `ProductosCatalogo`
--
ALTER TABLE `ProductosCatalogo`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_producto_grupo` (`idGrupo`),
  ADD KEY `idx_producto_embalaje` (`idEmbalaje`),
  ADD KEY `idx_producto_descripcion` (`descripcion`),
  ADD KEY `fk_producto_estado` (`idEstado`);

--
-- Indices de la tabla `ProductosCodigosBarras`
--
ALTER TABLE `ProductosCodigosBarras`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_codigo_barras` (`codigoBarras`),
  ADD KEY `idx_codigos_barras_producto` (`idProducto`),
  ADD KEY `idx_codigos_barras_tipo` (`tipoCodigo`),
  ADD KEY `idx_codigos_barras_estado` (`estado`);

--
-- Indices de la tabla `ProductosInventarioConfig`
--
ALTER TABLE `ProductosInventarioConfig`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_producto_inv_config_producto` (`idProducto`),
  ADD KEY `idx_producto_inv_config_tipo` (`idTipoProductoInventario`),
  ADD KEY `idx_producto_inv_config_estado` (`estado`);

--
-- Indices de la tabla `Roles`
--
ALTER TABLE `Roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_roles_codigo` (`codigo`);

--
-- Indices de la tabla `RolesPermisos`
--
ALTER TABLE `RolesPermisos`
  ADD PRIMARY KEY (`idRol`,`idPermiso`),
  ADD KEY `fk_roles_permisos_permiso` (`idPermiso`);

--
-- Indices de la tabla `RutasAgrupadas`
--
ALTER TABLE `RutasAgrupadas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `RutasAgrupadasColegios`
--
ALTER TABLE `RutasAgrupadasColegios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_rutaagrupada_codigo` (`idRutaAgrupada`,`codigoColegio`);

--
-- Indices de la tabla `RutasDespacho`
--
ALTER TABLE `RutasDespacho`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_despacho_jornada_nombreRuta` (`idDespacho`,`idJornada`,`nombreRuta`),
  ADD KEY `idx_ruta_jornada` (`idJornada`),
  ADD KEY `idx_ruta_nombre` (`nombreRuta`),
  ADD KEY `fk_ruta_estado` (`idEstado`),
  ADD KEY `idx_rutas_despacho_idDespacho_nombreRuta` (`idDespacho`,`nombreRuta`);

--
-- Indices de la tabla `SedesDespacho`
--
ALTER TABLE `SedesDespacho`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_sede_nombre` (`nombre`),
  ADD KEY `idx_sede_codigo` (`codigo`);

--
-- Indices de la tabla `TiposDocumentoInventario`
--
ALTER TABLE `TiposDocumentoInventario`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_tipo_documento_inv_codigo` (`codigo`),
  ADD KEY `idx_tipo_documento_inv_naturaleza` (`naturaleza`),
  ADD KEY `idx_tipo_documento_inv_estado` (`estado`),
  ADD KEY `idx_tipos_documento_codigo` (`codigo`),
  ADD KEY `idx_tipos_documento_naturaleza` (`naturaleza`),
  ADD KEY `idx_tipos_documento_estado` (`estado`);

--
-- Indices de la tabla `tiposParametros`
--
ALTER TABLE `tiposParametros`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `TiposProductoInventario`
--
ALTER TABLE `TiposProductoInventario`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_tipo_producto_inv_codigo` (`codigo`),
  ADD KEY `idx_tipo_producto_inv_estado` (`estado`);

--
-- Indices de la tabla `UbicacionesInventario`
--
ALTER TABLE `UbicacionesInventario`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ubicacion_bodega_codigo` (`idBodega`,`codigo`),
  ADD KEY `idx_ubicacion_bodega` (`idBodega`),
  ADD KEY `idx_ubicacion_estado` (`estado`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD KEY `rol` (`rol`),
  ADD KEY `estado` (`estado`);

--
-- Indices de la tabla `UsuariosPermisos`
--
ALTER TABLE `UsuariosPermisos`
  ADD PRIMARY KEY (`idUsuario`,`idPermiso`),
  ADD KEY `fk_usuarios_permisos_permiso` (`idPermiso`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `BodegasInventario`
--
ALTER TABLE `BodegasInventario`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `CargasExcelDespacho`
--
ALTER TABLE `CargasExcelDespacho`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `CategoriasProducto`
--
ALTER TABLE `CategoriasProducto`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ColegiosDespacho`
--
ALTER TABLE `ColegiosDespacho`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `DespachoArchivos`
--
ALTER TABLE `DespachoArchivos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `DespachosInforme`
--
ALTER TABLE `DespachosInforme`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `DetalleRutaProducto`
--
ALTER TABLE `DetalleRutaProducto`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `EmbalajeCatalogo`
--
ALTER TABLE `EmbalajeCatalogo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `Estados`
--
ALTER TABLE `Estados`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `GruposProducto`
--
ALTER TABLE `GruposProducto`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioConteoDetalle`
--
ALTER TABLE `InventarioConteoDetalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioConteoHistorial`
--
ALTER TABLE `InventarioConteoHistorial`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioConteoResponsables`
--
ALTER TABLE `InventarioConteoResponsables`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioDocumentoDetalle`
--
ALTER TABLE `InventarioDocumentoDetalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioDocumentoDetalleLotes`
--
ALTER TABLE `InventarioDocumentoDetalleLotes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioDocumentos`
--
ALTER TABLE `InventarioDocumentos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioExistencias`
--
ALTER TABLE `InventarioExistencias`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioLotes`
--
ALTER TABLE `InventarioLotes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioMovimientos`
--
ALTER TABLE `InventarioMovimientos`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOperadores`
--
ALTER TABLE `InventarioOperadores`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamiento`
--
ALTER TABLE `InventarioOrdenesAlistamiento`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamientoAsignaciones`
--
ALTER TABLE `InventarioOrdenesAlistamientoAsignaciones`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamientoDetalle`
--
ALTER TABLE `InventarioOrdenesAlistamientoDetalle`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamientoEnvioDetalle`
--
ALTER TABLE `InventarioOrdenesAlistamientoEnvioDetalle`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamientoEnvios`
--
ALTER TABLE `InventarioOrdenesAlistamientoEnvios`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamientoHistorial`
--
ALTER TABLE `InventarioOrdenesAlistamientoHistorial`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesAlistamientoReservas`
--
ALTER TABLE `InventarioOrdenesAlistamientoReservas`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesCompra`
--
ALTER TABLE `InventarioOrdenesCompra`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesCompraDetalle`
--
ALTER TABLE `InventarioOrdenesCompraDetalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioOrdenesConteo`
--
ALTER TABLE `InventarioOrdenesConteo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `InventarioSolicitudesConteo`
--
ALTER TABLE `InventarioSolicitudesConteo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `JornadasDespacho`
--
ALTER TABLE `JornadasDespacho`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `parametros`
--
ALTER TABLE `parametros`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `Permisos`
--
ALTER TABLE `Permisos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionCoberturas`
--
ALTER TABLE `PlaneacionCoberturas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionCoberturasHistorial`
--
ALTER TABLE `PlaneacionCoberturasHistorial`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionDepartamentos`
--
ALTER TABLE `PlaneacionDepartamentos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionGruposBeneficiarios`
--
ALTER TABLE `PlaneacionGruposBeneficiarios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionIngredientes`
--
ALTER TABLE `PlaneacionIngredientes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionIngredientesEquivalencias`
--
ALTER TABLE `PlaneacionIngredientesEquivalencias`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionInstitucionesEducativas`
--
ALTER TABLE `PlaneacionInstitucionesEducativas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionModalidadesAlimentarias`
--
ALTER TABLE `PlaneacionModalidadesAlimentarias`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionMunicipios`
--
ALTER TABLE `PlaneacionMunicipios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionPreparaciones`
--
ALTER TABLE `PlaneacionPreparaciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionPreparacionesProductos`
--
ALTER TABLE `PlaneacionPreparacionesProductos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionPresentaciones`
--
ALTER TABLE `PlaneacionPresentaciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaCiclos`
--
ALTER TABLE `PlaneacionProgramaCiclos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaCiclosMenus`
--
ALTER TABLE `PlaneacionProgramaCiclosMenus`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaDepartamentos`
--
ALTER TABLE `PlaneacionProgramaDepartamentos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaGramajes`
--
ALTER TABLE `PlaneacionProgramaGramajes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaInstituciones`
--
ALTER TABLE `PlaneacionProgramaInstituciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMenus`
--
ALTER TABLE `PlaneacionProgramaMenus`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMenusModalidades`
--
ALTER TABLE `PlaneacionProgramaMenusModalidades`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMenusPreparaciones`
--
ALTER TABLE `PlaneacionProgramaMenusPreparaciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMenusPreparacionesConfirmaciones`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesConfirmaciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMenusPreparacionesGramajes`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesGramajes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMenusPreparacionesProductos`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesProductos`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaModalidades`
--
ALTER TABLE `PlaneacionProgramaModalidades`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaModalidadGrupoRangosEdad`
--
ALTER TABLE `PlaneacionProgramaModalidadGrupoRangosEdad`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaModalidadGruposBeneficiarios`
--
ALTER TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaModalidadPreparaciones`
--
ALTER TABLE `PlaneacionProgramaModalidadPreparaciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaMunicipios`
--
ALTER TABLE `PlaneacionProgramaMunicipios`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramas`
--
ALTER TABLE `PlaneacionProgramas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionProgramaSedes`
--
ALTER TABLE `PlaneacionProgramaSedes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionSedesEducativas`
--
ALTER TABLE `PlaneacionSedesEducativas`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionSedesInstituciones`
--
ALTER TABLE `PlaneacionSedesInstituciones`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `PlaneacionUnidadesMedida`
--
ALTER TABLE `PlaneacionUnidadesMedida`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ProductosCatalogo`
--
ALTER TABLE `ProductosCatalogo`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ProductosCodigosBarras`
--
ALTER TABLE `ProductosCodigosBarras`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `ProductosInventarioConfig`
--
ALTER TABLE `ProductosInventarioConfig`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `RutasAgrupadas`
--
ALTER TABLE `RutasAgrupadas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `RutasAgrupadasColegios`
--
ALTER TABLE `RutasAgrupadasColegios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `RutasDespacho`
--
ALTER TABLE `RutasDespacho`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `SedesDespacho`
--
ALTER TABLE `SedesDespacho`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `TiposDocumentoInventario`
--
ALTER TABLE `TiposDocumentoInventario`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `TiposProductoInventario`
--
ALTER TABLE `TiposProductoInventario`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `UbicacionesInventario`
--
ALTER TABLE `UbicacionesInventario`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_ValidacionProductosInventarioDespacho`
--
DROP TABLE IF EXISTS `vw_ValidacionProductosInventarioDespacho`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_ValidacionProductosInventarioDespacho`  AS SELECT DISTINCT `d`.`idDespacho` AS `idDespacho`, `p`.`id` AS `idProducto`, `p`.`codigo` AS `codigo`, `p`.`descripcion` AS `descripcion`, `p`.`estado` AS `estadoCatalogo`, `p`.`idEstado` AS `idEstado`, `pic`.`id` AS `idConfiguracionInventario`, `pic`.`estado` AS `estadoConfiguracion`, `cp`.`id` AS `idCategoria`, CASE WHEN coalesce(`p`.`estado`,0) <> 1 THEN 'Producto inactivo en ProductosCatalogo' WHEN coalesce(`p`.`idEstado`,1) <> 1 THEN 'Estado funcional del producto inactivo' WHEN `pic`.`id` is null THEN 'No tiene configuración de inventario' WHEN coalesce(`pic`.`estado`,0) <> 1 THEN 'Configuración de inventario inactiva' ELSE 'Configurado' END AS `motivo` FROM ((((`DetalleRutaProducto` `d` join `ProductosCatalogo` `p` on(`p`.`id` = `d`.`idProducto`)) left join `GruposProducto` `gp` on(`gp`.`id` = `p`.`idGrupo`)) left join `CategoriasProducto` `cp` on(`cp`.`id` = `gp`.`idCategoria`)) left join `ProductosInventarioConfig` `pic` on(`pic`.`idProducto` = `p`.`id`)) WHERE `cp`.`id` in (21,24) AND (coalesce(`p`.`estado`,0) <> 1 OR coalesce(`p`.`idEstado`,1) <> 1 OR `pic`.`id` is null OR coalesce(`pic`.`estado`,0) <> 1) ;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `CargasExcelDespacho`
--
ALTER TABLE `CargasExcelDespacho`
  ADD CONSTRAINT `fk_carga_jornada` FOREIGN KEY (`idJornada`) REFERENCES `JornadasDespacho` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cargas_excel_despacho` FOREIGN KEY (`idDespacho`) REFERENCES `DespachosInforme` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `CategoriasProducto`
--
ALTER TABLE `CategoriasProducto`
  ADD CONSTRAINT `fk_categoria_estado` FOREIGN KEY (`idEstado`) REFERENCES `Estados` (`id`);

--
-- Filtros para la tabla `DespachoArchivos`
--
ALTER TABLE `DespachoArchivos`
  ADD CONSTRAINT `fk_despacho_archivo_despacho` FOREIGN KEY (`idDespacho`) REFERENCES `DespachosInforme` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_despacho_archivo_estado` FOREIGN KEY (`idEstado`) REFERENCES `Estados` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `DespachosInforme`
--
ALTER TABLE `DespachosInforme`
  ADD CONSTRAINT `fk_despacho_estado` FOREIGN KEY (`idEstado`) REFERENCES `Estados` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_despachos_informe_jornada` FOREIGN KEY (`idJornada`) REFERENCES `JornadasDespacho` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `DetalleRutaProducto`
--
ALTER TABLE `DetalleRutaProducto`
  ADD CONSTRAINT `fk_detalle_carga` FOREIGN KEY (`idCarga`) REFERENCES `CargasExcelDespacho` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detalle_despacho` FOREIGN KEY (`idDespacho`) REFERENCES `DespachosInforme` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detalle_despacho_archivo` FOREIGN KEY (`idDespachoArchivo`) REFERENCES `DespachoArchivos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detalle_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detalle_ruta` FOREIGN KEY (`idRuta`) REFERENCES `RutasDespacho` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detalle_ruta_producto_colegio` FOREIGN KEY (`idColegio`) REFERENCES `ColegiosDespacho` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_detalle_sede` FOREIGN KEY (`idSede`) REFERENCES `SedesDespacho` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioConteoDetalle`
--
ALTER TABLE `InventarioConteoDetalle`
  ADD CONSTRAINT `fk_inv_conteo_det_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_doc_det_ajuste` FOREIGN KEY (`idDocumentoDetalleAjuste`) REFERENCES `InventarioDocumentoDetalle` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_lote` FOREIGN KEY (`idLote`) REFERENCES `InventarioLotes` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_operador_cuenta` FOREIGN KEY (`idOperadorCuenta`) REFERENCES `InventarioOperadores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_solicitud` FOREIGN KEY (`idSolicitudConteo`) REFERENCES `InventarioSolicitudesConteo` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_ubicacion` FOREIGN KEY (`idUbicacion`) REFERENCES `UbicacionesInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_usuario_analiza` FOREIGN KEY (`idUsuarioAnaliza`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_det_usuario_cuenta` FOREIGN KEY (`idUsuarioCuenta`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioConteoHistorial`
--
ALTER TABLE `InventarioConteoHistorial`
  ADD CONSTRAINT `fk_inv_conteo_hist_detalle` FOREIGN KEY (`idDetalleConteo`) REFERENCES `InventarioConteoDetalle` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_hist_operador` FOREIGN KEY (`idOperador`) REFERENCES `InventarioOperadores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_hist_orden` FOREIGN KEY (`idOrdenConteo`) REFERENCES `InventarioOrdenesConteo` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_hist_solicitud` FOREIGN KEY (`idSolicitudConteo`) REFERENCES `InventarioSolicitudesConteo` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_hist_usuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioConteoResponsables`
--
ALTER TABLE `InventarioConteoResponsables`
  ADD CONSTRAINT `fk_inv_conteo_resp_operador` FOREIGN KEY (`idOperador`) REFERENCES `InventarioOperadores` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_resp_solicitud` FOREIGN KEY (`idSolicitudConteo`) REFERENCES `InventarioSolicitudesConteo` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioDocumentoDetalle`
--
ALTER TABLE `InventarioDocumentoDetalle`
  ADD CONSTRAINT `fk_inv_doc_det_documento` FOREIGN KEY (`idDocumento`) REFERENCES `InventarioDocumentos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_doc_det_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioDocumentoDetalleLotes`
--
ALTER TABLE `InventarioDocumentoDetalleLotes`
  ADD CONSTRAINT `fk_inv_doc_det_lote_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_doc_det_lote_detalle` FOREIGN KEY (`idDocumentoDetalle`) REFERENCES `InventarioDocumentoDetalle` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_doc_det_lote_lote` FOREIGN KEY (`idLote`) REFERENCES `InventarioLotes` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_doc_det_lote_ubicacion` FOREIGN KEY (`idUbicacion`) REFERENCES `UbicacionesInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioDocumentos`
--
ALTER TABLE `InventarioDocumentos`
  ADD CONSTRAINT `fk_inv_doc_despacho` FOREIGN KEY (`idDespachoInforme`) REFERENCES `DespachosInforme` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_doc_estado` FOREIGN KEY (`idEstado`) REFERENCES `Estados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_doc_tipo` FOREIGN KEY (`idTipoDocumento`) REFERENCES `TiposDocumentoInventario` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioEntradaCompra`
--
ALTER TABLE `InventarioEntradaCompra`
  ADD CONSTRAINT `InventarioEntradaCompra_ibfk_1` FOREIGN KEY (`idOrdenCompra`) REFERENCES `InventarioOrdenesCompra` (`id`);

--
-- Filtros para la tabla `InventarioEntradaCompraDetalle`
--
ALTER TABLE `InventarioEntradaCompraDetalle`
  ADD CONSTRAINT `InventarioEntradaCompraDetalle_ibfk_1` FOREIGN KEY (`idOrdenCompraDetalle`) REFERENCES `InventarioOrdenesCompraDetalle` (`id`);

--
-- Filtros para la tabla `InventarioExistencias`
--
ALTER TABLE `InventarioExistencias`
  ADD CONSTRAINT `fk_existencia_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_existencia_lote` FOREIGN KEY (`idLote`) REFERENCES `InventarioLotes` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_existencia_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_existencia_ubicacion` FOREIGN KEY (`idUbicacion`) REFERENCES `UbicacionesInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioLotes`
--
ALTER TABLE `InventarioLotes`
  ADD CONSTRAINT `fk_lote_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioMovimientos`
--
ALTER TABLE `InventarioMovimientos`
  ADD CONSTRAINT `fk_inv_mov_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_mov_detalle` FOREIGN KEY (`idDocumentoDetalle`) REFERENCES `InventarioDocumentoDetalle` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_mov_documento` FOREIGN KEY (`idDocumento`) REFERENCES `InventarioDocumentos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_mov_lote` FOREIGN KEY (`idLote`) REFERENCES `InventarioLotes` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_mov_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_mov_ubicacion` FOREIGN KEY (`idUbicacion`) REFERENCES `UbicacionesInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamiento`
--
ALTER TABLE `InventarioOrdenesAlistamiento`
  ADD CONSTRAINT `fk_inv_oa_despacho` FOREIGN KEY (`idDespachoInforme`) REFERENCES `DespachosInforme` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_estado_alistamiento` FOREIGN KEY (`idEstadoAlistamiento`) REFERENCES `Estados` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_estado_logistica` FOREIGN KEY (`idEstadoLogistica`) REFERENCES `Estados` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_operador` FOREIGN KEY (`idOperadorAsignado`) REFERENCES `InventarioOperadores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_usuario_asigna` FOREIGN KEY (`idUsuarioUltimaAsignacion`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_usuario_registro` FOREIGN KEY (`idUsuarioRegistro`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamientoAsignaciones`
--
ALTER TABLE `InventarioOrdenesAlistamientoAsignaciones`
  ADD CONSTRAINT `fk_inv_oa_asig_operador` FOREIGN KEY (`idOperador`) REFERENCES `InventarioOperadores` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_asig_orden` FOREIGN KEY (`idOrdenAlistamiento`) REFERENCES `InventarioOrdenesAlistamiento` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_asig_usuario` FOREIGN KEY (`idUsuarioAsigna`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamientoDetalle`
--
ALTER TABLE `InventarioOrdenesAlistamientoDetalle`
  ADD CONSTRAINT `fk_inv_oa_det_orden` FOREIGN KEY (`idOrdenAlistamiento`) REFERENCES `InventarioOrdenesAlistamiento` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_det_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamientoEnvioDetalle`
--
ALTER TABLE `InventarioOrdenesAlistamientoEnvioDetalle`
  ADD CONSTRAINT `fk_inv_oa_env_det_detalle` FOREIGN KEY (`idDetalleOrden`) REFERENCES `InventarioOrdenesAlistamientoDetalle` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_env_det_doc_det` FOREIGN KEY (`idDocumentoDetalle`) REFERENCES `InventarioDocumentoDetalle` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_env_det_doc_lote` FOREIGN KEY (`idDocumentoDetalleLote`) REFERENCES `InventarioDocumentoDetalleLotes` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_env_det_envio` FOREIGN KEY (`idEnvio`) REFERENCES `InventarioOrdenesAlistamientoEnvios` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_env_det_reserva` FOREIGN KEY (`idReservaAlistamiento`) REFERENCES `InventarioOrdenesAlistamientoReservas` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamientoEnvios`
--
ALTER TABLE `InventarioOrdenesAlistamientoEnvios`
  ADD CONSTRAINT `fk_inv_oa_envio_bodega` FOREIGN KEY (`idBodegaOrigen`) REFERENCES `BodegasInventario` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_envio_documento` FOREIGN KEY (`idDocumentoInventario`) REFERENCES `InventarioDocumentos` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_envio_orden` FOREIGN KEY (`idOrdenAlistamiento`) REFERENCES `InventarioOrdenesAlistamiento` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_envio_usuario` FOREIGN KEY (`idUsuarioGenera`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamientoHistorial`
--
ALTER TABLE `InventarioOrdenesAlistamientoHistorial`
  ADD CONSTRAINT `fk_inv_oa_hist_asignacion` FOREIGN KEY (`idAsignacion`) REFERENCES `InventarioOrdenesAlistamientoAsignaciones` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_detalle` FOREIGN KEY (`idDetalleOrden`) REFERENCES `InventarioOrdenesAlistamientoDetalle` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_envio` FOREIGN KEY (`idEnvio`) REFERENCES `InventarioOrdenesAlistamientoEnvios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_estado_alist_anterior` FOREIGN KEY (`idEstadoAlistamientoAnterior`) REFERENCES `Estados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_estado_alist_nuevo` FOREIGN KEY (`idEstadoAlistamientoNuevo`) REFERENCES `Estados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_estado_log_anterior` FOREIGN KEY (`idEstadoLogisticaAnterior`) REFERENCES `Estados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_estado_log_nuevo` FOREIGN KEY (`idEstadoLogisticaNuevo`) REFERENCES `Estados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_movimiento` FOREIGN KEY (`idMovimientoInventario`) REFERENCES `InventarioMovimientos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_operador` FOREIGN KEY (`idOperador`) REFERENCES `InventarioOperadores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_orden` FOREIGN KEY (`idOrdenAlistamiento`) REFERENCES `InventarioOrdenesAlistamiento` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_reserva` FOREIGN KEY (`idReservaAlistamiento`) REFERENCES `InventarioOrdenesAlistamientoReservas` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_hist_usuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesAlistamientoReservas`
--
ALTER TABLE `InventarioOrdenesAlistamientoReservas`
  ADD CONSTRAINT `fk_inv_oa_res_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_res_detalle` FOREIGN KEY (`idDetalleOrden`) REFERENCES `InventarioOrdenesAlistamientoDetalle` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_res_existencia` FOREIGN KEY (`idExistencia`) REFERENCES `InventarioExistencias` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_res_lote` FOREIGN KEY (`idLote`) REFERENCES `InventarioLotes` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_res_ubicacion` FOREIGN KEY (`idUbicacion`) REFERENCES `UbicacionesInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_res_usuario_actualiza` FOREIGN KEY (`idUsuarioActualiza`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_oa_res_usuario_reserva` FOREIGN KEY (`idUsuarioReserva`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioOrdenesCompraDetalle`
--
ALTER TABLE `InventarioOrdenesCompraDetalle`
  ADD CONSTRAINT `fk_compra_detalle` FOREIGN KEY (`idOrdenCompra`) REFERENCES `InventarioOrdenesCompra` (`id`);

--
-- Filtros para la tabla `InventarioOrdenesConteo`
--
ALTER TABLE `InventarioOrdenesConteo`
  ADD CONSTRAINT `fk_inv_orden_conteo_usuario_analiza` FOREIGN KEY (`idUsuarioAnaliza`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_orden_conteo_usuario_finaliza` FOREIGN KEY (`idUsuarioFinaliza`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_orden_conteo_usuario_registro` FOREIGN KEY (`idUsuarioRegistro`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `InventarioSolicitudesConteo`
--
ALTER TABLE `InventarioSolicitudesConteo`
  ADD CONSTRAINT `fk_inv_conteo_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_conteo_estado` FOREIGN KEY (`idEstado`) REFERENCES `Estados` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_sol_conteo_documento_ajuste` FOREIGN KEY (`idDocumentoAjuste`) REFERENCES `InventarioDocumentos` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_sol_conteo_orden` FOREIGN KEY (`idOrdenConteo`) REFERENCES `InventarioOrdenesConteo` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_inv_sol_conteo_usuario_revisa` FOREIGN KEY (`idUsuarioRevisa`) REFERENCES `usuarios` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `PlaneacionCoberturas`
--
ALTER TABLE `PlaneacionCoberturas`
  ADD CONSTRAINT `fk_PlaneacionCoberturas_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturas_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturas_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturas_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`);

--
-- Filtros para la tabla `PlaneacionCoberturasHistorial`
--
ALTER TABLE `PlaneacionCoberturasHistorial`
  ADD CONSTRAINT `fk_PlaneacionCoberturasHistorial_cobertura` FOREIGN KEY (`coberturaId`) REFERENCES `PlaneacionCoberturas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturasHistorial_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturasHistorial_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturasHistorial_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionCoberturasHistorial_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`);

--
-- Filtros para la tabla `PlaneacionIngredientes`
--
ALTER TABLE `PlaneacionIngredientes`
  ADD CONSTRAINT `fk_PlaneacionIngredientes_grupoProducto` FOREIGN KEY (`grupoProductoId`) REFERENCES `GruposProducto` (`id`),
  ADD CONSTRAINT `fk_PlaneacionIngredientes_unidadBase` FOREIGN KEY (`unidadBaseId`) REFERENCES `PlaneacionUnidadesMedida` (`id`);

--
-- Filtros para la tabla `PlaneacionIngredientesEquivalencias`
--
ALTER TABLE `PlaneacionIngredientesEquivalencias`
  ADD CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_ingrediente` FOREIGN KEY (`ingredienteId`) REFERENCES `PlaneacionIngredientes` (`id`),
  ADD CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_presentacion` FOREIGN KEY (`presentacionId`) REFERENCES `PlaneacionPresentaciones` (`id`),
  ADD CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_producto` FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`),
  ADD CONSTRAINT `fk_PlaneacionIngredientesEquivalencias_unidadSalida` FOREIGN KEY (`unidadSalidaId`) REFERENCES `PlaneacionUnidadesMedida` (`id`);

--
-- Filtros para la tabla `PlaneacionInstitucionesEducativas`
--
ALTER TABLE `PlaneacionInstitucionesEducativas`
  ADD CONSTRAINT `fk_planeacion_instituciones_municipio` FOREIGN KEY (`municipioId`) REFERENCES `PlaneacionMunicipios` (`id`);

--
-- Filtros para la tabla `PlaneacionMunicipios`
--
ALTER TABLE `PlaneacionMunicipios`
  ADD CONSTRAINT `fk_PlaneacionMunicipios_departamento` FOREIGN KEY (`departamentoId`) REFERENCES `PlaneacionDepartamentos` (`id`);

--
-- Filtros para la tabla `PlaneacionPreparacionesProductos`
--
ALTER TABLE `PlaneacionPreparacionesProductos`
  ADD CONSTRAINT `fk_PlaneacionPreparacionesProductos_preparacion` FOREIGN KEY (`preparacionId`) REFERENCES `PlaneacionPreparaciones` (`id`),
  ADD CONSTRAINT `fk_PlaneacionPreparacionesProductos_producto` FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`);

--
-- Filtros para la tabla `PlaneacionPresentaciones`
--
ALTER TABLE `PlaneacionPresentaciones`
  ADD CONSTRAINT `fk_PlaneacionPresentaciones_unidad` FOREIGN KEY (`unidadMedidaId`) REFERENCES `PlaneacionUnidadesMedida` (`id`);

--
-- Filtros para la tabla `PlaneacionProductosUnidadesGramaje`
--
ALTER TABLE `PlaneacionProductosUnidadesGramaje`
  ADD CONSTRAINT `fk_PlaneacionProductosUnidadesGramaje_producto` FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProductosUnidadesGramaje_unidad` FOREIGN KEY (`unidadMedidaId`) REFERENCES `PlaneacionUnidadesMedida` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaCiclos`
--
ALTER TABLE `PlaneacionProgramaCiclos`
  ADD CONSTRAINT `fk_PPCiclo_contexto` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`);

--
-- Filtros para la tabla `PlaneacionProgramaCiclosMenus`
--
ALTER TABLE `PlaneacionProgramaCiclosMenus`
  ADD CONSTRAINT `fk_PPCicloMenu_ciclo` FOREIGN KEY (`cicloId`,`programaModalidadId`) REFERENCES `PlaneacionProgramaCiclos` (`id`, `programaModalidadId`),
  ADD CONSTRAINT `fk_PPCicloMenu_menu_modalidad` FOREIGN KEY (`menuModalidadId`,`menuId`,`programaModalidadId`) REFERENCES `PlaneacionProgramaMenusModalidades` (`id`, `menuId`, `programaModalidadId`);

--
-- Filtros para la tabla `PlaneacionProgramaDepartamentos`
--
ALTER TABLE `PlaneacionProgramaDepartamentos`
  ADD CONSTRAINT `fk_PlaneacionProgramaDepartamentos_departamento` FOREIGN KEY (`departamentoId`) REFERENCES `PlaneacionDepartamentos` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaDepartamentos_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaGramajes`
--
ALTER TABLE `PlaneacionProgramaGramajes`
  ADD CONSTRAINT `fk_PlaneacionProgramaGramajes_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaGramajes_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaGramajes_preparacion_producto` FOREIGN KEY (`preparacionId`,`productoId`) REFERENCES `PlaneacionPreparacionesProductos` (`preparacionId`, `productoId`),
  ADD CONSTRAINT `fk_PlaneacionProgramaGramajes_producto_unidad` FOREIGN KEY (`productoId`) REFERENCES `PlaneacionProductosUnidadesGramaje` (`productoId`),
  ADD CONSTRAINT `fk_PlaneacionProgramaGramajes_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaInstituciones`
--
ALTER TABLE `PlaneacionProgramaInstituciones`
  ADD CONSTRAINT `fk_PlaneacionProgramaInstituciones_institucion` FOREIGN KEY (`institucionId`) REFERENCES `PlaneacionInstitucionesEducativas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaInstituciones_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaMenus`
--
ALTER TABLE `PlaneacionProgramaMenus`
  ADD CONSTRAINT `fk_PPMenu_contexto` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`),
  ADD CONSTRAINT `fk_PPMenu_programa_directo` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaMenusModalidades`
--
ALTER TABLE `PlaneacionProgramaMenusModalidades`
  ADD CONSTRAINT `fk_PPMenuModalidad_contexto` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`),
  ADD CONSTRAINT `fk_PPMenuModalidad_menu_programa` FOREIGN KEY (`menuId`,`programaId`) REFERENCES `PlaneacionProgramaMenus` (`id`, `programaId`);

--
-- Filtros para la tabla `PlaneacionProgramaMenusPreparaciones`
--
ALTER TABLE `PlaneacionProgramaMenusPreparaciones`
  ADD CONSTRAINT `fk_PPMenuPreparacion_menu` FOREIGN KEY (`menuId`,`programaModalidadId`) REFERENCES `PlaneacionProgramaMenus` (`id`, `programaModalidadId`),
  ADD CONSTRAINT `fk_PPMenuPreparacion_menu_directo` FOREIGN KEY (`menuId`) REFERENCES `PlaneacionProgramaMenus` (`id`),
  ADD CONSTRAINT `fk_PPMenuPreparacion_preparacion` FOREIGN KEY (`preparacionId`) REFERENCES `PlaneacionPreparaciones` (`id`),
  ADD CONSTRAINT `fk_PPMenuPreparacion_vinculo` FOREIGN KEY (`programaModalidadPreparacionId`,`programaModalidadId`,`preparacionId`) REFERENCES `PlaneacionProgramaModalidadPreparaciones` (`id`, `programaModalidadId`, `preparacionId`);

--
-- Filtros para la tabla `PlaneacionProgramaMenusPreparacionesConfirmaciones`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesConfirmaciones`
  ADD CONSTRAINT `fk_PPMenuPrepConfirmacion_modalidad` FOREIGN KEY (`menuModalidadId`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaMenusModalidades` (`id`, `menuId`, `programaModalidadId`, `programaId`, `modalidadId`),
  ADD CONSTRAINT `fk_PPMenuPrepConfirmacion_preparacion` FOREIGN KEY (`menuPreparacionId`,`menuId`) REFERENCES `PlaneacionProgramaMenusPreparaciones` (`id`, `menuId`);

--
-- Filtros para la tabla `PlaneacionProgramaMenusPreparacionesGramajes`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesGramajes`
  ADD CONSTRAINT `fk_PPMenuPrepGramaje_grupo_contexto` FOREIGN KEY (`programaModalidadGrupoId`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`) REFERENCES `PlaneacionProgramaModalidadGruposBeneficiarios` (`id`, `programaModalidadId`, `programaId`, `modalidadId`, `grupoBeneficiarioId`),
  ADD CONSTRAINT `fk_PPMenuPrepGramaje_modalidad_contexto` FOREIGN KEY (`menuModalidadId`,`menuId`,`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaMenusModalidades` (`id`, `menuId`, `programaModalidadId`, `programaId`, `modalidadId`),
  ADD CONSTRAINT `fk_PPMenuPrepGramaje_origen` FOREIGN KEY (`gramajeOrigenId`) REFERENCES `PlaneacionProgramaGramajes` (`id`),
  ADD CONSTRAINT `fk_PPMenuPrepGramaje_producto_contexto` FOREIGN KEY (`menuPreparacionProductoId`,`menuPreparacionId`,`menuId`,`productoId`) REFERENCES `PlaneacionProgramaMenusPreparacionesProductos` (`id`, `menuPreparacionId`, `menuId`, `productoId`),
  ADD CONSTRAINT `fk_PPMenuPrepGramaje_unidad` FOREIGN KEY (`productoId`) REFERENCES `PlaneacionProductosUnidadesGramaje` (`productoId`);

--
-- Filtros para la tabla `PlaneacionProgramaMenusPreparacionesProductos`
--
ALTER TABLE `PlaneacionProgramaMenusPreparacionesProductos`
  ADD CONSTRAINT `fk_PPMenuPrepProducto_preparacion_menu` FOREIGN KEY (`menuPreparacionId`,`menuId`) REFERENCES `PlaneacionProgramaMenusPreparaciones` (`id`, `menuId`),
  ADD CONSTRAINT `fk_PPMenuPrepProducto_producto` FOREIGN KEY (`productoId`) REFERENCES `ProductosCatalogo` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaModalidades`
--
ALTER TABLE `PlaneacionProgramaModalidades`
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidades_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `PlaneacionModalidadesAlimentarias` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidades_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaModalidadGrupoRangosEdad`
--
ALTER TABLE `PlaneacionProgramaModalidadGrupoRangosEdad`
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidadGrupoRangos_configuracion` FOREIGN KEY (`programaModalidadGrupoId`) REFERENCES `PlaneacionProgramaModalidadGruposBeneficiarios` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaModalidadGruposBeneficiarios`
--
ALTER TABLE `PlaneacionProgramaModalidadGruposBeneficiarios`
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidadGrupos_ciclo_modalidad` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`),
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidadGrupos_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `PlaneacionGruposBeneficiarios` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaModalidadPreparaciones`
--
ALTER TABLE `PlaneacionProgramaModalidadPreparaciones`
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidadPreparaciones_ciclo` FOREIGN KEY (`programaModalidadId`,`programaId`,`modalidadId`) REFERENCES `PlaneacionProgramaModalidades` (`id`, `programaId`, `modalidadId`),
  ADD CONSTRAINT `fk_PlaneacionProgramaModalidadPreparaciones_preparacion` FOREIGN KEY (`preparacionId`) REFERENCES `PlaneacionPreparaciones` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaMunicipios`
--
ALTER TABLE `PlaneacionProgramaMunicipios`
  ADD CONSTRAINT `fk_PlaneacionProgramaMunicipios_municipio` FOREIGN KEY (`municipioId`) REFERENCES `PlaneacionMunicipios` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaMunicipios_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`);

--
-- Filtros para la tabla `PlaneacionProgramaSedes`
--
ALTER TABLE `PlaneacionProgramaSedes`
  ADD CONSTRAINT `fk_PlaneacionProgramaSedes_institucion` FOREIGN KEY (`institucionId`) REFERENCES `PlaneacionInstitucionesEducativas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaSedes_programa` FOREIGN KEY (`programaId`) REFERENCES `PlaneacionProgramas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaSedes_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`),
  ADD CONSTRAINT `fk_PlaneacionProgramaSedes_vinculo_padre` FOREIGN KEY (`programaInstitucionId`,`programaId`,`institucionId`) REFERENCES `PlaneacionProgramaInstituciones` (`id`, `programaId`, `institucionId`);

--
-- Filtros para la tabla `PlaneacionSedesEducativas`
--
ALTER TABLE `PlaneacionSedesEducativas`
  ADD CONSTRAINT `fk_planeacion_sedes_municipio` FOREIGN KEY (`municipioId`) REFERENCES `PlaneacionMunicipios` (`id`);

--
-- Filtros para la tabla `PlaneacionSedesInstituciones`
--
ALTER TABLE `PlaneacionSedesInstituciones`
  ADD CONSTRAINT `fk_planeacion_sede_institucion_institucion` FOREIGN KEY (`institucionId`) REFERENCES `PlaneacionInstitucionesEducativas` (`id`),
  ADD CONSTRAINT `fk_planeacion_sede_institucion_sede` FOREIGN KEY (`sedeId`) REFERENCES `PlaneacionSedesEducativas` (`id`);

--
-- Filtros para la tabla `ProductosCodigosBarras`
--
ALTER TABLE `ProductosCodigosBarras`
  ADD CONSTRAINT `fk_codigos_barras_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `ProductosInventarioConfig`
--
ALTER TABLE `ProductosInventarioConfig`
  ADD CONSTRAINT `fk_producto_inv_config_producto` FOREIGN KEY (`idProducto`) REFERENCES `ProductosCatalogo` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_producto_inv_config_tipo` FOREIGN KEY (`idTipoProductoInventario`) REFERENCES `TiposProductoInventario` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `RolesPermisos`
--
ALTER TABLE `RolesPermisos`
  ADD CONSTRAINT `fk_roles_permisos_permiso` FOREIGN KEY (`idPermiso`) REFERENCES `Permisos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_roles_permisos_rol` FOREIGN KEY (`idRol`) REFERENCES `Roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `RutasAgrupadasColegios`
--
ALTER TABLE `RutasAgrupadasColegios`
  ADD CONSTRAINT `fk_ruta_agrupada_colegio` FOREIGN KEY (`idRutaAgrupada`) REFERENCES `RutasAgrupadas` (`id`);

--
-- Filtros para la tabla `UbicacionesInventario`
--
ALTER TABLE `UbicacionesInventario`
  ADD CONSTRAINT `fk_ubicacion_bodega` FOREIGN KEY (`idBodega`) REFERENCES `BodegasInventario` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usuarios_rol` FOREIGN KEY (`rol`) REFERENCES `Roles` (`id`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `UsuariosPermisos`
--
ALTER TABLE `UsuariosPermisos`
  ADD CONSTRAINT `fk_usuarios_permisos_permiso` FOREIGN KEY (`idPermiso`) REFERENCES `Permisos` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_usuarios_permisos_usuario` FOREIGN KEY (`idUsuario`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
