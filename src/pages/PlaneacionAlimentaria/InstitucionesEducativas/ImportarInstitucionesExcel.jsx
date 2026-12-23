import { useRef, useState } from "react";
import * as XLSX from "xlsx";
import { FaArrowsRotate } from "react-icons/fa6";
import { importarInstituciones, validarImportacionInstituciones } from "../services/institucionesImportacionService";
const campos = [
  "nombre",
  "codigoMunicipioDane",
  "tipoZona",
  "codigoDane",
  "direccion",
  "telefono",
  "correoInstitucional",
  "observaciones",
  "estado",
];
export default function ImportarInstitucionesExcel({ onClose, onImported }) {
  const ref = useRef(null),
    [archivo, setArchivo] = useState(null),
    [filas, setFilas] = useState([]),
    [cargando, setCargando] = useState(false),
    [importando, setImportando] = useState(false),
    [progreso, setProgreso] = useState(null),
    [resultado, setResultado] = useState(null),
    [paso, setPaso] = useState(1);
  const seleccionar = (a) => {
    if (a?.name?.toLowerCase().endsWith(".xlsx")) {
      setArchivo(a);
      setFilas([]);
    }
  };
  const descargarFormato = () => {
    const libro = XLSX.utils.book_new();
    const hojaInstituciones = XLSX.utils.aoa_to_sheet([campos]);
    hojaInstituciones["!cols"] = [
      { wch: 45 }, { wch: 22 }, { wch: 14 }, { wch: 20 }, { wch: 35 },
      { wch: 18 }, { wch: 35 }, { wch: 45 }, { wch: 12 },
    ];
    const hojaInstrucciones = XLSX.utils.aoa_to_sheet([
      ["Formato de carga de instituciones educativas"],
      ["Campo", "Instrucción"],
      ["nombre", "Obligatorio. Máximo 200 caracteres."],
      ["codigoMunicipioDane", "Obligatorio. Código DANE municipal de 5 dígitos."],
      ["tipoZona", "Obligatorio. Usa únicamente URBANO o RURAL."],
      ["codigoDane", "Opcional. Código DANE institucional; no inventar códigos."],
      ["direccion", "Opcional. Máximo 250 caracteres."],
      ["telefono", "Opcional. Máximo 40 caracteres."],
      ["correoInstitucional", "Opcional. Debe tener formato de correo válido."],
      ["observaciones", "Opcional."],
      ["estado", "Conserva la columna. Las instituciones nuevas se crean activas."],
    ]);
    hojaInstrucciones["!cols"] = [{ wch: 26 }, { wch: 75 }];
    XLSX.utils.book_append_sheet(libro, hojaInstituciones, "Instituciones");
    XLSX.utils.book_append_sheet(libro, hojaInstrucciones, "Instrucciones");
    XLSX.writeFile(libro, "Formato_Carga_Instituciones_Educativas.xlsx");
  };
  const validar = async () => {
    if (!archivo) return;
    setCargando(true);
    try {
      const libro = XLSX.read(await archivo.arrayBuffer());
      const hoja = libro.Sheets.Instituciones;
      if (!hoja) throw Error("No se encontró la hoja Instituciones.");
      const datos = XLSX.utils.sheet_to_json(hoja, { defval: "", raw: false });
      if (campos.some((k) => !Object.keys(datos[0] || {}).includes(k)))
        throw Error("Los encabezados no corresponden a la plantilla aprobada.");
      const r = await validarImportacionInstituciones(
        datos.map((x, i) => ({ ...x, filaExcel: i + 2 })),
      );
      setFilas(r.data || []);
      setResultado(null);
      setPaso(2);
    } catch (e) {
      alert(e.message);
    } finally {
      setCargando(false);
    }
  };
  const cambiarZona = (filaExcel, tipoZona) => setFilas((previas) => previas.map((fila) => fila.filaExcel === filaExcel ? { ...fila, tipoZona } : fila));
  const revalidar = async () => {
    const pendientes = filas.filter((fila) => fila.estadoValidacion !== "CARGADO");
    if (!pendientes.length) return;
    setCargando(true);
    try {
      const respuesta = await validarImportacionInstituciones(pendientes);
      const validadas = new Map((respuesta.data || []).map((fila) => [fila.filaExcel, fila]));
      setFilas((actuales) => actuales.map((fila) => validadas.get(fila.filaExcel) || fila));
      setResultado(null);
    } catch (error) { alert(error.message); } finally { setCargando(false); }
  };
  const importar = async () => {
    if (importando) return;
    const nuevas = filas.filter((fila) => fila.estadoValidacion === "NUEVO");
    setImportando(true);
    setProgreso({ actual: 0, total: nuevas.length });
    try {
      const acumulado = { procesados: 0, creadas: [], existentesOmitidas: [], pendientesRevision: [], rechazadas: [] };
      for (let indice = 0; indice < nuevas.length; indice += 1) {
        const respuesta = await importarInstituciones([nuevas[indice]]); const data = respuesta.data || {};
        acumulado.procesados += Number(data.procesados || 0);
        ["creadas", "existentesOmitidas", "pendientesRevision", "rechazadas"].forEach((clave) => acumulado[clave].push(...(data[clave] || [])));
        setProgreso({ actual: indice + 1, total: nuevas.length });
      }
      setResultado(acumulado);
      if (acumulado.creadas.length) await onImported?.();
      const filasCreadas = new Set(acumulado.creadas.map((fila) => Number(fila.filaExcel)));
      setFilas((actuales) => actuales.map((fila) => filasCreadas.has(Number(fila.filaExcel)) ? { ...fila, estadoValidacion: "CARGADO", errores: [], institucionEncontrada: null } : fila));
    } catch (error) { alert(error.message); } finally { setImportando(false); setProgreso(null); }
  };
  const resumen = filas.reduce((acumulado, fila) => ({ ...acumulado, [fila.estadoValidacion]: (acumulado[fila.estadoValidacion] || 0) + 1 }), {});
  return (
    <div className="fixed inset-0 z-[120] flex items-center justify-center bg-slate-950/50 p-4">
      <section
        className={`max-h-[94vh] w-full overflow-hidden rounded-2xl bg-white shadow-2xl ${paso === 1 ? "max-w-xl" : "max-w-[80vw]"}`}
      >
        {paso === 1 ? (
          <>
            <header className="flex items-center justify-between bg-blue-700 px-5 py-4 text-white">
              <div>
                <h2 className="font-black">Cargar archivo</h2>
                <p className="text-xs text-white/80">
                  Instituciones educativas
                </p>
              </div>
              <button onClick={onClose} className="p-2 text-xl">
                ×
              </button>
            </header>
            <div className="p-6">
              <input
                ref={ref}
                type="file"
                accept=".xlsx"
                className="hidden"
                onChange={(e) => seleccionar(e.target.files?.[0])}
              />
              <button
                type="button"
                onClick={() => ref.current?.click()}
                onDragOver={(e) => e.preventDefault()}
                onDrop={(e) => {
                  e.preventDefault();
                  seleccionar(e.dataTransfer.files?.[0]);
                }}
                className="flex min-h-52 w-full flex-col items-center justify-center rounded-2xl !border-2 !border-dashed !border-blue-200 bg-blue-50/50 text-center text-sm text-slate-500"
              >
                <span className="mb-3 text-4xl">☁</span>
                <span>
                  Arrastra el archivo aquí o{" "}
                  <b className="text-blue-700">búscalo</b>
                </span>
                <span className="mt-2 text-xs">Solo XLSX</span>
              </button>
              {archivo && (
                <div className="mt-4 rounded-xl !border !border-slate-200 bg-slate-50 p-3 text-sm">
                  <b>{archivo.name}</b>
                  <span className="ml-2 text-slate-500">
                    {(archivo.size / 1024).toFixed(1)} KB
                  </span>
                </div>
              )}
              <button
                type="button"
                onClick={descargarFormato}
                className="mt-4 inline-flex h-10 w-full items-center justify-center rounded-xl border border-blue-200 bg-blue-50 px-4 text-sm font-bold text-blue-800 transition hover:bg-blue-100"
              >
                Descargar formato XLSX
              </button>
              <button
                disabled={!archivo || cargando}
                onClick={validar}
                className="mt-4 h-11 w-full rounded-xl bg-blue-700 font-bold text-white disabled:opacity-50"
              >
                {cargando ? "Validando…" : "Validar archivo"}
              </button>
            </div>
          </>
        ) : (
          <div className="flex h-[94vh] flex-col">
            <div className="flex items-center justify-between gap-2 !border-b !border-slate-200 px-4 py-2">
              <div className="flex min-w-0 items-center gap-2">
                <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-emerald-50 text-base">📗</span>
                <div className="min-w-0">
                  <p className="truncate text-sm font-black text-slate-800">{archivo?.name}</p>
                  <p className="text-xs text-slate-500">{filas.length} instituciones {resumen.CARGADO ? "cargadas" : "validadas"} · {(archivo.size / 1024).toFixed(1)} KB</p>
                </div>
              </div>
              <div className="flex gap-3">
                <button
                  onClick={() => setPaso(1)}
                  className="inline-flex h-8 items-center rounded-lg border border-blue-200 bg-blue-50 px-2.5 text-xs font-semibold text-blue-800 transition hover:bg-blue-100"
                >
                  <FaArrowsRotate className="mr-2" />
                  Cambiar archivo
                </button>
                <button onClick={onClose} className="text-xl">
                  ×
                </button>
              </div>
            </div>
            <div className="min-h-0 flex-1 overflow-auto">
              <table className="w-full table-fixed text-sm">
                <colgroup>
                  <col className="w-[26%]" />
                  <col className="w-[12%]" />
                  <col className="w-[8%]" />
                  <col className="w-[10%]" />
                  <col className="w-[14%]" />
                  <col className="w-[9%]" />
                  <col className="w-[12%]" />
                  <col className="w-[5%]" />
                  <col className="w-[4%]" />
                </colgroup>
                <thead className="sticky top-0 !border-b !border-slate-200 bg-slate-100 text-left text-slate-600 shadow-none">
                  <tr>
                    {[
                      "Institución",
                      "Municipio",
                      "DANE",
                      "Zona",
                        "Dirección",
                        "Teléfono",
                        "Correo",
                      "Validación",
                      "Errores",
                    ].map((x) => (
                      <th key={x} className={`px-3 py-2 text-xs ${["Zona", "Estado", "Validación", "Errores"].includes(x) ? "text-center" : ""}`}>
                        {x}
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {filas.map((f) => (
                    <tr key={f.filaExcel}>
                      <td className="px-3 py-2 text-xs font-semibold">{f.nombre}</td>
                      <td className="px-3 py-2 text-xs">
                        {f.municipio || f.codigoMunicipioDane}
                      </td>
                      <td className="px-3 py-2 text-xs">{f.codigoDane || "—"}</td>
                      <td className="px-3 py-2 text-center text-xs">
                        <select
                          value={f.tipoZona}
                          disabled={f.estadoValidacion === "CARGADO"}
                          onChange={(e) =>
                            cambiarZona(f.filaExcel, e.target.value)
                          }
                          className={`h-8 min-w-24 rounded-lg border bg-white px-2 text-xs font-semibold outline-none transition focus:border-blue-800 focus:ring-2 focus:ring-blue-100 ${f.tipoZona ? "border-slate-300 text-slate-700" : "border-amber-300 bg-amber-50 text-amber-800"}`}
                        >
                          <option value="">Pendiente</option>
                          <option>URBANO</option>
                          <option>RURAL</option>
                        </select>
                      </td>
                      <td className="px-3 py-2 text-xs text-slate-600">{f.direccion || "—"}</td>
                      <td className="px-3 py-2 text-xs text-slate-600">{f.telefono || "—"}</td>
                      <td className="px-3 py-2 text-xs text-slate-600">{f.correoInstitucional || "—"}</td>
                      <td className="px-3 py-2 text-center text-xs font-bold text-blue-800">
                        {f.estadoValidacion}{f.institucionEncontrada ? <span className="mt-1 block font-normal text-slate-500">{f.institucionEncontrada.nombre}</span> : null}
                      </td>
                      <td className="px-3 py-2 text-center text-xs text-red-700">
                        {f.errores.join(" · ") || "—"}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <footer className="border-t border-slate-200 bg-white px-4 py-3">
              <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                <p className="text-xs text-slate-600">Total: {filas.length} · Cargadas: {resumen.CARGADO || 0} · Nuevas: {resumen.NUEVO || 0} · Existentes: {resumen.EXISTENTE || 0} · Revisar: {resumen.REVISAR || 0} · Errores: {resumen.ERROR || 0}</p>
                <div className="flex gap-2"><button type="button" disabled={cargando || importando} onClick={revalidar} className="h-10 rounded-lg border border-slate-300 px-4 text-sm font-bold text-slate-700 disabled:opacity-50">{cargando ? "Validando…" : "Validar cambios"}</button><button type="button" disabled={importando || !(resumen.NUEVO > 0)} onClick={importar} className="h-10 rounded-lg bg-blue-800 px-4 text-sm font-bold text-white hover:bg-blue-900 disabled:cursor-not-allowed disabled:opacity-50">{importando ? "Importando…" : `Importar ${resumen.NUEVO || 0} institución(es) nueva(s)`}</button></div>
              </div>
              {resultado && <p className="mt-2 text-xs font-semibold text-emerald-700">Procesados: {resultado.procesados} · Creadas: {resultado.creadas?.length || 0} · Omitidas: {resultado.existentesOmitidas?.length || 0} · Pendientes: {resultado.pendientesRevision?.length || 0} · Rechazadas: {resultado.rechazadas?.length || 0}</p>}
              {progreso && <div className="mt-2"><div className="flex justify-between text-xs font-semibold text-blue-800"><span>Guardando instituciones...</span><span>{progreso.actual} de {progreso.total} ({Math.round((progreso.actual / progreso.total) * 100)}%)</span></div><div className="mt-1 h-2 overflow-hidden rounded-full bg-blue-100"><div className="h-full rounded-full bg-blue-800 transition-all" style={{ width: `${Math.round((progreso.actual / progreso.total) * 100)}%` }} /></div></div>}
            </footer>
          </div>
        )}
      </section>
    </div>
  );
}
