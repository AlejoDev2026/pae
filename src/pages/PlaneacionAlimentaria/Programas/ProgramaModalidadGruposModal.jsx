import { useCallback, useEffect, useMemo, useState } from "react";
import { FaCheck, FaClockRotateLeft, FaPencil, FaPlus, FaTrash, FaXmark } from "react-icons/fa6";
import { toast } from "react-toastify";
import { configurarGrupoProgramaModalidad, historialGrupoProgramaModalidad, listarConfiguracionesGrupo, modificarGrupoProgramaModalidad, retirarGrupoProgramaModalidad } from "../services/gruposBeneficiariosService";

const fechaBogota = () => {
  const partes = new Intl.DateTimeFormat("en-CA", { timeZone: "America/Bogota", year: "numeric", month: "2-digit", day: "2-digit" }).formatToParts(new Date());
  const valor = (tipo) => partes.find((parte) => parte.type === tipo)?.value;
  return `${valor("year")}-${valor("month")}-${valor("day")}`;
};
const formularioVacio = () => ({ idGrupo: "", rangos: [{ edadMinima: "", edadMaxima: "" }], vigenciaDesde: fechaBogota(), vigenciaHasta: "" });
const campo = "h-10 w-full rounded-lg border border-slate-300 px-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100";
const ordenEstados = { ACTUAL: 0, FUTURA: 1, HISTORICA: 2, CANCELADA: 3 };
const estadoVisual = (estado) => ({ ACTUAL: ["Actual", "border-emerald-200 bg-emerald-50 text-emerald-700"], FUTURA: ["Programada", "border-blue-200 bg-blue-50 text-blue-800"], HISTORICA: ["Histórica", "border-slate-200 bg-slate-100 text-slate-600"], CANCELADA: ["Cancelada", "border-red-200 bg-red-50 text-red-700"] }[estado] || ["Sin clasificar", "border-slate-200 bg-slate-100 text-slate-600"]);
const puedeOperar = (configuracion) => !configuracion.cerradoAt
  && Number(configuracion.cancelada) !== 1
  && ["ACTUAL", "FUTURA"].includes(configuracion.estadoAplicacion);
const vigenciasSeSuperponen = (desdeA, hastaA, desdeB, hastaB) => desdeA <= hastaB && hastaA >= desdeB;

