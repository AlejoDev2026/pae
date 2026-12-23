import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/InstitucionesEducativas/`;
const solicitar = async (archivo, { method = "GET", params, body, signal } = {}) => {
  const url = new URL(`${baseUrl}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json; try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvio una respuesta no valida"); }
  if (!respuesta.ok || json.rpta !== "si") throw new Error(json.mensaje || "No fue posible procesar la solicitud");
  return json;
};
export const listarInstituciones = (params, signal) => solicitar("PlaneacionInstitucionesListar.php", { params, signal });
export const detalleInstitucion = (idInstitucion, signal) => solicitar("PlaneacionInstitucionesDetalle.php", { params: { idInstitucion }, signal });
export const crearInstitucion = (datos) => solicitar("PlaneacionInstitucionesCrear.php", { method: "POST", body: datos });
export const actualizarInstitucion = (datos) => solicitar("PlaneacionInstitucionesActualizar.php", { method: "POST", body: datos });
export const cambiarEstadoInstitucion = (idInstitucion, estado) => solicitar("PlaneacionInstitucionesCambiarEstado.php", { method: "POST", body: { idInstitucion, estado } });
export const listarDepartamentosInstituciones = (signal) => solicitar("PlaneacionInstitucionesDepartamentos.php", { signal });
export const listarMunicipiosInstituciones = (departamentoId, signal) => solicitar("PlaneacionInstitucionesMunicipios.php", { params: { departamentoId }, signal });
