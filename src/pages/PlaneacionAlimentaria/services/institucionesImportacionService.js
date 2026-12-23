import { API_BASE } from "../../../constants";

async function solicitar(archivo, filas) {
  const respuesta = await fetch(`${API_BASE}PlaneacionAlimentaria/InstitucionesEducativas/${archivo}`, { method: "POST", headers: { "Content-Type": "application/json", Authorization: `Bearer ${localStorage.getItem("st") || ""}` }, body: JSON.stringify({ filas }) });
  let json;
  try { json = await respuesta.json(); } catch { throw new Error("El servicio devolvió una respuesta no válida"); }
  if (!respuesta.ok || json.rpta !== "si") throw new Error(json.mensaje || "No fue posible procesar el archivo");
  return json;
}

export const validarImportacionInstituciones = (filas) => solicitar("PlaneacionInstitucionesImportarValidar.php", filas);
export const importarInstituciones = (filas) => solicitar("PlaneacionInstitucionesImportar.php", filas);
