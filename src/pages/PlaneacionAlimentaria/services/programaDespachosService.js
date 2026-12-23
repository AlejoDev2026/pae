import { API_BASE } from "../../../constants";

const base = `${API_BASE}PlaneacionAlimentaria/Despachos/`;

async function solicitar(archivo, { method = "GET", params, body, signal } = {}) {
  const url = new URL(`${base}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => {
    if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor));
  });
  const respuesta = await fetch(url, {
    method,
    signal,
    headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || json.rpta !== "si") {
    const error = new Error(json.mensaje || "No fue posible procesar la solicitud.");
    error.status = respuesta.status;
    error.tipoError = json.tipoError;
    error.data = json.data;
    throw error;
  }
  return json;
}

export const consultarDatosDespacho = (params, signal) => solicitar("PlaneacionProgramaDespachosDatos.php", { params, signal });
export const consultarVistaPreviaDespacho = (body, signal) => solicitar("PlaneacionProgramaDespachosVistaPrevia.php", { method: "POST", body, signal });
export const generarDespachoPrograma = (body) => solicitar("PlaneacionProgramaDespachosGenerar.php", { method: "POST", body });
