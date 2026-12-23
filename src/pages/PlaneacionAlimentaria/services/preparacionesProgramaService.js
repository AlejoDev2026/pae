import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Programas/`;
async function solicitar(archivo, { method = "GET", params, body, signal } = {}) {
  const url = new URL(`${baseUrl}${archivo}`); Object.entries(params || {}).forEach(([k, v]) => { if (v !== "" && v !== null && v !== undefined) url.searchParams.set(k, String(v)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json; try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || json.rpta !== "si") { const error = new Error(json.mensaje || "No fue posible procesar la solicitud."); error.status = respuesta.status; error.tipoError = json.tipoError; throw error; }
  return json;
}
export const listarPreparacionesPrograma = (params, signal) => solicitar("PlaneacionProgramaModalidadPreparacionesListar.php", { params, signal });
export const disponiblesPreparacionesPrograma = (params, signal) => solicitar("PlaneacionProgramaModalidadPreparacionesDisponibles.php", { params, signal });
export const vincularPreparacionesPrograma = (datos) => solicitar("PlaneacionProgramaModalidadPreparacionesVincular.php", { method: "POST", body: datos });
export const desvincularPreparacionPrograma = (datos) => solicitar("PlaneacionProgramaModalidadPreparacionesDesvincular.php", { method: "POST", body: datos });