export default function ProgramaModalidadGruposModal({ programa, modalidad, onClose }) {
  const [datos, setDatos] = useState({ gruposDisponibles: [], configuraciones: [] });
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");
  const [modal, setModal] = useState(null);
  const [formulario, setFormulario] = useState(formularioVacio);
  const [procesando, setProcesando] = useState(false);
  const [historial, setHistorial] = useState([]);

  const cargar = useCallback(async (signal) => {
    setCargando(true); setError("");
    try {
      const respuesta = await listarConfiguracionesGrupo({ idPrograma: programa.id, idModalidad: modalidad.id, incluirHistorial: 1 }, signal);
      if (!signal?.aborted) {
        const respuestaDatos = respuesta.data || { gruposDisponibles: [], configuraciones: [] };
        const configuraciones = respuestaDatos.configuraciones || [];
        const gruposDisponibles = (respuestaDatos.gruposDisponibles || []).filter((grupo) => !configuraciones.some((configuracion) => {
          if (Number(configuracion.grupoBeneficiarioId) !== Number(grupo.id) || Number(configuracion.cancelada) === 1) return false;
          return vigenciasSeSuperponen(configuracion.vigenciaDesde, configuracion.vigenciaHasta || programa.fechaFin, programa.fechaInicio, programa.fechaFin);
        }));
        setDatos({ ...respuestaDatos, gruposDisponibles });
      }
    } catch (e) {
      if (e.name !== "AbortError" && !signal?.aborted) setError(e.message || "No fue posible consultar las configuraciones.");
    } finally { if (!signal?.aborted) setCargando(false); }
  }, [modalidad.id, programa.fechaFin, programa.fechaInicio, programa.id]);
  useEffect(() => { const controller = new AbortController(); cargar(controller.signal); return () => controller.abort(); }, [cargar]);

  const configuraciones = useMemo(() => [...(datos.configuraciones || [])].sort((a, b) => {
    const orden = (ordenEstados[a.estadoAplicacion] ?? 9) - (ordenEstados[b.estadoAplicacion] ?? 9);
    return orden || String(b.vigenciaDesde || "").localeCompare(String(a.vigenciaDesde || ""));
  }), [datos.configuraciones]);
  const abrirNuevo = () => { if (!datos.gruposDisponibles?.length) return toast.info("Todos los grupos disponibles ya están configurados para este período."); setFormulario({ ...formularioVacio(), vigenciaDesde: programa.fechaInicio, vigenciaHasta: programa.fechaFin }); setModal("formulario"); };
  const editar = (configuracion) => { setFormulario({ idConfiguracion: configuracion.id, idGrupo: configuracion.grupoBeneficiarioId, rangos: configuracion.rangos.map((rango) => ({ edadMinima: rango.edadMinima, edadMaxima: rango.edadMaxima })), programarCambio: false, fechaEfectiva: fechaBogota() }); setModal("formulario"); };
  const actualizarRango = (indice, nombre, valor) => setFormulario((anterior) => ({ ...anterior, rangos: anterior.rangos.map((rango, posicion) => posicion === indice ? { ...rango, [nombre]: valor } : rango) }));
  const guardar = async (event) => {
    event.preventDefault(); if (procesando) return;
    const rangos = formulario.rangos.map((rango) => ({ edadMinima: String(rango.edadMinima).trim(), edadMaxima: String(rango.edadMaxima).trim() }));
    const vigenciaDesde = formulario.idConfiguracion ? (formulario.programarCambio ? formulario.fechaEfectiva : fechaBogota()) : programa.fechaInicio;
    const vigenciaHasta = formulario.idConfiguracion ? "" : programa.fechaFin;
    if (!formulario.idGrupo) return toast.warning("Selecciona un grupo de beneficiarios.");
    if (!rangos.length) return toast.warning("Debes registrar al menos un rango de edad.");
    for (const rango of rangos) {
      if (!/^\d+$/.test(rango.edadMinima) || Number(rango.edadMinima) > 120) return toast.warning("Edad mínima inválida. Debe ser un entero entre 0 y 120.");
      if (!/^\d+$/.test(rango.edadMaxima) || Number(rango.edadMaxima) > 120) return toast.warning("Edad máxima inválida. Debe ser un entero entre 0 y 120.");
      if (Number(rango.edadMinima) > Number(rango.edadMaxima)) return toast.warning("El rango de edad está invertido: la edad mínima no puede superar la máxima.");
    }
    if (vigenciaDesde < programa.fechaInicio || vigenciaDesde > programa.fechaFin) return toast.warning("La fecha efectiva debe estar dentro del período del programa.");
    setProcesando(true);
    try {
      const cuerpo = formulario.idConfiguracion ? { idConfiguracion: formulario.idConfiguracion, rangos, vigenciaDesde, vigenciaHasta } : { idPrograma: programa.id, idModalidad: modalidad.id, idGrupo: formulario.idGrupo, rangos, vigenciaDesde, vigenciaHasta };
      const respuesta = formulario.idConfiguracion ? await modificarGrupoProgramaModalidad(cuerpo) : await configurarGrupoProgramaModalidad(cuerpo);
      toast.success(respuesta.mensaje); setModal(null); await cargar();
    } catch (e) { toast.error(e.message || "No fue posible guardar la configuración."); } finally { setProcesando(false); }
  };
  const retirar = async (configuracion) => {
    if (procesando) return; setProcesando(true);
    try { const respuesta = await retirarGrupoProgramaModalidad({ idConfiguracion: configuracion.id }); toast.success(respuesta.mensaje); setModal(null); await cargar(); } catch (e) { toast.error(e.message || "No fue posible retirar la configuración."); } finally { setProcesando(false); }
  };
  const verHistorial = async (configuracion) => {
    if (procesando) return; setProcesando(true);
    try { const respuesta = await historialGrupoProgramaModalidad({ idPrograma: programa.id, idModalidad: modalidad.id, idGrupo: configuracion.grupoBeneficiarioId }); setHistorial(respuesta.data || []); setModal("historial"); } catch (e) { toast.error(e.message || "No fue posible consultar el historial."); } finally { setProcesando(false); }
  };

  return <div className="fixed inset-0 z-[120] flex items-center justify-center bg-slate-950/40 p-4"><section role="dialog" aria-modal="true" className="flex max-h-[90vh] w-full max-w-6xl flex-col overflow-hidden rounded-2xl bg-white shadow-xl"><header className="flex justify-between gap-4 bg-[#2446bf] px-5 py-4 text-white"><div><h2 className="text-lg font-black">Configurar grupos</h2><p className="mt-1 text-sm text-blue-100">{programa.nombre} · {modalidad.nombre}</p><p className="text-xs text-blue-100">Período: {programa.fechaInicio} a {programa.fechaFin} · Referencia de edad: {programa.fechaInicio}</p></div><button type="button" onClick={onClose} className="rounded-lg p-2 hover:bg-white/15" aria-label="Cerrar"><FaXmark /></button></header><div className="min-h-0 overflow-y-auto p-5"><div className="mb-4 flex justify-end"><button type="button" disabled={procesando} onClick={abrirNuevo} className="inline-flex items-center gap-2 rounded-lg bg-blue-800 px-4 py-2 text-sm font-bold text-white disabled:cursor-not-allowed disabled:opacity-50"><FaPlus />Agregar grupo</button></div><div className="overflow-x-auto rounded-2xl border border-slate-200"><table className="min-w-[900px] w-full text-sm"><thead className="bg-slate-100 text-left text-slate-600"><tr><th className="px-4 py-3">Grupo</th><th className="px-4 py-3">Rangos</th><th className="px-4 py-3">Vigencia</th><th className="px-4 py-3">Estado</th><th className="px-4 py-3 text-center">Acciones</th></tr></thead><tbody className="divide-y divide-slate-100">{cargando ? <FilaMensaje texto="Cargando configuraciones..." /> : error ? <FilaMensaje texto={error} clase="text-red-700" /> : configuraciones.length === 0 ? <FilaMensaje texto="No hay grupos configurados para esta modalidad." /> : configuraciones.map((configuracion) => <tr key={configuracion.id} className="hover:bg-blue-50/40"><td className="px-4 py-3"><b>{configuracion.grupoCodigo}</b><p className="text-slate-600">{configuracion.grupoNombre}</p></td><td className="px-4 py-3">{configuracion.rangos.map((rango) => `${rango.edadMinima}-${rango.edadMaxima}`).join(", ")}</td><td className="px-4 py-3">{configuracion.vigenciaDesde} {configuracion.vigenciaHasta ? `a ${configuracion.vigenciaHasta}` : ""}</td><td className="px-4 py-3"><Etiqueta configuracion={configuracion} /></td><td className="px-4 py-3"><div className="flex justify-center gap-2">{puedeOperar(configuracion) && <><button type="button" disabled={procesando} onClick={() => editar(configuracion)} className="inline-flex items-center gap-1 rounded-lg bg-amber-50 px-2 py-1.5 text-xs font-bold text-amber-700 disabled:opacity-50"><FaPencil />Modificar</button><button type="button" disabled={procesando} onClick={() => setModal({ tipo: "retirar", configuracion })} className="inline-flex items-center gap-1 rounded-lg bg-red-50 px-2 py-1.5 text-xs font-bold text-red-700 disabled:opacity-50"><FaTrash />Retirar</button></>}<button type="button" disabled={procesando} onClick={() => verHistorial(configuracion)} className="inline-flex items-center gap-1 rounded-lg bg-blue-50 px-2 py-1.5 text-xs font-bold text-blue-700 disabled:opacity-50"><FaClockRotateLeft />Historial</button></div></td></tr>)}</tbody></table></div></div><footer className="border-t border-slate-200 p-4 text-right"><button type="button" onClick={onClose} className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold">Cerrar</button></footer></section>{modal === "formulario" && <Formulario datos={formulario} grupos={datos.gruposDisponibles} programa={programa} procesando={procesando} setDatos={setFormulario} actualizarRango={actualizarRango} onClose={() => !procesando && setModal(null)} onSubmit={guardar} />}{modal?.tipo === "retirar" && <Confirmar configuracion={modal.configuracion} procesando={procesando} onClose={() => !procesando && setModal(null)} onConfirm={() => retirar(modal.configuracion)} />}{modal === "historial" && <Historial datos={historial} onClose={() => setModal(null)} />}</div>;
}

