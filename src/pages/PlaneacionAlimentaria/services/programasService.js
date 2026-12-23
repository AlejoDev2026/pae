import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Programas/`;

const solicitar = async (archivo, { method = "GET", params, body, signal } = {}, urlBase = baseUrl) => {
  const url = new URL(`${urlBase}${archivo}`);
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
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvio una respuesta no valida"); }
  if (!respuesta.ok || json.rpta !== "si") throw new Error(json.mensaje || "No fue posible procesar la solicitud");
  return json;
};

export const listarProgramas = (params, signal) => solicitar("PlaneacionProgramasListar.php", { params, signal });
export const detallePrograma = (idPrograma, signal) => solicitar("PlaneacionProgramasDetalle.php", { params: { idPrograma }, signal });
export const crearPrograma = (datos) => solicitar("PlaneacionProgramasCrear.php", { method: "POST", body: datos });
export const actualizarPrograma = (datos) => solicitar("PlaneacionProgramasActualizar.php", { method: "POST", body: datos });
export const cambiarEstadoPrograma = (idPrograma, estado) => solicitar("PlaneacionProgramasCambiarEstado.php", { method: "POST", body: { idPrograma, estado } });
export const listarInstitucionesPrograma = (params, signal) => solicitar("PlaneacionProgramaInstitucionesListar.php", { params, signal });
export const vincularInstitucionPrograma = (datos) => solicitar("PlaneacionProgramaInstitucionesVincular.php", { method: "POST", body: datos });
export const desvincularInstitucionPrograma = (datos) => solicitar("PlaneacionProgramaInstitucionesDesvincular.php", { method: "POST", body: datos });
export const listarSedesPrograma = (params, signal) => solicitar("PlaneacionProgramaSedesListar.php", { params, signal });
export const vincularSedePrograma = (datos) => solicitar("PlaneacionProgramaSedesVincular.php", { method: "POST", body: datos });
export const desvincularSedePrograma = (datos) => solicitar("PlaneacionProgramaSedesDesvincular.php", { method: "POST", body: datos });
