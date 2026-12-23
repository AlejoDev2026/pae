import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Modalidades/`;

const solicitar = async (archivo, { method = "GET", params, body, signal } = {}) => {
  const url = new URL(`${baseUrl}${archivo}`);
  Object.entries(params || {}).forEach(([clave, valor]) => {
    if (valor !== "" && valor !== null && valor !== undefined) url.searchParams.set(clave, String(valor));
  });

  const respuesta = await fetch(url, {
    method,
    signal,
    headers: {
      Authorization: `Bearer ${localStorage.getItem("st") || ""}`,
      ...(body ? { "Content-Type": "application/json" } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });

  let json;
  try {
    json = await respuesta.json();
  } catch {
    throw new Error("El servicio devolvió una respuesta no válida.");
  }

  if (!respuesta.ok || json.rpta !== "si") {
    const error = new Error(json.mensaje || "No fue posible procesar la solicitud.");
    error.tipoError = json.tipoError;
    error.status = respuesta.status;
    throw error;
  }

  return json;
};

export const listarModalidades = (params, signal) => solicitar("PlaneacionModalidadesListar.php", { params, signal });
export const crearModalidad = (datos) => solicitar("PlaneacionModalidadesCrear.php", { method: "POST", body: datos });
export const actualizarModalidad = (datos) => solicitar("PlaneacionModalidadesActualizar.php", { method: "POST", body: datos });
export const cambiarEstadoModalidad = (idModalidad, estado) => solicitar("PlaneacionModalidadesCambiarEstado.php", { method: "POST", body: { idModalidad, estado } });
export const listarModalidadesPrograma = (params, signal) => solicitar("PlaneacionProgramaModalidadesListar.php", { params, signal });
export const vincularModalidadPrograma = (idPrograma, modalidadId) => solicitar("PlaneacionProgramaModalidadesVincular.php", { method: "POST", body: { idPrograma, modalidadId } });
export const desvincularModalidadPrograma = (idPrograma, modalidadId) => solicitar("PlaneacionProgramaModalidadesDesvincular.php", { method: "POST", body: { idPrograma, modalidadId } });
