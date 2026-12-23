import { useCallback, useEffect, useState } from "react";
import { FaBuilding, FaFilter, FaMagnifyingGlass, FaXmark } from "react-icons/fa6";
import { toast } from "react-toastify";
import { listarProgramas } from "../services/programasService";
import { cambiarEstadoDepartamento, cambiarEstadoMunicipio, departamentosHabilitados, listarDepartamentos, listarMunicipios } from "../services/territoriosService";

const BotonEstado = ({ activo, onClick, ocupado }) => <button type="button" role="switch" aria-checked={activo} disabled={ocupado} onClick={onClick} className={`inline-flex min-w-28 items-center justify-center rounded-full border px-3 py-1.5 text-xs font-bold disabled:opacity-50 ${activo ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-slate-200 bg-slate-50 text-slate-600"}`}>{ocupado ? "Guardando..." : activo ? "Habilitado" : "No habilitado"}</button>;
const Campo = ({ children }) => <label className="block text-sm font-bold text-slate-700">{children}</label>;

function ModalBase({ titulo, onClose, children }) {
  return <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/40 p-4"><div role="dialog" aria-modal="true" className="max-h-[90vh] w-full max-w-lg overflow-y-auto rounded-2xl bg-white p-5 shadow-xl"><div className="flex items-center justify-between border-b border-slate-200 pb-4"><h2 className="text-lg font-black text-slate-900">{titulo}</h2><button type="button" onClick={onClose} className="rounded-lg p-2 text-slate-500 hover:bg-slate-100" aria-label="Cerrar"><FaXmark /></button></div><div className="pt-5">{children}</div></div></div>;
}

function FiltrosTerritorios({ esMunicipios, programas, departamentos, filtros, setFiltros, onApply, onClear, onClose }) {
  return <ModalBase titulo="Filtros" onClose={onClose}><div className="space-y-4"><Campo>Programa<select value={filtros.idPrograma} onChange={(e) => setFiltros({ ...filtros, idPrograma: e.target.value, idDepartamento: "" })} className="mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal"><option value="">Selecciona un programa</option>{programas.map((programa) => <option key={programa.id} value={programa.id}>{programa.nombre} - {programa.anioEscolar}</option>)}</select></Campo>{esMunicipios && <Campo>Departamento<select disabled={!filtros.idPrograma || !departamentos.length} value={filtros.idDepartamento} onChange={(e) => setFiltros({ ...filtros, idDepartamento: e.target.value })} className="mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal disabled:bg-slate-100"><option value="">{departamentos.length ? "Selecciona un departamento" : "No hay departamentos habilitados"}</option>{departamentos.map((departamento) => <option key={departamento.id} value={departamento.id}>{departamento.codigoDane} - {departamento.nombre}</option>)}</select></Campo>}<Campo>Estado<select value={filtros.estado} onChange={(e) => setFiltros({ ...filtros, estado: e.target.value })} className="mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal"><option value="">Todos los estados</option><option value="1">Habilitados</option><option value="0">No habilitados</option></select></Campo><div className="flex flex-wrap justify-end gap-3 border-t border-slate-200 pt-4"><button type="button" onClick={onClose} className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold">Cancelar</button><button type="button" onClick={onClear} className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold">Limpiar filtros</button><button type="button" onClick={onApply} className="rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white">Aplicar filtros</button></div></div></ModalBase>;
}

