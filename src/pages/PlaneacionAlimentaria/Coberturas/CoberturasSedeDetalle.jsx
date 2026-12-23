import { useCallback, useEffect, useMemo, useState } from "react";
import { FaArrowLeft, FaChevronDown, FaClockRotateLeft, FaFloppyDisk, FaUsers } from "react-icons/fa6";
import { useNavigate, useParams } from "react-router";
import { toast } from "react-toastify";
import { detalleCoberturaSede, guardarCoberturas, historialCoberturas } from "../services/coberturasService";

const numero = (valor) => new Intl.NumberFormat("es-CO").format(Number(valor || 0));
const fecha = (valor) => valor ? new Intl.DateTimeFormat("es-CO", { dateStyle: "medium" }).format(new Date(`${valor}T00:00:00`)) : "Sin fecha final";

function resumenModalidad(modalidad) {
  const total = modalidad.grupos.length;
  const configurados = modalidad.grupos.filter((grupo) => grupo.cobertura.estado === "CONFIGURADA").length;
  const pendientes = total - configurados;
  if (!total) return { total, configurados, pendientes, estado: "SIN_GRUPOS", etiqueta: "Sin grupos", clase: "bg-slate-100 text-slate-600" };
  if (!configurados) return { total, configurados, pendientes, estado: "SIN_CONFIGURAR", etiqueta: "Sin configurar", clase: "bg-slate-100 text-slate-600" };
  if (pendientes) return { total, configurados, pendientes, estado: "PARCIAL", etiqueta: "Parcial", clase: "bg-amber-100 text-amber-700" };
  return { total, configurados, pendientes, estado: "CONFIGURADA", etiqueta: "Configurada", clase: "bg-emerald-100 text-emerald-700" };
}

