import ExcelJS from "exceljs";

const columnas = [
  ["Institución", "institucion", 34], ["Código de sede", "codigoSede", 18], ["Nombre de sede", "sede", 34], ["Jornada", "jornada", 22], ["Modalidad", "modalidad", 30], ["Grupo", "grupo", 46], ["Cantidad de beneficiarios", "cantidad", 24],
  ["programaId", "programaId", 14], ["sedeId", "sedeId", 12], ["jornadaId", "jornadaId", 14], ["modalidadId", "modalidadId", 14], ["grupoBeneficiarioId", "grupoBeneficiarioId", 20], ["programaSedeJornadaModalidadId", "programaSedeJornadaModalidadId", 25], ["programaSedeJornadaModalidadGrupoId", "programaSedeJornadaModalidadGrupoId", 30], ["versionEsperada", "versionEsperada", 18], ["referenciaPlantilla", "referenciaPlantilla", 48], ["firmaFila", "firmaFila", 68],
];
const tecnicas = new Set(["programaId", "sedeId", "jornadaId", "modalidadId", "grupoBeneficiarioId", "programaSedeJornadaModalidadId", "programaSedeJornadaModalidadGrupoId", "versionEsperada", "referenciaPlantilla", "firmaFila"]);
const descargar = (buffer, nombre) => { const url = URL.createObjectURL(new Blob([buffer], { type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" })); const enlace = document.createElement("a"); enlace.href = url; enlace.download = nombre; enlace.click(); URL.revokeObjectURL(url); };

export async function exportarFormatoCoberturas({ programa, filas }) {
  const libro = new ExcelJS.Workbook(); libro.creator = "PAE"; libro.created = new Date();
  const hoja = libro.addWorksheet("Coberturas", { views: [{ state: "frozen", ySplit: 4 }], properties: { defaultRowHeight: 20 } });
  hoja.mergeCells(1, 1, 1, columnas.length); hoja.getCell(1, 1).value = "FORMATO DE COBERTURAS"; hoja.getCell(1, 1).font = { bold: true, size: 16, color: { argb: "FFFFFFFF" } }; hoja.getCell(1, 1).fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FF1E40AF" } }; hoja.getCell(1, 1).alignment = { horizontal: "center" };
  hoja.mergeCells(2, 1, 2, columnas.length); hoja.getCell(2, 1).value = `${programa.codigo} · ${programa.nombre} · Año ${programa.anioEscolar}`; hoja.getCell(2, 1).font = { bold: true, color: { argb: "FF334155" } };
  hoja.mergeCells(3, 1, 3, columnas.length); hoja.getCell(3, 1).value = "Solo modifique la columna Cantidad de beneficiarios. Las columnas técnicas se validarán nuevamente al importar."; hoja.getCell(3, 1).font = { italic: true, color: { argb: "FF64748B" } };
  const filaCabecera = 4;
  columnas.forEach(([titulo, clave, ancho], indice) => { const celda = hoja.getCell(filaCabecera, indice + 1); celda.value = titulo; celda.font = { bold: true, color: { argb: "FFFFFFFF" } }; celda.fill = { type: "pattern", pattern: "solid", fgColor: { argb: tecnicas.has(clave) ? "FF64748B" : "FF1E40AF" } }; celda.alignment = { horizontal: "center", vertical: "middle", wrapText: true }; hoja.getColumn(indice + 1).width = ancho; if (tecnicas.has(clave)) hoja.getColumn(indice + 1).hidden = true; });
  filas.forEach((fila, indice) => { const numeroFila = filaCabecera + indice + 1; columnas.forEach(([, clave], columna) => { const celda = hoja.getCell(numeroFila, columna + 1); const valor = fila[clave]; celda.value = clave === "codigoSede" ? String(valor || "") : valor; celda.alignment = { vertical: "middle", wrapText: true }; celda.protection = { locked: clave !== "cantidad" }; if (clave === "cantidad") { celda.fill = { type: "pattern", pattern: "solid", fgColor: { argb: "FFFFF3CD" } }; celda.numFmt = "0"; celda.dataValidation = { type: "whole", operator: "greaterThanOrEqual", formulae: [0], allowBlank: true, showErrorMessage: true, errorTitle: "Cantidad inválida", error: "Ingresa un entero no negativo." }; } }); });
  for (let numeroFila = filaCabecera + 1; numeroFila <= filaCabecera + filas.length; numeroFila += 1) hoja.getRow(numeroFila).height = 36;
  hoja.autoFilter = { from: { row: filaCabecera, column: 1 }, to: { row: filaCabecera + filas.length, column: 7 } };
  await hoja.protect("PAE-Coberturas-Formato", { selectLockedCells: true, selectUnlockedCells: true, formatColumns: false, formatRows: false, insertRows: false, deleteRows: false });
  const nombre = `Coberturas_${String(programa.codigo || programa.id).replace(/[^a-z0-9_-]/gi, "_")}.xlsx`;
  descargar(await libro.xlsx.writeBuffer(), nombre);
}
