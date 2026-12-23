import { useCallback, useEffect, useState } from "react";
import { FaFilter, FaLink, FaLinkSlash, FaMagnifyingGlass, FaXmark } from "react-icons/fa6";
import { toast } from "react-toastify";
import { desvincularModalidadPrograma, listarModalidadesPrograma, vincularModalidadPrograma } from "../services/modalidadesService";
import ProgramaModalidadGruposModal from "./ProgramaModalidadGruposModal";

const estadoMaestro = (activo) => activo ? "Activa" : "Inactiva";

export default function ProgramaModalidadesModal({ programa, onClose }) {
  const [modalidades, setModalidades] = useState([]);
  const [q, setQ] = useState("");
  const [estado, setEstado] = useState("");
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");
  const [procesandoId, setProcesandoId] = useState(null);
  const [confirmacion, setConfirmacion] = useState(null);
  const [modalidadGrupos, setModalidadGrupos] = useState(null);

  const cargar = useCallback(async (signal) => {
    setCargando(true);
    setError("");
    try {
      const respuesta = await listarModalidadesPrograma({ idPrograma: programa.id, q, estado }, signal);
      if (!signal?.aborted) setModalidades(respuesta.data || []);
    } catch (e) {
      if (e.name !== "AbortError" && !signal?.aborted) {
        setError(e.message || "No fue posible consultar las modalidades del programa.");
      }
    } finally {
      if (!signal?.aborted) setCargando(false);
    }
  }, [programa.id, q, estado]);

  useEffect(() => {
    const controller = new AbortController();
    cargar(controller.signal);
    return () => controller.abort();
  }, [cargar]);

  const actualizarVinculo = async (modalidad, accion) => {
    if (procesandoId !== null) return;
    setProcesandoId(modalidad.id);
    try {
      const respuesta = accion === "vincular"
        ? await vincularModalidadPrograma(programa.id, modalidad.id)
        : await desvincularModalidadPrograma(programa.id, modalidad.id);
      toast.success(respuesta.mensaje);
      setConfirmacion(null);
      await cargar();
    } catch (e) {
      toast.error(e.message || "No fue posible actualizar la vinculación.");
      if (e.status === 409) await cargar();
    } finally {
      setProcesandoId(null);
    }
  };

  const puedeVincular = (modalidad) => Number(modalidad.estado) === 1 && Number(programa.estado) === 1 && !modalidad.vinculada;

  return <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/40 p-4">
    <section role="dialog" aria-modal="true" aria-labelledby="titulo-modalidades-programa" className="flex max-h-[90vh] w-full max-w-6xl flex-col overflow-hidden rounded-2xl bg-white shadow-xl">
      <header className="flex items-start justify-between gap-4 bg-[#2446bf] px-5 py-4 text-white">
        <div>
          <h2 id="titulo-modalidades-programa" className="text-lg font-black">Modalidades del programa</h2>
          <p className="mt-1 text-sm text-blue-100">{programa.nombre} · Año escolar {programa.anioEscolar}</p>
        </div>
        <button type="button" onClick={onClose} className="rounded-lg p-2 text-white hover:bg-white/15" aria-label="Cerrar"><FaXmark /></button>
      </header>

      <div className="min-h-0 overflow-y-auto p-5">
        <div className="rounded-2xl border border-slate-200 bg-slate-50 p-4">
          <div className="flex flex-col gap-3 sm:flex-row">
            <label className="relative min-w-0 flex-1">
              <span className="mb-1 block text-sm font-semibold text-slate-700">Buscar modalidades</span>
              <FaMagnifyingGlass className="absolute bottom-[0.78rem] left-3 text-sm text-slate-400" />
              <input value={q} onChange={(event) => setQ(event.target.value)} placeholder="Código o nombre..." className="h-11 w-full rounded-xl border border-slate-300 bg-white pl-10 pr-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100" />
            </label>
            <label className="sm:w-48">
              <span className="mb-1 flex items-center gap-2 text-sm font-semibold text-slate-700"><FaFilter />Estado</span>
              <select value={estado} onChange={(event) => setEstado(event.target.value)} className="h-11 w-full rounded-xl border border-slate-300 bg-white px-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100">
                <option value="">Todas</option><option value="1">Activas</option><option value="0">Inactivas</option>
              </select>
            </label>
          </div>
        </div>

        {Number(programa.estado) !== 1 && <p className="mt-4 rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-800">Este programa está inactivo; no se permiten nuevas vinculaciones.</p>}
        <div className="mt-4 overflow-x-auto rounded-2xl border border-slate-200">
          <table className="min-w-[780px] w-full text-sm"><thead className="bg-slate-100 text-left text-slate-600"><tr><th className="px-5 py-4">Código</th><th className="px-5 py-4">Modalidad</th><th className="px-5 py-4">Estado maestro</th><th className="px-5 py-4">Vinculación</th><th className="px-5 py-4 text-center">Acción</th></tr></thead><tbody className="divide-y divide-slate-100">
            {cargando ? <tr><td colSpan="5" className="px-5 py-12 text-center text-slate-500">Consultando modalidades...</td></tr> : error ? <tr><td colSpan="5" className="px-5 py-12 text-center text-red-700">{error}</td></tr> : modalidades.length === 0 ? <tr><td colSpan="5" className="px-5 py-12 text-center text-slate-500">No hay modalidades para los filtros seleccionados.</td></tr> : modalidades.map((modalidad) => <tr key={modalidad.id} className="hover:bg-blue-50/40"><td className="px-5 py-4 font-mono text-xs font-bold text-slate-700">{modalidad.codigo}</td><td className="max-w-sm px-5 py-4"><p className="font-bold text-slate-800">{modalidad.nombre}</p>{modalidad.descripcion && <p className="mt-1 truncate text-xs text-slate-500" title={modalidad.descripcion}>{modalidad.descripcion}</p>}</td><td className="px-5 py-4"><span className={`rounded-full border px-3 py-1 text-xs font-bold ${modalidad.estado ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-slate-200 bg-slate-100 text-slate-600"}`}>{estadoMaestro(modalidad.estado)}</span></td><td className="px-5 py-4"><span className={`rounded-full border px-3 py-1 text-xs font-bold ${modalidad.vinculada ? "border-blue-200 bg-blue-50 text-blue-800" : "border-slate-200 bg-white text-slate-600"}`}>{modalidad.vinculada ? "Vinculada" : "Disponible"}</span></td><td className="px-5 py-4 text-center">{modalidad.vinculada ? <button type="button" disabled={procesandoId !== null} onClick={() => setConfirmacion(modalidad)} className="inline-flex items-center gap-2 rounded-lg bg-red-50 px-3 py-2 text-xs font-semibold text-red-700 hover:bg-red-100 disabled:cursor-not-allowed disabled:opacity-50"><FaLinkSlash />{procesandoId === modalidad.id ? "Desvinculando..." : "Desvincular"}</button> : <button type="button" disabled={!puedeVincular(modalidad) || procesandoId !== null} onClick={() => actualizarVinculo(modalidad, "vincular")} className="inline-flex items-center gap-2 rounded-lg bg-blue-50 px-3 py-2 text-xs font-semibold text-blue-800 hover:bg-blue-100 disabled:cursor-not-allowed disabled:opacity-50"><FaLink />{procesandoId === modalidad.id ? "Vinculando..." : "Vincular"}</button>}</td></tr>)}
          </tbody></table>
        </div>
        <section className="mt-5 rounded-2xl border border-slate-200 bg-slate-50 p-4"><p className="text-sm font-bold text-slate-700">Configuración de grupos por modalidad</p><p className="mt-1 text-xs text-slate-500">Cada modalidad vinculada puede usar uno, varios o ningún grupo según su jornada.</p><div className="mt-3 flex flex-wrap gap-2">{modalidades.filter((item) => item.vinculada).map((item) => <button key={item.id} type="button" disabled={procesandoId !== null || Number(programa.estado) !== 1 || Number(item.estado) !== 1} onClick={() => setModalidadGrupos(item)} className="inline-flex items-center gap-2 rounded-lg bg-indigo-50 px-3 py-2 text-xs font-bold text-indigo-700 hover:bg-indigo-100 disabled:opacity-50"><FaLink />Configurar grupos: {item.nombre}</button>)}</div></section>
      </div>
      <footer className="border-t border-slate-200 px-5 py-4 text-right"><button type="button" onClick={onClose} disabled={procesandoId !== null} className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold text-slate-700 hover:bg-slate-50 disabled:opacity-50">Cerrar</button></footer>
    </section>
    {confirmacion && <Confirmacion programa={programa} modalidad={confirmacion} procesando={procesandoId === confirmacion.id} onCancel={() => setConfirmacion(null)} onConfirm={() => actualizarVinculo(confirmacion, "desvincular")} />}
    {modalidadGrupos && <ProgramaModalidadGruposModal programa={programa} modalidad={modalidadGrupos} onClose={() => setModalidadGrupos(null)} />}
  </div>;
}

function Confirmacion({ programa, modalidad, procesando, onCancel, onConfirm }) {
  return <div className="fixed inset-0 z-[110] flex items-center justify-center bg-slate-950/40 p-4"><section role="dialog" aria-modal="true" aria-label="Confirmar desvinculación" className="w-full max-w-lg rounded-2xl bg-white shadow-xl"><header className="bg-[#2446bf] px-5 py-4 text-white"><h3 className="font-black">Desvincular modalidad</h3></header><div className="p-5"><p className="text-sm leading-6 text-slate-700">Vas a cerrar la vinculación de <b>{modalidad.nombre}</b> con el programa <b>{programa.nombre}</b>. El historial se conservará.</p><div className="mt-5 flex justify-end gap-3"><button type="button" disabled={procesando} onClick={onCancel} className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold text-slate-700">Cancelar</button><button type="button" disabled={procesando} onClick={onConfirm} className="inline-flex items-center gap-2 rounded-xl bg-red-700 px-4 py-2 text-sm font-bold text-white disabled:opacity-50"><FaLinkSlash />{procesando ? "Desvinculando..." : "Confirmar desvinculación"}</button></div></div></section></div>;
}
