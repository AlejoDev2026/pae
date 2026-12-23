import { API_BASE } from "../../../constants";

const baseIngredientes = `${API_BASE}PlaneacionAlimentaria/Ingredientes/`;

async function solicitar(urlBase, archivo, { method = "GET", params, body, signal } = {}) {
  const url = new URL(`${urlBase}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || (json.rpta !== "si" && json.rpta !== true)) { const error = new Error(json.mensaje || "No fue posible procesar la solicitud."); error.status = respuesta.status; error.tipoError = json.tipoError; throw error; }
  return json;
}

export const listarIngredientes = (params, signal) => solicitar(baseIngredientes, "PlaneacionIngredientesListar.php", { params, signal });
export const verIngrediente = (idIngrediente, signal) => solicitar(baseIngredientes, "PlaneacionIngredientesVer.php", { params: { idIngrediente }, signal });
export const crearIngrediente = (datos) => solicitar(baseIngredientes, "PlaneacionIngredientesCrear.php", { method: "POST", body: datos });
export const actualizarIngrediente = (datos) => solicitar(baseIngredientes, "PlaneacionIngredientesActualizar.php", { method: "POST", body: datos });
export const cambiarEstadoIngrediente = (idIngrediente, estado) => solicitar(baseIngredientes, "PlaneacionIngredientesCambiarEstado.php", { method: "POST", body: { idIngrediente, estado } });
export const listarUnidadesActivas = (signal) => solicitar(`${API_BASE}PlaneacionAlimentaria/UnidadesMedida/`, "PlaneacionUnidadesMedidaListar.php", { params: { estado: 1, limite: 100 }, signal });
export const listarGruposProducto = (signal) => solicitar(`${API_BASE}Inventario/Productos/`, "InventarioProductosFormData.php", { signal });
export const buscarProductosComerciales = (params, signal) => solicitar(baseIngredientes, "PlaneacionProductosComercialesBuscar.php", { params, signal });
export const verProductoComercial = (productoId, signal) => solicitar(baseIngredientes, "PlaneacionProductosComercialesVer.php", { params: { productoId }, signal });
export const guardarConfiguracionIngrediente = (datos) => solicitar(baseIngredientes, "PlaneacionIngredientesGuardarConfiguracion.php", { method: "POST", body: datos });
export const listarProductosIngrediente = (params, signal) => solicitar(baseIngredientes, "PlaneacionIngredientesProductosListar.php", { params, signal });
export const previsualizarConfiguracionIngrediente = (datos, signal) => solicitar(baseIngredientes, "PlaneacionIngredientesConfiguracionPrevisualizar.php", { method: "POST", body: datos, signal });

const baseEquivalencias = `${API_BASE}PlaneacionAlimentaria/Equivalencias/`;
export const historialEquivalencia = (ingredienteId, productoId, signal) => solicitar(baseEquivalencias, "PlaneacionEquivalenciasHistorial.php", { params: { ingredienteId, productoId }, signal });
export const versionarEquivalencia = (datos) => solicitar(baseEquivalencias, "PlaneacionEquivalenciasVersionar.php", { method: "POST", body: datos });
export const cerrarVigenciaEquivalencia = (idEquivalencia, vigenciaHasta) => solicitar(baseEquivalencias, "PlaneacionEquivalenciasCerrarVigencia.php", { method: "POST", body: { idEquivalencia, vigenciaHasta } });
export const cancelarEquivalencia = (idEquivalencia) => solicitar(baseEquivalencias, "PlaneacionEquivalenciasCancelar.php", { method: "POST", body: { idEquivalencia } });