export default function CoberturasSedeDetalle() {
  const { programaId, sedeId } = useParams();
  const navigate = useNavigate();
  const [detalle, setDetalle] = useState(null);
  const [valores, setValores] = useState({});
  const [motivo, setMotivo] = useState("");
  const [cargando, setCargando] = useState(true);
  const [guardando, setGuardando] = useState(false);
  const [error, setError] = useState("");
  const [historial, setHistorial] = useState([]);
  const [verHistorial, setVerHistorial] = useState(false);
  const [filtrosHistorial, setFiltrosHistorial] = useState({ modalidadId: "", grupoBeneficiarioId: "" });
  const [modalidadAbiertaId, setModalidadAbiertaId] = useState(null);
  const [todasExpandidas, setTodasExpandidas] = useState(false);

  const cargar = useCallback(async (signal) => {
    setCargando(true); setError("");
    try {
      const respuesta = await detalleCoberturaSede({ programaId, sedeId }, signal);
      if (signal?.aborted) return;
      setDetalle(respuesta.data);
      const siguientes = {};
      (respuesta.data?.modalidades || []).forEach((modalidad) => modalidad.grupos.forEach((grupo) => {
        if (grupo.cobertura.estado === "CONFIGURADA") siguientes[`${modalidad.id}:${grupo.grupoBeneficiarioId}`] = String(grupo.cobertura.cantidad);
      }));
      setValores(siguientes);
    } catch (e) {
      if (!signal?.aborted) setError(e.message || "No fue posible cargar la sede.");
    } finally {
      if (!signal?.aborted) setCargando(false);
    }
  }, [programaId, sedeId]);

  useEffect(() => {
    const controller = new AbortController();
    cargar(controller.signal);
    return () => controller.abort();
  }, [cargar]);

  const cambios = useMemo(() => {
    if (!detalle) return [];
    const lista = [];
    detalle.modalidades.forEach((modalidad) => modalidad.grupos.forEach((grupo) => {
      const clave = `${modalidad.id}:${grupo.grupoBeneficiarioId}`;
      const valor = valores[clave];
      if (valor === undefined || valor === "") return;
      const cantidad = Number(valor);
      if (!Number.isInteger(cantidad) || cantidad < 0 || cantidad > 4294967295) return;
      const actual = grupo.cobertura.estado === "CONFIGURADA" ? Number(grupo.cobertura.cantidad) : null;
      if (actual === cantidad) return;
      lista.push({ modalidadId: modalidad.id, grupoBeneficiarioId: grupo.grupoBeneficiarioId, cantidad, ...(grupo.cobertura.estado === "CONFIGURADA" ? { versionEsperada: grupo.cobertura.version } : {}) });
    }));
    return lista;
  }, [detalle, valores]);

  const consultarHistorial = async () => {
    try {
      const respuesta = await historialCoberturas({ programaId, sedeId, pagina: 1, limite: 50, ...filtrosHistorial });
      setHistorial(respuesta.data || []); setVerHistorial(true);
    } catch (e) { toast.error(e.message); }
  };

  const guardar = async () => {
    if (!cambios.length) return toast.info("No hay cambios para guardar.");
    if (!motivo.trim() || motivo.trim().length > 500) return toast.warning("Escribe un motivo de máximo 500 caracteres.");
    setGuardando(true);
    try {
      await guardarCoberturas({ programaId: Number(programaId), sedeId: Number(sedeId), motivo: motivo.trim(), coberturas: cambios });
      toast.success("Coberturas guardadas correctamente.");
      setMotivo(""); await cargar();
      if (verHistorial) consultarHistorial();
    } catch (e) {
      toast.error(e.status === 409 ? "La configuración cambió. Actualiza la información antes de volver a guardar." : e.message);
    } finally { setGuardando(false); }
  };

  const volver = () => navigate(`/planeacion/programas/${programaId}/coberturas`);
  const alternarTodas = () => { setTodasExpandidas((actual) => !actual); setModalidadAbiertaId(null); };
  if (cargando) return <DetalleSkeleton onBack={volver} />;
  if (error || !detalle) return <div className="w-full min-w-0 p-4 sm:p-6 lg:p-8"><article className="min-h-0 min-w-0 rounded-2xl bg-white p-8 text-center shadow-lg"><p className="text-red-700">{error || "No fue posible cargar la sede."}</p><button type="button" onClick={volver} className="mt-4 rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold">Volver al listado</button></article></div>;

  const institucion = detalle.contextoInstitucional?.institucion?.nombre || (detalle.contextoInstitucional?.ambigua ? "Relación institucional por revisar" : "Sin institución vigente");
  return <div className="w-full min-w-0 p-4 sm:p-6 lg:p-8"><article className="min-h-0 min-w-0 rounded-2xl bg-white p-5 shadow-lg sm:p-6"><header className="flex min-w-0 flex-col gap-4 border-b border-slate-100 pb-5 lg:flex-row lg:items-center lg:justify-between"><div className="flex min-w-0 items-start gap-3"><div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-blue-800"><FaUsers className="text-lg" /></div><div className="min-w-0"><p className="text-xs font-bold uppercase tracking-wide text-amber-700">Coberturas por sede</p><h1 className="truncate text-xl font-bold text-slate-800">{detalle.sede.nombre}</h1><p className="mt-1 break-words text-sm text-slate-500">{detalle.programa.codigo} · {detalle.programa.nombre} · {institucion}</p></div></div><div className="flex w-full flex-wrap gap-2 lg:w-auto lg:shrink-0"><button type="button" onClick={alternarTodas} className="inline-flex h-10 items-center gap-2 rounded-lg border border-blue-200 bg-blue-50 px-3 text-sm font-semibold text-blue-800 hover:bg-blue-100">{todasExpandidas ? "Contraer todo" : "Expandir todo"}</button><button type="button" onClick={consultarHistorial} className="inline-flex h-10 items-center gap-2 rounded-lg border border-slate-300 bg-white px-3 text-sm font-semibold text-slate-700 hover:bg-slate-100"><FaClockRotateLeft />Historial</button><button type="button" onClick={volver} className="inline-flex h-10 items-center gap-2 rounded-lg border border-slate-300 bg-white px-3 text-sm font-semibold text-slate-700 hover:bg-slate-100"><FaArrowLeft />Volver</button></div></header><div className="mt-6 min-h-0 min-w-0 flex-1 overflow-y-auto overflow-x-hidden pr-1"><div className="space-y-5">{detalle.modalidades.map((modalidad) => <ModalidadAcordeon key={modalidad.id} modalidad={modalidad} abierta={todasExpandidas || modalidadAbiertaId === modalidad.id} conCambios={cambios.some((cambio) => cambio.modalidadId === modalidad.id)} valores={valores} onCambiarValor={setValores} onAlternar={() => { setTodasExpandidas(false); setModalidadAbiertaId((actual) => actual === modalidad.id ? null : modalidad.id); }} />)}</div><section className="mt-6 min-w-0 rounded-2xl border border-amber-100 bg-amber-50 p-5"><div className="flex min-w-0 flex-col gap-4 lg:flex-row lg:items-end"><label className="block min-w-0 flex-1 text-sm font-bold text-slate-700">Motivo del cambio<textarea value={motivo} onChange={(e) => setMotivo(e.target.value)} maxLength="500" placeholder="Describe el motivo de la actualización" className="mt-1 min-h-24 w-full min-w-0 rounded-xl border border-amber-200 bg-white p-3 font-normal outline-none focus:border-amber-500 focus:ring-2 focus:ring-amber-100" /></label><button type="button" disabled={guardando || !cambios.length} onClick={guardar} className="inline-flex h-11 shrink-0 items-center justify-center gap-2 rounded-xl bg-blue-800 px-5 text-sm font-bold text-white hover:bg-blue-900 disabled:cursor-not-allowed disabled:opacity-50"><FaFloppyDisk />{guardando ? "Guardando…" : `Guardar${cambios.length ? ` (${cambios.length})` : ""}`}</button></div></section>{detalle.coberturasConservadas?.length > 0 && <section className="mt-6 min-w-0 rounded-2xl border border-slate-200 bg-slate-50 p-5"><h2 className="font-bold text-slate-800">Coberturas conservadas — Solo lectura</h2><div className="mt-3 grid min-w-0 gap-3 md:grid-cols-2">{detalle.coberturasConservadas.map((cobertura) => <div key={`${cobertura.modalidadId}:${cobertura.grupoBeneficiarioId}`} className="min-w-0 rounded-xl bg-white p-4 shadow-sm"><p className="break-words font-semibold text-slate-800">{cobertura.modalidadCodigo} · {cobertura.modalidadNombre}</p><p className="mt-1 break-words text-sm text-slate-600">{cobertura.grupoCodigo} · {cobertura.grupoNombre}</p><p className="mt-3 font-bold text-slate-800">{numero(cobertura.cantidad)} beneficiarios</p><p className="text-xs text-slate-500">Versión {cobertura.version} · {cobertura.estado}</p></div>)}</div></section>}{verHistorial && <Historial detalle={detalle} filtros={filtrosHistorial} setFiltros={setFiltrosHistorial} filas={historial} onFiltrar={consultarHistorial} />}</div></article></div>;
}

