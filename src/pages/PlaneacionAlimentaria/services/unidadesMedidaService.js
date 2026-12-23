import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/UnidadesMedida/`;

async function solicitar(archivo, { method = "GET", params, body, signal } = {}) {
  const url = new URL(`${baseUrl}${archivo}`);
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
    throw error;
  }
  return json;
}

export const listarUnidadesMedida = (params, signal) => solicitar("PlaneacionUnidadesMedidaListar.php", { params, signal });
export const verUnidadMedida = (idUnidad, signal) => solicitar("PlaneacionUnidadesMedidaVer.php", { params: { idUnidad }, signal });
export const crearUnidadMedida = (datos) => solicitar("PlaneacionUnidadesMedidaCrear.php", { method: "POST", body: datos });
export const actualizarUnidadMedida = (datos) => solicitar("PlaneacionUnidadesMedidaActualizar.php", { method: "POST", body: datos });
export const cambiarEstadoUnidadMedida = (idUnidad, estado) => solicitar("PlaneacionUnidadesMedidaCambiarEstado.php", { method: "POST", body: { idUnidad, estado } });
