import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Programas/`;
async function solicitar(archivo, { method = "GET", params, body, signal } = {}) {
  const url = new URL(`${baseUrl}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json; try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || json?.rpta !== "si") { const error = new Error(json?.mensaje || "No fue posible procesar la solicitud."); error.status = respuesta.status; error.tipoError = json?.tipoError; error.rpta = json?.rpta; error.data = json?.data; error.respuesta = json; throw error; }
  return json;
}
export const listarMenus = (params, signal) => solicitar("PlaneacionMenusListar.php", { params, signal });
export const listarCalendario = (params, signal) => solicitar("PlaneacionCalendarioListar.php", { params, signal });
export const listarMenusCalendarioDisponibles = (params, signal) => solicitar("PlaneacionCalendarioMenusDisponibles.php", { params, signal });
export const detalleCalendario = (params, signal) => solicitar("PlaneacionCalendarioDetalle.php", { params, signal });
export const historialCalendario = (params, signal) => solicitar("PlaneacionCalendarioHistorial.php", { params, signal });
export const diagnosticoCalendario = (params, signal) => solicitar("PlaneacionCalendarioDiagnostico.php", { params, signal });
export const guardarCalendario = body => {
  const operacion = body.operacion || "AGREGAR";
  const payload = { ...body, operacion };
  if (operacion === "AGREGAR") delete payload.programacionIdEsperada;
  return solicitar("PlaneacionCalendarioGuardar.php", { method: "POST", body: payload });
};
export const moverCalendario = body => {
  const payload = { ...body };
  delete payload.programacionDestinoIdEsperada;
  return solicitar("PlaneacionCalendarioMover.php", { method: "POST", body: payload });
};
export const retirarCalendario = body => solicitar("PlaneacionCalendarioRetirar.php", { method: "POST", body });
export const detalleMenu = (params, signal) => solicitar("PlaneacionMenuDetalle.php", { params, signal });
export const guardarMenu = (datos) => solicitar("PlaneacionMenuGuardar.php", { method: "POST", body: datos });
export const cambiarEstadoMenu = (datos) => solicitar("PlaneacionMenuCambiarEstado.php", { method: "POST", body: datos });
export const preparacionesMenu = (params, signal) => solicitar("PlaneacionMenuPreparacionesDisponibles.php", { params, signal });
export const listarCiclos = (params, signal) => solicitar("PlaneacionCiclosListar.php", { params, signal });
export const detalleCiclo = (params, signal) => solicitar("PlaneacionCicloDetalle.php", { params, signal });
export const guardarCiclo = (datos) => solicitar("PlaneacionCicloGuardar.php", { method: "POST", body: datos });
export const cambiarEstadoCiclo = (datos) => solicitar("PlaneacionCicloCambiarEstado.php", { method: "POST", body: datos });
export const menusCiclo = (params, signal) => solicitar("PlaneacionCicloMenusDisponibles.php", { params, signal });
const historialConfirmacionesCache = new Map();
let programaReferencia = null;
export const establecerProgramaReferencia = (programa) => { programaReferencia = programa || null; };
const fechaHoyBogota = () => new Intl.DateTimeFormat("en-CA", { timeZone: "America/Bogota", year: "numeric", month: "2-digit", day: "2-digit" }).format(new Date());
const conFechaReferencia = (datos) => {
  const fecha = datos.fechaReferencia || fechaHoyBogota();
  const inicio = programaReferencia?.fechaInicio;
  const fin = programaReferencia?.fechaFin;
  return { ...datos, fechaReferencia: inicio && fecha < inicio ? inicio : fin && fecha > fin ? fin : fecha };
};
const invalidarHistorialConfirmaciones = (datos) => historialConfirmacionesCache.delete(`${datos.programaId}:${datos.menuId}:${datos.menuPreparacionId}`);
export const indicadoresMenu = (params, signal) => solicitar("PlaneacionMenuIndicadores.php", { params: conFechaReferencia(params), signal });
export const matrizGramajesMenu = (params, signal) => solicitar("PlaneacionMenuPreparacionGramajesMatriz.php", { params: conFechaReferencia(params), signal });
export const guardarGramajesMenu = async (body) => { const respuesta = await solicitar("PlaneacionMenuPreparacionGramajesGuardar.php", { method: "POST", body: conFechaReferencia(body) }); invalidarHistorialConfirmaciones(body); return respuesta; };
export const revisionPreparacionMenu = (params, signal) => solicitar("PlaneacionMenuPreparacionRevision.php", { params: conFechaReferencia(params), signal });
export const confirmarPreparacionMenu = async (body) => { const respuesta = await solicitar("PlaneacionMenuPreparacionConfirmar.php", { method: "POST", body: conFechaReferencia(body) }); invalidarHistorialConfirmaciones(body); return respuesta; };
export const ingredientesPreparacionMenu = (params, signal) => solicitar("PlaneacionMenuPreparacionIngredientesListar.php", { params, signal });
export const inicializarIngredientesPreparacionMenu = async (body) => { const respuesta = await solicitar("PlaneacionMenuPreparacionIngredientesInicializar.php", { method: "POST", body }); invalidarHistorialConfirmaciones(body); return respuesta; };
export const preparacionesMenuListar = (params, signal) => solicitar("PlaneacionMenuPreparacionesListar.php", { params, signal });
export const vincularPreparacionesMenu = (body) => solicitar("PlaneacionMenuPreparacionesVincular.php", { method: "POST", body });
export const desvincularPreparacionMenu = (body) => solicitar("PlaneacionMenuPreparacionesDesvincular.php", { method: "POST", body });
export const modalidadesMenuDisponibles = (params, signal) => solicitar("PlaneacionMenuModalidadesDisponibles.php", { params, signal });
export const vincularModalidadesMenu = (body) => solicitar("PlaneacionMenuModalidadesVincular.php", { method: "POST", body });
export const desvincularModalidadMenu = (body) => solicitar("PlaneacionMenuModalidadesDesvincular.php", { method: "POST", body });
export const ingredientesMenuDisponibles = (params, signal) => solicitar("PlaneacionMenuPreparacionIngredientesDisponibles.php", { params, signal });
export const agregarIngredientesMenu = async (body) => { const respuesta = await solicitar("PlaneacionMenuPreparacionIngredientesAgregar.php", { method: "POST", body }); invalidarHistorialConfirmaciones(body); return respuesta; };
export const retirarIngredienteMenu = async (body) => { const respuesta = await solicitar("PlaneacionMenuPreparacionIngredientesRetirar.php", { method: "POST", body }); invalidarHistorialConfirmaciones(body); return respuesta; };
export const historialConfirmacionesMenu = (params, signal) => {
  const clave = `${params.programaId}:${params.menuId}:${params.menuPreparacionId}`;
  if (!historialConfirmacionesCache.has(clave)) {
    const consulta = solicitar("PlaneacionMenuPreparacionConfirmacionesHistorial.php", { params }).catch((error) => { historialConfirmacionesCache.delete(clave); throw error; });
    historialConfirmacionesCache.set(clave, consulta);
  }
  return historialConfirmacionesCache.get(clave);
};
export const anularConfirmacionMenu = async (body) => {
  const respuesta = await solicitar("PlaneacionMenuPreparacionConfirmacionAnular.php", { method: "POST", body });
  invalidarHistorialConfirmaciones(body);
  return respuesta;
};
