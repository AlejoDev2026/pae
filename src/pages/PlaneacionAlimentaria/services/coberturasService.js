import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Coberturas/`;

const solicitar = async (archivo, { method = "GET", params, body, signal } = {}) => {
  const url = new URL(`${baseUrl}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || json.rpta !== "si") { const error = new Error(json.mensaje || "No fue posible procesar la solicitud."); error.status = respuesta.status; error.tipoError = json.tipoError; throw error; }
  return json;
};

export const listarCoberturasSedes = (params, signal) => solicitar("PlaneacionCoberturasSedesListar.php", { params, signal });
export const detalleCoberturaSede = (params, signal) => solicitar("PlaneacionCoberturasSedeDetalle.php", { params, signal });
export const guardarCoberturas = (datos) => solicitar("PlaneacionCoberturasGuardar.php", { method: "POST", body: datos });
export const historialCoberturas = (params, signal) => solicitar("PlaneacionCoberturasHistorial.php", { params, signal });
export const obtenerFormatoCoberturasImportacion = (params, signal) => solicitar("PlaneacionCoberturasImportacionFormato.php", { params, signal });
export const validarFormatoCoberturasImportacion = (datos) => solicitar("PlaneacionCoberturasImportacionValidar.php", { method: "POST", body: datos });
export const previsualizarFormatoCoberturasImportacion = (datos) => solicitar("PlaneacionCoberturasImportacionPrevisualizar.php", { method: "POST", body: datos });
export const confirmarFormatoCoberturasImportacion = (datos) => solicitar("PlaneacionCoberturasImportacionConfirmar.php", { method: "POST", body: datos });
