import { API_BASE } from "../../../constants";

const baseUrl = `${API_BASE}PlaneacionAlimentaria/Minutas/`;

const mensajeJson = async (respuesta) => {
  try {
    const data = await respuesta.json();
    return data?.mensaje || "No fue posible descargar el formato de minutas.";
  } catch {
    return "No fue posible descargar el formato de minutas.";
  }
};

const normalizarNombreModalidad = (modalidadNombre) => String(modalidadNombre || "MODALIDAD")
  .normalize("NFD")
  .replace(/[\u0300-\u036f]/g, "")
  .replace(/[^A-Za-z0-9_-]+/g, "_")
  .replace(/^_+|_+$/g, "") || "MODALIDAD";

const nombreArchivo = (cabecera, modalidadNombre) => {
  const utf8 = cabecera?.match(/filename\*=UTF-8''([^;]+)/i);
  if (utf8 && decodeURIComponent(utf8[1]) !== "Minuta_PAE.xlsx") return decodeURIComponent(utf8[1]);
  const simple = cabecera?.match(/filename="?([^";]+)"?/i);
  if (simple?.[1] && simple[1] !== "Minuta_PAE.xlsx") return simple[1];
  return `Minuta_${normalizarNombreModalidad(modalidadNombre)}.xlsx`;
};

export const descargarFormatoMinutas = async ({ programaId, modalidadId, modalidadNombre, tipoFormato = "VACIO", signal }) => {
  const url = new URL(`${baseUrl}PlaneacionProgramaMinutasFormatoDescargar.php`);
  url.searchParams.set("programaId", String(programaId));
  url.searchParams.set("modalidadId", String(modalidadId));
  url.searchParams.set("tipoFormato", tipoFormato);
  const respuesta = await fetch(url, {
    method: "GET",
    signal,
    headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}` },
  });
  const contentType = respuesta.headers.get("content-type") || "";
  if (!respuesta.ok || contentType.includes("application/json")) {
    const error = new Error(await mensajeJson(respuesta));
    error.status = respuesta.status;
    throw error;
  }
  return { blob: await respuesta.blob(), nombre: nombreArchivo(respuesta.headers.get("content-disposition"), modalidadNombre) };
};

const enviarArchivo = async (archivo, { programaId, modalidadId, file, signal, campos = {} }) => {
  const datos = new FormData();
  datos.append("programaId", String(programaId));
  datos.append("modalidadId", String(modalidadId));
  datos.append("archivo", file);
  Object.entries(campos).forEach(([clave, valor]) => datos.append(clave, String(valor)));
  const respuesta = await fetch(`${baseUrl}${archivo}`, {
    method: "POST",
    signal,
    headers: { Authorization: `Bearer ${localStorage.getItem("st") || ""}` },
    body: datos,
  });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida."); }
  if (!respuesta.ok || json.rpta !== "si") {
    const error = new Error(json.mensaje || "No fue posible procesar el archivo de minutas.");
    error.status = respuesta.status;
    error.tipoError = json.tipoError;
    throw error;
  }
  return json;
};

export const leerMinutas = (datos) => enviarArchivo("PlaneacionProgramaMinutasLeer.php", datos);
export const validarMinutas = (datos) => enviarArchivo("PlaneacionProgramaMinutasValidar.php", datos);
export const vistaPreviaMinutas = (datos) => enviarArchivo("PlaneacionProgramaMinutasVistaPrevia.php", datos);
export const importarMinutas = (datos) => enviarArchivo("PlaneacionProgramaMinutasImportar.php", datos);