function ModalidadAcordeon({ modalidad, abierta, conCambios, valores, onCambiarValor, onAlternar }) {
  const resumen = resumenModalidad(modalidad);
  const panelId = `modalidad-${modalidad.id}-grupos`;
  return <section className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm"><button type="button" onClick={onAlternar} aria-expanded={abierta} aria-controls={panelId} className="flex w-full min-w-0 items-center gap-3 bg-blue-50/70 px-4 py-3 text-left transition-colors hover:bg-blue-100/70 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-blue-700 sm:px-5"><span className="flex min-h-10 min-w-10 max-w-28 shrink items-center justify-center break-all rounded-xl bg-blue-100 px-2 text-center text-xs font-black text-blue-800">{modalidad.codigo}</span><span className="min-w-0 flex-1"><span className="block break-words font-bold text-slate-800">{modalidad.nombre}</span><span className="mt-1 block text-xs text-slate-500">{resumen.total} grupo{resumen.total === 1 ? "" : "s"} · {resumen.configurados} configurado{resumen.configurados === 1 ? "" : "s"} · {resumen.pendientes} pendiente{resumen.pendientes === 1 ? "" : "s"}</span></span><span className="hidden items-center gap-2 sm:flex"><span className={`rounded-full px-2.5 py-1 text-xs font-bold ${resumen.clase}`}>{resumen.etiqueta}</span>{conCambios && <span className="rounded-full bg-blue-800 px-2.5 py-1 text-xs font-bold text-white">Cambios sin guardar</span>}</span><FaChevronDown className={`shrink-0 text-sm text-blue-800 transition-transform duration-200 ${abierta ? "rotate-180" : ""}`} /></button><div className="flex flex-wrap gap-2 border-t border-slate-100 bg-white px-4 py-2 sm:hidden"><span className={`rounded-full px-2.5 py-1 text-xs font-bold ${resumen.clase}`}>{resumen.etiqueta}</span>{conCambios && <span className="rounded-full bg-blue-800 px-2.5 py-1 text-xs font-bold text-white">Cambios sin guardar</span>}</div>{abierta && <div id={panelId} className="border-t border-slate-100 p-3 sm:p-4"><div className="space-y-3">{modalidad.grupos.length ? modalidad.grupos.map((grupo) => <GrupoCobertura key={`${modalidad.id}:${grupo.grupoBeneficiarioId}`} modalidadId={modalidad.id} grupo={grupo} valores={valores} onCambiarValor={onCambiarValor} />) : <p className="rounded-xl bg-slate-50 p-4 text-sm text-slate-500">No hay grupos configurables para esta modalidad.</p>}</div></div>}</section>;
}

