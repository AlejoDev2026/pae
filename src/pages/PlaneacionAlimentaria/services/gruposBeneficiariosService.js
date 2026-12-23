import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/GruposBeneficiarios/`;

const solicitar = async (archivo, { method = "GET", params, body, signal } = {}) => {
  const url = new URL(`${baseUrl}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || json.rpta !== "si") { const error = new Error(json.mensaje || "No fue posible procesar la solicitud."); error.status = respuesta.status; error.tipoError = json.tipoError; throw error; }
  return json;
};

export const listarGruposBeneficiarios = (params, signal) => solicitar("PlaneacionGruposBeneficiariosListar.php", { params, signal });
export const crearGrupoBeneficiario = (datos) => solicitar("PlaneacionGruposBeneficiariosCrear.php", { method: "POST", body: datos });
export const actualizarGrupoBeneficiario = (datos) => solicitar("PlaneacionGruposBeneficiariosActualizar.php", { method: "POST", body: datos });
export const cambiarEstadoGrupoBeneficiario = (idGrupo, estado) => solicitar("PlaneacionGruposBeneficiariosCambiarEstado.php", { method: "POST", body: { idGrupo, estado } });
export const listarConfiguracionesGrupo = (params, signal) => solicitar("PlaneacionProgramaModalidadGruposListar.php", { params, signal });
export const configurarGrupoProgramaModalidad = (datos) => solicitar("PlaneacionProgramaModalidadGruposConfigurar.php", { method: "POST", body: datos });
export const modificarGrupoProgramaModalidad = (datos) => solicitar("PlaneacionProgramaModalidadGruposModificar.php", { method: "POST", body: datos });
export const retirarGrupoProgramaModalidad = (datos) => solicitar("PlaneacionProgramaModalidadGruposRetirar.php", { method: "POST", body: datos });
export const historialGrupoProgramaModalidad = (params, signal) => solicitar("PlaneacionProgramaModalidadGruposHistorial.php", { params, signal });