function FilaMensaje({ texto, clase = "text-slate-500" }) { return <tr><td colSpan="5" className={`p-10 text-center ${clase}`}>{texto}</td></tr>; }
function Etiqueta({ configuracion }) { const [texto, clase] = estadoVisual(configuracion.estadoAplicacion); return <span className={`rounded-full border px-2 py-1 text-xs font-bold ${clase}`}>{texto}</span>; }
function Formulario({ datos, grupos, programa, procesando, setDatos, actualizarRango, onClose, onSubmit }) { const editar = Boolean(datos.idConfiguracion); return <div className="fixed inset-0 z-[130] flex items-center justify-center bg-slate-950/20 p-4"><section role="dialog" aria-modal="true" className="max-h-[90vh] w-full max-w-3xl overflow-y-auto rounded-2xl border border-slate-200 bg-white shadow-2xl"><header className="bg-[#2446bf] px-5 py-4 text-white"><h3 className="font-black">{editar ? "Versionar configuración" : "Agregar grupo"}</h3></header><form onSubmit={onSubmit} className="space-y-4 p-5"><label className="block text-sm font-bold">Grupo<select disabled={editar} value={datos.idGrupo} onChange={(event) => setDatos({ ...datos, idGrupo: event.target.value })} className={campo}><option value="">Selecciona un grupo</option>{grupos.map((grupo) => <option key={grupo.id} value={grupo.id}>{grupo.codigo} · {grupo.nombre}</option>)}</select></label>{editar ? <label className="block rounded-xl border border-slate-200 bg-slate-50 p-3 text-sm"><input type="checkbox" checked={Boolean(datos.programarCambio)} onChange={(event) => setDatos({ ...datos, programarCambio: event.target.checked })} className="mr-2" />Programar fecha efectiva del cambio{datos.programarCambio && <input required type="date" min={programa.fechaInicio} max={programa.fechaFin} value={datos.fechaEfectiva} onChange={(event) => setDatos({ ...datos, fechaEfectiva: event.target.value })} className={`${campo} mt-3`} />}</label> : <p className="rounded-xl border border-slate-200 bg-slate-50 p-3 text-sm text-slate-600">Esta configuración usará automáticamente todo el período del programa: <b>{programa.fechaInicio}</b> a <b>{programa.fechaFin}</b>.</p>}<div><p className="text-sm font-bold">Rango de grados escolares</p>{datos.rangos.map((rango, indice) => <div key={indice} className="mt-2 flex gap-2"><input type="number" min="0" max="120" value={rango.edadMinima} onChange={(event) => actualizarRango(indice, "edadMinima", event.target.value)} placeholder="Mínima" className={campo} /><input type="number" min="0" max="120" value={rango.edadMaxima} onChange={(event) => actualizarRango(indice, "edadMaxima", event.target.value)} placeholder="Máxima" className={campo} />{datos.rangos.length > 1 && <button type="button" onClick={() => setDatos({ ...datos, rangos: datos.rangos.filter((_, posicion) => posicion !== indice) })} className="text-sm text-red-700">Quitar</button>}</div>)}<button type="button" onClick={() => setDatos({ ...datos, rangos: [...datos.rangos, { edadMinima: "", edadMaxima: "" }] })} className="mt-3 text-sm font-bold text-blue-800">+ Añadir intervalo</button></div><p className="text-xs text-slate-500">La fecha de referencia de edad será automáticamente {programa.fechaInicio}.</p><div className="flex justify-end gap-3 border-t border-slate-200 pt-4"><button type="button" onClick={onClose} className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold">Cancelar</button><button disabled={procesando} className="inline-flex items-center gap-2 rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white disabled:opacity-50"><FaCheck />{procesando ? "Guardando..." : editar ? "Crear nueva versión" : "Configurar grupo"}</button></div></form></section></div>; }
function Confirmar({ configuracion, procesando, onClose, onConfirm }) { return <div className="fixed inset-0 z-[130] flex items-center justify-center bg-slate-950/20 p-4"><section role="dialog" aria-modal="true" className="w-full max-w-lg rounded-2xl border border-slate-200 bg-white shadow-2xl"><header className="bg-[#2446bf] px-5 py-4 text-white"><h3 className="font-black">Retirar grupo</h3></header><div className="p-5"><p className="text-sm">Se cerrará la configuración de <b>{configuracion.grupoNombre}</b> sin eliminar su historial.</p><div className="mt-5 flex justify-end gap-3"><button onClick={onClose} disabled={procesando} type="button" className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold disabled:opacity-50">Cancelar</button><button disabled={procesando} onClick={onConfirm} type="button" className="rounded-xl bg-red-700 px-4 py-2 text-sm font-bold text-white disabled:opacity-50">{procesando ? "Retirando..." : "Confirmar retiro"}</button></div></div></section></div>; }
function Historial({ datos, onClose }) { return <div className="fixed inset-0 z-[130] flex items-center justify-center bg-slate-950/20 p-4"><section role="dialog" aria-modal="true" className="max-h-[90vh] w-full max-w-3xl overflow-y-auto rounded-2xl border border-slate-200 bg-white shadow-2xl"><header className="flex justify-between bg-[#2446bf] px-5 py-4 text-white"><h3 className="font-black">Historial de configuraciones</h3><button onClick={onClose} className="rounded-lg p-1 hover:bg-white/15" aria-label="Cerrar"><FaXmark /></button></header><div className="space-y-3 p-5">{datos.length === 0 ? <p className="rounded-xl border border-slate-200 bg-slate-50 p-4 text-sm text-slate-500">No hay versiones históricas para este grupo.</p> : datos.map((configuracion) => <div key={configuracion.id} className="rounded-xl border border-slate-200 bg-slate-50 p-4 text-sm shadow-sm"><div className="flex items-start justify-between gap-3"><div><b className="text-slate-800">{configuracion.grupoNombre}</b><p className="mt-1 text-slate-600">{configuracion.rangos.map((rango) => `${rango.edadMinima}-${rango.edadMaxima}`).join(", ")}</p><p className="mt-1 text-xs text-slate-500">{configuracion.vigenciaDesde} {configuracion.vigenciaHasta ? `a ${configuracion.vigenciaHasta}` : ""}</p></div><Etiqueta configuracion={configuracion} /></div></div>)}</div></section></div>; }