function GrupoCobertura({ modalidadId, grupo, valores, onCambiarValor }) {
  const clave = `${modalidadId}:${grupo.grupoBeneficiarioId}`;
  const invalido = valores[clave] !== undefined && valores[clave] !== "" && (!/^\d+$/.test(valores[clave]) || Number(valores[clave]) > 4294967295);
  return <div className="grid min-w-0 gap-4 rounded-xl bg-slate-50 p-4 lg:grid-cols-[minmax(0,1fr)_220px] lg:items-center"><div className="min-w-0"><div className="flex flex-wrap items-center gap-2"><p className="break-words font-bold text-slate-800">{grupo.codigo} · {grupo.nombre}</p>{grupo.cobertura.estado === "CONFIGURADA" && <span className="rounded-full bg-white px-2 py-1 text-xs font-semibold text-slate-500">Configurada</span>}</div><div className="mt-2 flex flex-wrap gap-2">{grupo.estadosConfiguracion.map((estado) => <span key={estado.id} className={`rounded-full px-2.5 py-1 text-xs font-bold ${estado.estado === "FUTURA" ? "bg-blue-100 text-blue-700" : "bg-emerald-100 text-emerald-700"}`}>{estado.estado === "FUTURA" ? `Futuro · ${fecha(estado.vigenciaDesde)}` : "Actual"}</span>)}</div></div><label className="block min-w-0 text-sm font-bold text-slate-700">Beneficiarios<input inputMode="numeric" value={valores[clave] ?? ""} onChange={(e) => onCambiarValor((actual) => ({ ...actual, [clave]: e.target.value }))} placeholder="Sin configurar" className={`mt-1 h-11 w-full min-w-0 rounded-xl border bg-white px-3 font-normal outline-none ${invalido ? "border-red-400" : "border-slate-300 focus:border-blue-800 focus:ring-2 focus:ring-blue-100"}`} /><span className={`mt-1 block text-xs ${invalido ? "text-red-600" : "text-slate-500"}`}>{invalido ? "Ingresa un entero no negativo" : grupo.cobertura.estado === "CONFIGURADA" ? `Versión ${grupo.cobertura.version}` : "Sin configurar"}</span></label></div>;
}

