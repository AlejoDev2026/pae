import { API_BASE } from "../../../constants";

const basePreparaciones = `${API_BASE}PlaneacionAlimentaria/Preparaciones/`;
const baseProductos = `${API_BASE}PlaneacionAlimentaria/Ingredientes/`;

async function solicitar(urlBase, archivo, { method = "GET", params, body, signal } = {}) {
  const url = new URL(`${urlBase}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || (json.rpta !== "si" && json.rpta !== true)) { const error = new Error(json.mensaje || "No fue posible procesar la solicitud."); error.status = respuesta.status; error.tipoError = json.tipoError; throw error; }
  return json;
}

export const listarPreparaciones = (params, signal) => solicitar(basePreparaciones, "PlaneacionPreparacionesListar.php", { params, signal });
export const verPreparacion = (idPreparacion, signal) => solicitar(basePreparaciones, "PlaneacionPreparacionesVer.php", { params: { idPreparacion }, signal });
export const guardarPreparacion = (datos) => solicitar(basePreparaciones, "PlaneacionPreparacionesGuardar.php", { method: "POST", body: datos });
export const cambiarEstadoPreparacion = (idPreparacion, estado) => solicitar(basePreparaciones, "PlaneacionPreparacionesCambiarEstado.php", { method: "POST", body: { idPreparacion, estado } });
export const buscarProductosComercialesPreparacion = (params, signal) => solicitar(baseProductos, "PlaneacionProductosComercialesBuscar.php", { params, signal });
