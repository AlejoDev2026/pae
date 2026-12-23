import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import XLSX from "xlsx";

const archivo = process.argv[2];
if (!archivo) throw new Error("Uso: node generarCargaDivipola.mjs <archivo_DIVIPOLA.xlsx>");

const salida = path.dirname(fileURLToPath(import.meta.url));
const libro = XLSX.readFile(archivo, { raw: true });
const departamentos = XLSX.utils.sheet_to_json(libro.Sheets.Departamentos, { defval: "" });
const municipios = XLSX.utils.sheet_to_json(libro.Sheets.Municipios, { defval: "" });
const textoSql = (valor) => String(valor).replace(/'/g, "''");
const codigo = (valor, longitud) => String(valor).padStart(longitud, "0");

if (departamentos.length !== 33 || municipios.length !== 1103) throw new Error("El archivo no coincide con la estructura DIVIPOLA esperada.");
const codigosDepartamentos = new Set();
departamentos.forEach((fila) => {
  fila.codigoDane = codigo(fila.codigoDane, 2);
  if (!/^[0-9]{2}$/.test(fila.codigoDane) || !fila.nombre || codigosDepartamentos.has(fila.codigoDane)) throw new Error("Departamento invalido: " + JSON.stringify(fila));
  codigosDepartamentos.add(fila.codigoDane);
});
const codigosMunicipios = new Set();
municipios.forEach((fila) => {
  fila.codigoDane = codigo(fila.codigoDane, 5);
  fila.codigoDepartamento = codigo(fila.codigoDepartamento, 2);
  if (!/^[0-9]{5}$/.test(fila.codigoDane) || !codigosDepartamentos.has(fila.codigoDepartamento) || fila.tipo !== "MUNICIPIO" || !fila.nombre || codigosMunicipios.has(fila.codigoDane)) throw new Error("Municipio invalido: " + JSON.stringify(fila));
  codigosMunicipios.add(fila.codigoDane);
});

const encabezado = "-- Generado desde DIVIPOLA_Departamentos_Municipios_PAE_2026.xlsx.\n-- Carga idempotente: no elimina configuraciones ni asociaciones por programa.\n";
const sqlDepartamentos = encabezado + "START TRANSACTION;\nINSERT INTO `PlaneacionDepartamentos` (`codigoDane`, `nombre`, `estado`) VALUES\n" + departamentos.map((fila) => "('" + fila.codigoDane + "', '" + textoSql(fila.nombre) + "', " + (Number(fila.estado) === 1 ? "1" : "0") + ")").join(",\n") + "\nON DUPLICATE KEY UPDATE `nombre` = VALUES(`nombre`), `estado` = VALUES(`estado`), `updatedAt` = NOW();\nCOMMIT;\n";
const sqlMunicipios = encabezado + "-- Ejecutar despues de 2026-10-31_PlaneacionDepartamentosCarga.sql.\nSTART TRANSACTION;\nINSERT INTO `PlaneacionMunicipios` (`departamentoId`, `codigoDane`, `nombre`, `estado`)\nSELECT d.id, origen.codigoDane, origen.nombre, origen.estado\nFROM (\n" + municipios.map((fila, indice) => (indice ? "  UNION ALL " : "  ") + "SELECT '" + fila.codigoDepartamento + "' AS codigoDepartamento, '" + fila.codigoDane + "' AS codigoDane, '" + textoSql(fila.nombre) + "' AS nombre, " + (Number(fila.estado) === 1 ? "1" : "0") + " AS estado").join("\n") + "\n) AS origen\nINNER JOIN `PlaneacionDepartamentos` d ON d.codigoDane = origen.codigoDepartamento\nON DUPLICATE KEY UPDATE `departamentoId` = VALUES(`departamentoId`), `nombre` = VALUES(`nombre`), `estado` = VALUES(`estado`), `updatedAt` = NOW();\nCOMMIT;\n";

fs.writeFileSync(path.join(salida, "2026-10-31_PlaneacionDepartamentosCarga.sql"), sqlDepartamentos, "utf8");
fs.writeFileSync(path.join(salida, "2026-10-31_PlaneacionMunicipiosCarga.sql"), sqlMunicipios, "utf8");
console.log("Generados: 33 departamentos y 1103 municipios.");
