import * as XLSX from "xlsx";

const columnas = ["Institución", "Código de sede", "Nombre de sede", "Jornada", "Modalidad", "Grupo", "Cantidad de beneficiarios", "programaId", "sedeId", "jornadaId", "modalidadId", "grupoBeneficiarioId", "programaSedeJornadaModalidadId", "programaSedeJornadaModalidadGrupoId", "versionEsperada", "referenciaPlantilla", "firmaFila"];
const claves = ["institucion", "codigoSede", "sede", "jornada", "modalidad", "grupo", "cantidad", "programaId", "sedeId", "jornadaId", "modalidadId", "grupoBeneficiarioId", "programaSedeJornadaModalidadId", "programaSedeJornadaModalidadGrupoId", "versionEsperada", "referenciaPlantilla", "firmaFila"];
const MAX_FILAS = 500;

const errorFila = (fila, mensaje) => ({ fila, tipo: "Formato", mensaje });

export async function leerFormatoCoberturas(archivo) {
  if (!archivo || !/\.xlsx$/i.test(archivo.name) || archivo.size > 25 * 1024 * 1024) throw new Error("Selecciona un archivo .xlsx de máximo 25 MB.");
  let libro;
  try { libro = XLSX.read(await archivo.arrayBuffer(), { type: "array", cellFormula: true, cellText: false, cellDates: false }); } catch { throw new Error("No fue posible leer el archivo Excel."); }
  const hoja = libro.Sheets.Coberturas;
  if (!hoja) throw new Error("No se encontró la hoja Coberturas. Descarga una nueva plantilla de Coberturas.");
  const datos = XLSX.utils.sheet_to_json(hoja, { header: 1, defval: null, raw: true });
  const encabezados = datos[3] || [];
  if (columnas.some((columna, indice) => encabezados[indice] !== columna)) throw new Error("Este formato ya no es compatible. Descarga una nueva plantilla de Coberturas.");

  const filas = []; const errores = [];
  datos.slice(4).forEach((valores, indice) => {
    if (!valores.some((valor) => valor !== null && valor !== "")) return;
    const numeroFilaExcel = indice + 5;
    const fila = { numeroFilaExcel };
    claves.forEach((clave, columna) => {
      const celda = hoja[XLSX.utils.encode_cell({ r: indice + 4, c: columna })];
      fila[clave] = valores[columna];
      if (celda?.f) errores.push(errorFila(numeroFilaExcel, "No se permiten fórmulas en el formato."));
    });
    const cantidad = fila.cantidad;
    if (cantidad !== null && cantidad !== "") {
      if (typeof cantidad !== "number" || !Number.isInteger(cantidad) || cantidad < 0 || cantidad > 4294967295) errores.push(errorFila(numeroFilaExcel, "Cantidad inválida: ingresa un entero no negativo."));
    }
    filas.push(fila);
  });
  if (filas.length > MAX_FILAS) throw new Error("El archivo supera el límite operativo de 500 coberturas por importación.");
  if (filas.length === 0) throw new Error("El formato no contiene filas de coberturas.");
  return { filas, errores, referenciaPlantilla: filas[0]?.referenciaPlantilla || "" };
}