export default function Territorios({ tipo, idPrograma, setIdPrograma }) {
  const esMunicipios = tipo === "municipios";
  const [programas, setProgramas] = useState([]);
  const [departamentos, setDepartamentos] = useState([]);
  const [filas, setFilas] = useState([]);
  const [q, setQ] = useState("");
  const [estado, setEstado] = useState("");
  const [filtrosBorrador, setFiltrosBorrador] = useState({ idPrograma: "", idDepartamento: "", estado: "" });
  const [departamentosBorrador, setDepartamentosBorrador] = useState([]);
  const [mostrarFiltros, setMostrarFiltros] = useState(false);
  const [idDepartamento, setIdDepartamento] = useState("");
  const [cargando, setCargando] = useState(false);
  const [cambiando, setCambiando] = useState(0);

  useEffect(() => {
    const controlador = new AbortController();
    listarProgramas({ estado: 1, limite: 100 }, controlador.signal).then((respuesta) => setProgramas(respuesta.data || [])).catch((error) => { if (error.name !== "AbortError") toast.error(error.message); });
    return () => controlador.abort();
  }, []);
  useEffect(() => {
    if (!esMunicipios || !idPrograma) { setDepartamentos([]); return; }
    const controlador = new AbortController();
    departamentosHabilitados(idPrograma, controlador.signal).then((respuesta) => {
      const datos = respuesta.data || [];
      setDepartamentos(datos);
      setIdDepartamento((actual) => datos.some((departamento) => String(departamento.id) === String(actual)) ? actual : "");
    }).catch((error) => { if (error.name !== "AbortError") toast.error(error.message); });
    return () => controlador.abort();
  }, [esMunicipios, idPrograma]);
  useEffect(() => {
    if (!mostrarFiltros || !esMunicipios || !filtrosBorrador.idPrograma) { setDepartamentosBorrador([]); return; }
    const controlador = new AbortController();
    departamentosHabilitados(filtrosBorrador.idPrograma, controlador.signal).then((respuesta) => {
      const datos = respuesta.data || [];
      setDepartamentosBorrador(datos);
      setFiltrosBorrador((actual) => datos.some((departamento) => String(departamento.id) === String(actual.idDepartamento)) ? actual : { ...actual, idDepartamento: "" });
    }).catch((error) => { if (error.name !== "AbortError") toast.error(error.message); });
    return () => controlador.abort();
  }, [esMunicipios, filtrosBorrador.idPrograma, mostrarFiltros]);

  const cargar = useCallback(async (signal) => {
    if (!idPrograma || (esMunicipios && !idDepartamento)) { setFilas([]); return; }
    setCargando(true);
    try {
      const respuesta = esMunicipios ? await listarMunicipios({ idPrograma, idDepartamento, q, estado }, signal) : await listarDepartamentos({ idPrograma, q, estado }, signal);
      setFilas(respuesta.data || []);
    } catch (error) { if (error.name !== "AbortError") toast.error(error.message); } finally { if (!signal?.aborted) setCargando(false); }
  }, [esMunicipios, estado, idDepartamento, idPrograma, q]);
  useEffect(() => { const controlador = new AbortController(); const temporizador = setTimeout(() => cargar(controlador.signal), 200); return () => { clearTimeout(temporizador); controlador.abort(); }; }, [cargar]);

  const cambiar = async (fila) => {
    if (cambiando) return;
    setCambiando(fila.id);
    try {
      const respuesta = esMunicipios ? await cambiarEstadoMunicipio({ idPrograma: Number(idPrograma), idMunicipio: fila.id, estado: fila.estado ? 0 : 1 }) : await cambiarEstadoDepartamento({ idPrograma: Number(idPrograma), idDepartamento: fila.id, estado: fila.estado ? 0 : 1 });
      toast.success(respuesta.mensaje);
      await cargar();
      if (!esMunicipios && !fila.estado) setDepartamentos((previo) => [...previo, fila].sort((a, b) => a.nombre.localeCompare(b.nombre)));
    } catch (error) { toast.error(error.message); } finally { setCambiando(0); }
  };

  const titulo = esMunicipios ? "Municipios" : "Departamentos";
  const descripcionEstado = estado === "1" ? "Habilitados" : estado === "0" ? "No habilitados" : "";
  const abrirFiltros = () => { setFiltrosBorrador({ idPrograma, idDepartamento, estado }); setMostrarFiltros(true); };
  const aplicarFiltros = () => { setIdPrograma(filtrosBorrador.idPrograma); setIdDepartamento(filtrosBorrador.idDepartamento); setEstado(filtrosBorrador.estado); setMostrarFiltros(false); };
  const limpiarFiltros = () => { setIdPrograma(""); setIdDepartamento(""); setEstado(""); setFiltrosBorrador({ idPrograma: "", idDepartamento: "", estado: "" }); setMostrarFiltros(false); };

  return <div className="w-full p-4 sm:p-6 lg:p-8"><article className="min-h-[calc(100vh-4rem)] rounded-2xl bg-white p-5 shadow-lg sm:p-6"><header className="flex items-center gap-3 border-b border-slate-100 pb-5"><div className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800"><FaBuilding className="text-lg" /></div><div><h1 className="text-xl font-bold text-slate-800">{titulo}</h1><p className="text-sm text-slate-500">Administra los {titulo.toLowerCase()} habilitados para cada programa.</p></div></header><section className="mt-5 rounded-2xl border border-slate-200 bg-slate-50 p-4"><div className="flex flex-col gap-3 lg:flex-row"><label className="relative min-w-0 flex-1"><span className="mb-1 block text-sm font-semibold text-slate-700">Buscar</span><FaMagnifyingGlass className="absolute bottom-[0.78rem] left-3 text-sm text-slate-400" /><input disabled={!idPrograma || (esMunicipios && !idDepartamento)} value={q} onChange={(e) => setQ(e.target.value)} placeholder="Codigo o nombre..." className="h-11 w-full rounded-xl border border-slate-300 bg-white pl-10 pr-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100 disabled:bg-slate-100" /></label><div className="flex items-end"><button type="button" onClick={abrirFiltros} className="inline-flex h-11 items-center justify-center gap-2 rounded-xl border border-slate-300 bg-white px-4 text-sm font-semibold text-slate-700 hover:bg-slate-100"><FaFilter />Filtros</button></div></div>{(descripcionEstado || idPrograma) && <p className="mt-3 text-xs font-semibold text-slate-500">{idPrograma ? "Filtros aplicados" : "Sin programa seleccionado"}{descripcionEstado ? ` · Estado: ${descripcionEstado}` : ""}</p>}</section><section className="mt-6 overflow-hidden rounded-2xl border border-slate-200"><div className="overflow-x-auto"><table className="min-w-full text-sm"><thead className="border-b border-slate-200 bg-slate-100 text-left text-slate-600"><tr><th className="px-5 py-4">Codigo DANE</th><th className="px-5 py-4">{esMunicipios ? "Municipio" : "Departamento"}</th><th className="px-5 py-4 text-center">Estado</th></tr></thead><tbody className="divide-y divide-slate-100">{cargando ? <tr><td colSpan="3" className="px-5 py-12 text-center text-slate-500">Cargando {titulo.toLowerCase()}...</td></tr> : !idPrograma ? <tr><td colSpan="3" className="px-5 py-12 text-center text-slate-500">Selecciona un programa en Filtros para consultar.</td></tr> : esMunicipios && !idDepartamento ? <tr><td colSpan="3" className="px-5 py-12 text-center text-slate-500">Selecciona un departamento habilitado en Filtros para consultar sus municipios.</td></tr> : !filas.length ? <tr><td colSpan="3" className="px-5 py-12 text-center text-slate-500">No hay registros para los filtros seleccionados.</td></tr> : filas.map((fila) => <tr key={fila.id} className="hover:bg-blue-50/40"><td className="px-5 py-4 font-mono text-xs font-bold text-slate-700">{fila.codigoDane}</td><td className="px-5 py-4 font-bold text-slate-800">{fila.nombre}</td><td className="px-5 py-4 text-center"><BotonEstado activo={Boolean(fila.estado)} ocupado={cambiando === fila.id} onClick={() => cambiar(fila)} /></td></tr>)}</tbody></table></div></section></article>{mostrarFiltros && <FiltrosTerritorios esMunicipios={esMunicipios} programas={programas} departamentos={departamentosBorrador} filtros={filtrosBorrador} setFiltros={setFiltrosBorrador} onClose={() => setMostrarFiltros(false)} onApply={aplicarFiltros} onClear={limpiarFiltros} />}</div>;
}
