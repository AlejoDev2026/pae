import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Territorios/`;
const solicitar = async (archivo, { method = "GET", params, body, signal } = {}) => {
  const url = new URL(`${baseUrl}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => { if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor)); });
  const respuesta = await fetch(url, { method, signal, headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}`, ...(body ? { "Content-Type": "application/json" } : {}) }, body: body ? JSON.stringify(body) : undefined });
  let json; try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvio una respuesta no valida"); }
  if (!respuesta.ok || json.rpta !== "si") throw new Error(json.mensaje || "No fue posible procesar la solicitud");
  return json;
};
export const listarDepartamentos = (params, signal) => solicitar("PlaneacionDepartamentosListar.php", { params, signal });
export const cambiarEstadoDepartamento = (datos) => solicitar("PlaneacionDepartamentosCambiarEstado.php", { method: "POST", body: datos });
export const departamentosHabilitados = (idPrograma, signal) => solicitar("PlaneacionDepartamentosHabilitados.php", { params: { idPrograma }, signal });
export const listarMunicipios = (params, signal) => solicitar("PlaneacionMunicipiosListar.php", { params, signal });
export const cambiarEstadoMunicipio = (datos) => solicitar("PlaneacionMunicipiosCambiarEstado.php", { method: "POST", body: datos });
