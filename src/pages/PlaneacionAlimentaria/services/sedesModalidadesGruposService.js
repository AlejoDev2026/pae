import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Programas/`;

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

export const listarSedesModalidadesGrupos = (programaId, signal) => solicitar("PlaneacionProgramaSedesModalidadesGruposListar.php", { params: { programaId }, signal });
export const datosSedesModalidadesGrupos = (programaId, signal) => solicitar("PlaneacionProgramaSedesModalidadesGruposDatos.php", { params: { programaId }, signal });
export const detalleSedeModalidadesGrupos = (programaId, sedeId, signal) => solicitar("PlaneacionProgramaSedesModalidadesGruposDetalle.php", { params: { programaId, sedeId }, signal });
export const historialSedeModalidadesGrupos = (programaId, sedeId, signal) => solicitar("PlaneacionProgramaSedesModalidadesGruposHistorial.php", { params: { programaId, sedeId }, signal });
export const guardarSedeModalidadesGrupos = (body) => solicitar("PlaneacionProgramaSedesModalidadesGruposGuardar.php", { method: "POST", body });
export const guardarConfiguracionSedeCobertura = (body) => solicitar("PlaneacionProgramaSedeConfiguracionGuardar.php", { method: "POST", body });
export const inactivarConfiguracionSede = (body) => solicitar("PlaneacionProgramaSedeConfiguracionInactivar.php", { method: "POST", body });
export const reactivarConfiguracionSede = (body) => solicitar("PlaneacionProgramaSedeConfiguracionReactivar.php", { method: "POST", body });
export const retirarSedeModalidadesGrupos = (body) => solicitar("PlaneacionProgramaSedesModalidadesGruposRetirar.php", { method: "POST", body });
export const detalleRangosNutricionales = (programaId, configuracionNutricionalId, signal) => solicitar("PlaneacionProgramaModalidadGrupoRangosDetalle.php", { params: { programaId, configuracionNutricionalId }, signal });
export const guardarRangosNutricionales = (body) => solicitar("PlaneacionProgramaModalidadGrupoRangosGuardar.php", { method: "POST", body });