function Historial({ detalle, filtros, setFiltros, filas, onFiltrar }) { return <section className="mt-6 min-w-0 overflow-hidden rounded-2xl border border-slate-200"><div className="flex min-w-0 flex-col gap-3 bg-slate-50 p-4 sm:flex-row sm:items-end sm:justify-between"><div><h2 className="font-bold text-slate-800">Historial de cobertura</h2><p className="text-sm text-slate-500">Solo lectura.</p></div><div className="flex w-full min-w-0 flex-wrap gap-2 sm:w-auto"><select value={filtros.modalidadId} onChange={(e) => setFiltros((actual) => ({ ...actual, modalidadId: e.target.value, grupoBeneficiarioId: "" }))} className="h-10 w-full min-w-0 rounded-xl border border-slate-300 bg-white px-3 text-sm sm:w-auto sm:max-w-56"><option value="">Todas las modalidades</option>{detalle.modalidades.map((modalidad) => <option key={modalidad.id} value={modalidad.id}>{modalidad.codigo} · {modalidad.nombre}</option>)}</select><select value={filtros.grupoBeneficiarioId} onChange={(e) => setFiltros((actual) => ({ ...actual, grupoBeneficiarioId: e.target.value }))} className="h-10 w-full min-w-0 rounded-xl border border-slate-300 bg-white px-3 text-sm sm:w-auto sm:max-w-56"><option value="">Todos los grupos</option>{detalle.modalidades.filter((modalidad) => !filtros.modalidadId || String(modalidad.id) === filtros.modalidadId).flatMap((modalidad) => modalidad.grupos).map((grupo) => <option key={grupo.grupoBeneficiarioId} value={grupo.grupoBeneficiarioId}>{grupo.codigo} · {grupo.nombre}</option>)}</select><button type="button" onClick={onFiltrar} className="h-10 w-full rounded-xl border border-slate-300 bg-white px-4 text-sm font-semibold hover:bg-slate-100 sm:w-auto">Filtrar</button></div></div><div className="overflow-x-auto"><table className="min-w-full text-sm"><thead className="border-b border-slate-200 bg-slate-100 text-left text-slate-600"><tr><th className="px-5 py-3">Fecha</th><th className="px-5 py-3">Grupo</th><th className="px-5 py-3">Cambio</th><th className="px-5 py-3">Motivo</th><th className="px-5 py-3">Usuario</th></tr></thead><tbody className="divide-y divide-slate-100">{filas.length ? filas.map((fila) => <tr key={fila.id} className="hover:bg-blue-50/40"><td className="px-5 py-3">{fila.createdAt}</td><td className="px-5 py-3">{fila.modalidad.nombre} · {fila.grupo.nombre}</td><td className="px-5 py-3">{fila.accion === "CREACION" ? `Creación: ${numero(fila.cantidadNueva)}` : `${numero(fila.cantidadAnterior)} → ${numero(fila.cantidadNueva)}`}</td><td className="px-5 py-3">{fila.motivo}</td><td className="px-5 py-3">{fila.usuario?.nombre || "Usuario no disponible"}</td></tr>) : <tr><td colSpan="5" className="px-5 py-12 text-center text-slate-500">No hay eventos registrados.</td></tr>}</tbody></table></div></section>; }
function Skeleton({ clase }) { return <span className={`block animate-pulse rounded-md bg-slate-200/70 ${clase}`} />; }
function DetalleSkeleton({ onBack }) { return <div className="w-full min-w-0 p-4 sm:p-6 lg:p-8"><article className="min-h-0 min-w-0 rounded-2xl bg-white p-5 shadow-lg sm:p-6"><header className="flex min-w-0 flex-col gap-4 border-b border-slate-100 pb-5 lg:flex-row lg:items-center lg:justify-between"><div className="flex min-w-0 gap-3"><span className="h-11 w-11 shrink-0 animate-pulse rounded-xl bg-blue-100" /><div className="min-w-0 space-y-2"><Skeleton clase="h-3 w-28" /><Skeleton clase="h-6 w-64 max-w-full" /><Skeleton clase="h-4 w-80 max-w-full" /></div></div><div className="flex w-full flex-wrap gap-2 lg:w-auto"><span className="h-10 w-28 animate-pulse rounded-lg bg-slate-200" /><button type="button" onClick={onBack} className="inline-flex h-10 items-center gap-2 rounded-lg border border-slate-300 px-3 text-sm font-semibold text-slate-700"><FaArrowLeft />Volver</button></div></header><div className="mt-6 min-h-0 min-w-0 flex-1 overflow-y-auto overflow-x-hidden pr-1"><div className="space-y-3">{[1, 2, 3].map((modalidad) => <section key={modalidad} className="rounded-2xl border border-slate-200 bg-white shadow-sm"><div className="flex items-center gap-3 bg-blue-50/70 px-4 py-3"><Skeleton clase="h-10 w-12" /><div className="flex-1 space-y-2"><Skeleton clase="h-4 w-48 max-w-full" /><Skeleton clase="h-3 w-64 max-w-full" /></div><Skeleton clase="h-6 w-20" /></div></section>)}</div></div></article></div>; }
