import { useCallback, useEffect, useRef, useState } from "react";
import {
  FaArrowLeft,
  FaCheck,
  FaClockRotateLeft,
  FaGear,
  FaMoon,
  FaPlus,
  FaSun,
  FaTrash,
  FaUtensils,
  FaXmark,
} from "react-icons/fa6";
import { useLocation, useNavigate, useParams } from "react-router";
import { toast } from "react-toastify";
import {
  agregarIngredientesMenu,
  anularConfirmacionMenu,
  confirmarPreparacionMenu,
  detalleMenu,
  guardarGramajesMenu,
  historialConfirmacionesMenu,
  inicializarIngredientesPreparacionMenu,
  ingredientesMenuDisponibles,
  ingredientesPreparacionMenu,
  indicadoresMenu,
  matrizGramajesMenu,
  modalidadesMenuDisponibles,
  preparacionesMenu,
  preparacionesMenuListar,
  retirarIngredienteMenu,
  revisionPreparacionMenu,
  vincularModalidadesMenu,
  vincularPreparacionesMenu,
} from "../services/menusCiclosService";

const estados = {
  NO_DISPONIBLE: ["No disponible", "slate"],
  SIN_CONFIGURAR: ["Sin configurar", "slate"],
  CONFIGURACION_INCOMPLETA: ["Incompleta", "amber"],
  PENDIENTE_CONFIRMACION: ["Pendiente", "blue"],
  CONFIRMADA: ["Confirmada", "emerald"],
  REQUIERE_RECONFIRMACION: ["Requiere confirmación", "red"],
};
const clases = {
  slate: "border-slate-200 bg-slate-100 text-slate-700",
  amber: "border-amber-200 bg-amber-50 text-amber-700",
  blue: "border-blue-200 bg-blue-50 text-blue-700",
  emerald: "border-emerald-200 bg-emerald-50 text-emerald-700",
  red: "border-red-200 bg-red-50 text-red-700",
};
function Badge({ estado }) {
  const [texto, tono] = estados[estado] || estados.NO_DISPONIBLE;
  return (
    <span
      className={`rounded-full border px-2 py-1 text-xs font-bold ${clases[tono]}`}
    >
      {texto}
    </span>
  );
}

export default function MenuPreparacionesConfiguracion() {
  const { idPrograma, menuId } = useParams(),
    nav = useNavigate(),
    loc = useLocation();
  const rutaCalendario = `/planeacion/programas/${idPrograma}/calendario`;
  const rutaMenus = `/planeacion/programas/${idPrograma}/menus`;
  const origen = loc.state?.origen;
  const rutaRetorno = loc.state?.rutaRetorno;
  const retornoCalendario =
    origen === "calendario" && rutaRetorno === rutaCalendario;
  const retornoMenus = origen === "menus" && rutaRetorno === rutaMenus;
  const calendario = retornoCalendario ? loc.state?.calendario : null;
  const fechaReferencia = calendario?.fecha || "";
  const volver = () =>
    nav(retornoCalendario ? rutaCalendario : rutaMenus, {
      state: retornoCalendario
        ? { ...loc.state, calendario }
        : retornoMenus
          ? { origen: "menus", rutaRetorno: rutaMenus }
          : undefined,
    });
  const [menu, setMenu] = useState(null),
    [preps, setPreps] = useState([]),
    [ind, setInd] = useState(null),
    [editor, setEditor] = useState(null),
    [selector, setSelector] = useState(null),
    [error, setError] = useState("");
  const cargar = useCallback(
    async (s) => {
      try {
        const [m, p, i] = await Promise.all([
          detalleMenu({ programaId: idPrograma, menuId }, s),
          preparacionesMenuListar({ programaId: idPrograma, menuId }, s),
          indicadoresMenu({ programaId: idPrograma, menuId, fechaReferencia }, s),
        ]);
        if (s.aborted) return;
        setMenu(m.data);
        setPreps(p.data || []);
        setInd(i.data);
        setError("");
      } catch (e) {
        if (!s.aborted) setError(e.message);
      }
    },
    [fechaReferencia, idPrograma, menuId],
  );
  useEffect(() => {
    const c = new AbortController();
    cargar(c.signal);
    return () => c.abort();
  }, [cargar]);
  if (!menu)
    return (
      <main className="p-6 text-sm text-slate-500">
        {error || "Cargando configuración del menú…"}
      </main>
    );
  const mods = menu.modalidades || [];
  return (
    <main className="h-[95vh] w-full p-4 sm:p-6 lg:p-8">
      <article className="flex h-full min-h-0 flex-col rounded-2xl bg-white p-5 shadow-lg sm:p-6">
        <header className="flex items-center justify-between border-b border-slate-100 pb-5">
          <div>
            <button
              onClick={volver}
              className="inline-flex items-center gap-2 text-sm font-semibold text-slate-600"
            >
              <FaArrowLeft />
              {retornoCalendario ? "Calendario alimentario" : "Menús"}
            </button>
            <h1 className="mt-3 text-xl font-bold">{menu.nombre}</h1>
            {fechaReferencia && (
              <p className="mt-1 text-xs text-slate-500">
                Fecha evaluada: {fechaReferencia.split("-").reverse().join("/")}
              </p>
            )}
          </div>
          <span className="rounded-xl bg-blue-50 px-3 py-2 text-sm font-bold text-blue-800">
            {ind?.estados?.CONFIRMADA || 0} de{" "}
            {ind?.configuracionesEsperadas || 0} confirmadas
          </span>
        </header>
        {error && <p className="mt-4 text-sm text-red-700">{error}</p>}
        <div className="mt-4 flex flex-wrap justify-end gap-3">
          <button
            type="button"
            onClick={() => setSelector("modalidades")}
            className="inline-flex h-10 items-center gap-2 rounded-lg border border-blue-200 bg-blue-50 px-4 text-sm font-semibold text-blue-800 hover:bg-blue-100"
          >
            <FaUtensils />
            Asociar modalidades
          </button>
          <button
            type="button"
            onClick={() => setSelector("preparaciones")}
            className="inline-flex h-10 items-center gap-2 rounded-lg bg-blue-800 px-4 text-sm font-semibold text-white hover:bg-blue-900"
          >
            <FaPlus />
            Asociar preparaciones
          </button>
        </div>
        <section className="mt-6 flex min-h-0 flex-1 flex-col overflow-hidden rounded-2xl border border-slate-200">
          <div className="min-h-0 flex-1 overflow-auto">
            <table className="min-w-[680px] w-full table-fixed text-sm">
              <colgroup>
                <col className="w-72" />
                {mods.map((m) => <col key={m.id} className="w-48" />)}
              </colgroup>
              <thead className="sticky top-0 z-10 border-b border-slate-200 bg-slate-100 text-left text-slate-600">
                <tr>
                  <th className="px-5 py-3">Preparación</th>
                  {mods.map((m) => (
                    <th key={m.id} className="w-48 px-5 py-3 text-center align-middle">
                      {m.nombre}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {preps.map((p) => (
                  <tr key={p.menuPreparacionId} className="hover:bg-blue-50/40">
                    <td className="px-5 py-3">
                      <span className="font-semibold">{p.nombre}</span>
                      <small className="mt-0.5 block text-xs text-slate-500">
                        {p.cantidadIngredientes} ingredientes
                      </small>
                    </td>
                    {mods.map((m) => {
                      const d = (ind?.desglosePorModalidad || []).find(
                        (x) => Number(x.menuModalidadId) === Number(m.id),
                      );
                      const estado =
                        (d?.preparaciones || []).find(
                          (x) =>
                            Number(x.menuPreparacionId) ===
                            Number(p.menuPreparacionId),
                        )?.estadoFuncional || "NO_DISPONIBLE";
                      return (
                        <td key={m.id} className="w-48 px-5 py-3 text-center align-middle">
                          <button
                            type="button"
                            onClick={() => setEditor({ ...p, modalidad: m })}
                            className="inline-flex items-center justify-center rounded-lg px-2 py-1 transition-colors hover:bg-blue-50 focus:outline-none focus:ring-2 focus:ring-blue-200"
                          >
                            <Badge estado={estado} />
                          </button>
                        </td>
                      );
                    })}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      </article>
      {editor && (
        <Editor
          programa={idPrograma}
          menu={menuId}
          prep={editor}
          fechaReferencia={fechaReferencia}
          cerrar={() => {
            setEditor(null);
            cargar(new AbortController().signal);
          }}
        />
      )}
      {selector && (
        <Selector
          tipo={selector}
          programa={idPrograma}
          menu={menuId}
          cerrar={() => {
            setSelector(null);
            cargar(new AbortController().signal);
          }}
        />
      )}
    </main>
  );
}
function IconoJornada({ modalidad }) {
  const jornada =
    typeof modalidad.jornada === "string"
      ? modalidad.jornada.trim().toUpperCase()
      : "";
  const Icono =
    jornada === "AM" ? FaSun : jornada === "PM" ? FaMoon : FaUtensils;
  return (
    <Icono className="shrink-0 text-base text-[#3563B5]" aria-hidden="true" />
  );
}
function Selector({ tipo, programa, menu, cerrar }) {
  const [datos, setDatos] = useState([]),
    [seleccion, setSeleccion] = useState(new Set()),
    [q, setQ] = useState(""),
    [error, setError] = useState(""),
    [busy, setBusy] = useState(false),
    esModalidades = tipo === "modalidades";
  useEffect(() => {
    const c = new AbortController();
    const llamada = esModalidades
      ? modalidadesMenuDisponibles(
          { programaId: programa, menuId: menu },
          c.signal,
        )
      : preparacionesMenu({ programaId: programa, menuId: menu, q }, c.signal);
    llamada
      .then((r) => !c.signal.aborted && setDatos(r.data || []))
      .catch((e) => !c.signal.aborted && setError(e.message));
    return () => c.abort();
  }, [tipo, programa, menu, esModalidades ? null : q]);
  const asociada = (x) => Boolean(esModalidades ? x.asociada : x.vinculada);
  const alternar = (id) =>
    setSeleccion((v) => {
      const n = new Set(v);
      n.has(id) ? n.delete(id) : n.add(id);
      return n;
    });
  const guardar = async () => {
    setBusy(true);
    try {
      const ids = [...seleccion].map(Number);
      if (esModalidades)
        await vincularModalidadesMenu({
          programaId: Number(programa),
          menuId: Number(menu),
          modalidadIds: ids,
        });
      else
        await vincularPreparacionesMenu({
          programaId: Number(programa),
          menuId: Number(menu),
          preparacionIds: ids,
        });
      cerrar();
    } catch (e) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  };
  const termino = q.trim().toLowerCase();
  const visibles = datos
    .filter(
      (x) =>
        !termino ||
        [x.codigo, x.nombre, x.descripcion]
          .filter(Boolean)
          .some((v) => String(v).toLowerCase().includes(termino)),
    )
    .sort(
      (a, b) =>
        Number(asociada(b)) - Number(asociada(a)) ||
        String(a.nombre || "").localeCompare(String(b.nombre || "")),
    );
  const cantidadAsociadas = datos.filter(asociada).length,
    cantidadDisponibles = datos.length - cantidadAsociadas,
    todoAsociado = datos.length > 0 && cantidadDisponibles === 0;
  return (
    <Modal
      titulo={`Asociar ${tipo}`}
      cerrar={cerrar}
      claseModal={esModalidades ? "!h-auto !max-h-[85vh] max-w-[650px]" : ""}
      claseContenido={esModalidades ? "overflow-y-auto" : ""}
      pie={
        <Pie
          cerrar={cerrar}
          guardar={guardar}
          busy={busy}
          deshabilitarGuardar={!seleccion.size}
          text={`Asociar (${seleccion.size})`}
        />
      }
    >
      <input
        value={q}
        onChange={(e) => setQ(e.target.value)}
        placeholder="Buscar"
        className="h-11 w-full rounded-xl border border-slate-300 px-3 outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
      />
      <div
        className={`mt-3 space-y-2 overflow-y-auto ${esModalidades ? "max-h-[calc(85vh-17rem)]" : "min-h-0 flex-1"}`}
      >
        {visibles.map((x) => {
          const id = String(x.modalidadId || x.id),
            yaAsociada = asociada(x),
            activo = seleccion.has(id);
          return (
            <label
              key={id}
              className={`flex gap-3 rounded-xl border px-3 py-2.5 ${yaAsociada ? "cursor-not-allowed border-slate-200 bg-slate-100 text-slate-500" : activo ? "cursor-pointer border-blue-300 bg-blue-50" : "cursor-pointer border-slate-200 bg-white hover:bg-blue-50"}`}
            >
              <input
                type="checkbox"
                checked={yaAsociada || activo}
                disabled={yaAsociada || busy}
                onChange={() => !yaAsociada && alternar(id)}
                className="mt-0.5 accent-blue-800"
              />
              <span>
                <b className="text-sm">
                  {x.codigo && `${x.codigo} · `}
                  {x.nombre}
                </b>
                {yaAsociada ? (
                  <small className="mt-1 block font-semibold text-slate-500">
                    Ya asociada
                  </small>
                ) : (
                  x.descripcion && (
                    <small className="mt-1 block text-xs text-slate-500">
                      {x.descripcion}
                    </small>
                  )
                )}
              </span>
            </label>
          );
        })}
        {todoAsociado && (
          <p className="rounded-lg bg-slate-50 px-3 py-3 text-sm text-slate-600">
            Todas las{" "}
            {esModalidades
              ? "modalidades disponibles ya están asociadas a este menú"
              : "preparaciones disponibles ya están asociadas a este menú"}
            .
          </p>
        )}
        {!visibles.length && !todoAsociado && (
          <p className="rounded-lg bg-slate-50 px-3 py-3 text-sm text-slate-500">
            No hay resultados para la búsqueda.
          </p>
        )}
      </div>
      <div className="mt-3 flex justify-between text-xs font-medium text-slate-500">
        <span>
          {cantidadAsociadas} asociada{cantidadAsociadas === 1 ? "" : "s"}
        </span>
        <span>
          {cantidadDisponibles} disponible{cantidadDisponibles === 1 ? "" : "s"}
        </span>
      </div>
      {error && <p className="mt-2 text-sm text-red-700">{error}</p>}
    </Modal>
  );
}
function Editor({ programa, menu, prep, fechaReferencia, cerrar }) {
  const modalidad = prep.modalidad?.id,
    modalidadSeleccionada = prep.modalidad,
    [matriz, setMatriz] = useState(null),
    [revision, setRevision] = useState(null),
    [ingredientes, setIngredientes] = useState([]),
    [historial, setHistorial] = useState([]),
    [cambios, setCambios] = useState({}),
    [busy, setBusy] = useState(false),
    [error, setError] = useState(""),
    [selectorIngredientes, setSelectorIngredientes] = useState(false),
    [retiroPendiente, setRetiroPendiente] = useState(null),
    [anulacionPendiente, setAnulacionPendiente] = useState(null),
    inicializacionesIntentadas = useRef(new Set());
  const cargar = useCallback(
    async (s) => {
      if (!modalidad) return;
      try {
        const base = {
          programaId: programa,
          menuId: menu,
          menuPreparacionId: prep.menuPreparacionId,
          menuModalidadId: modalidad,
          fechaReferencia,
        };
        const [m, r, i, h] = await Promise.all([
          matrizGramajesMenu(base, s),
          revisionPreparacionMenu(base, s),
          ingredientesPreparacionMenu(
            {
              programaId: programa,
              menuId: menu,
              menuPreparacionId: prep.menuPreparacionId,
            },
            s,
          ),
          historialConfirmacionesMenu(
            {
              programaId: programa,
              menuId: menu,
              menuPreparacionId: prep.menuPreparacionId,
            },
            s,
          ),
        ]);
        if (s.aborted) return;
        if (
          i.inicializacionPendiente &&
          !inicializacionesIntentadas.current.has(prep.menuPreparacionId)
        ) {
          inicializacionesIntentadas.current.add(prep.menuPreparacionId);
          const inicializacion = await inicializarIngredientesPreparacionMenu({
            programaId: Number(programa),
            menuId: Number(menu),
            menuPreparacionId: prep.menuPreparacionId,
          });
          if (s.aborted) return;
          if (inicializacion.data?.inicializada) {
            toast.success("Ingredientes base inicializados correctamente.");
            return cargar(s);
          }
        }
        const ingredientesAsociados = i.data || [];
        const clasificacionIngrediente = (x) =>
          ingredientesAsociados.find(
            (y) =>
              Number(y.menuPreparacionProductoId) ===
                Number(x.menuPreparacionProductoId) ||
              Number(y.productoId) === Number(x.productoId),
          )?.clasificacionIngrediente;
        setMatriz({
          ...m.data,
          ingredientes: (m.data?.ingredientes || []).map((x) => ({
            ...x,
            clasificacionIngrediente: clasificacionIngrediente(x),
          })),
        });
        setRevision(r.data);
        setIngredientes(ingredientesAsociados);
        setHistorial(
          (h.data || []).filter(
            (x) => Number(x.menuModalidadId) === Number(modalidad),
          ),
        );
        setCambios({});
        setError("");
      } catch (e) {
        if (!s.aborted) setError(e.message);
      }
    },
    [programa, menu, prep.menuPreparacionId, modalidad, fechaReferencia],
  );
  useEffect(() => {
    const c = new AbortController();
    cargar(c.signal);
    return () => c.abort();
  }, [cargar]);
  const guardar = async () => {
    const gramajes = Object.entries(cambios).map(
      ([clave, cantidadBrutaPorBeneficiario]) => {
        const [menuPreparacionProductoId, programaModalidadGrupoId] =
          clave.split(":");
        return {
          menuPreparacionProductoId: Number(menuPreparacionProductoId),
          programaModalidadGrupoId: Number(programaModalidadGrupoId),
          cantidadBrutaPorBeneficiario:
            cantidadBrutaPorBeneficiario === ""
              ? null
              : cantidadBrutaPorBeneficiario,
        };
      },
    );
    if (!gramajes.length) return;
    setBusy(true);
    try {
      await guardarGramajesMenu({
        programaId: Number(programa),
        menuId: Number(menu),
        menuPreparacionId: prep.menuPreparacionId,
        menuModalidadId: Number(modalidad),
        fechaReferencia,
        configuracionHash: matriz.configuracionHash,
        gramajes,
      });
      toast.success("Gramajes guardados.");
      cargar(new AbortController().signal);
    } catch (e) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  };
  const confirmar = async () => {
    setBusy(true);
    try {
      await confirmarPreparacionMenu({
        programaId: Number(programa),
        menuId: Number(menu),
        menuPreparacionId: prep.menuPreparacionId,
        menuModalidadId: Number(modalidad),
        fechaReferencia,
        configuracionHash: revision.configuracionHash,
        observacion: "",
      });
      toast.success("Configuración confirmada.");
      cargar(new AbortController().signal);
    } catch (e) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  };
  const retirar = async (i) => {
    setBusy(true);
    try {
      await retirarIngredienteMenu({
        programaId: Number(programa),
        menuId: Number(menu),
        menuPreparacionId: prep.menuPreparacionId,
        menuPreparacionProductoId: i.menuPreparacionProductoId,
      });
      setRetiroPendiente(null);
      toast.success("Ingrediente retirado correctamente.");
      cargar(new AbortController().signal);
    } catch (e) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  };
  const anular = async () => {
    const pendiente = anulacionPendiente;
    if (!pendiente?.motivo.trim())
      return setError("Ingresa el motivo de la anulación.");
    setBusy(true);
    try {
      await anularConfirmacionMenu({
        programaId: Number(programa),
        menuId: Number(menu),
        menuPreparacionId: prep.menuPreparacionId,
        menuModalidadId: Number(pendiente.registro.menuModalidadId),
        confirmacionId: pendiente.registro.confirmacionId,
        motivoAnulacion: pendiente.motivo.trim(),
      });
      setAnulacionPendiente(null);
      toast.success("Confirmación anulada correctamente.");
      cargar(new AbortController().signal);
    } catch (e) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  };
  const gruposGramajes = (matriz?.gruposBeneficiarios || []).map((g) => ({
    programaModalidadGrupoId: Number(g.id),
    grupoNombre: g.grupoNombre,
  }));
  return (
    <>
      {" "}
      <Modal
        titulo={`Configurar · ${prep.nombre}`}
        cerrar={cerrar}
        pie={
          <Pie
            cerrar={cerrar}
            guardar={guardar}
            confirmar={revision?.puedeConfirmar ? confirmar : null}
            busy={busy}
            text="Guardar gramajes"
          />
        }
      >
        <div className="relative flex min-h-11 shrink-0 items-center gap-3 overflow-hidden rounded-[10px] border border-[#D4E1F5] bg-[#EFF5FF] px-3 py-2 pl-4 text-sm font-medium text-[#243B60] before:absolute before:inset-y-0 before:left-0 before:w-1 before:bg-[#4678CC]">
          <IconoJornada modalidad={modalidadSeleccionada} />
          <span>{modalidadSeleccionada?.nombre}</span>
        </div>
        {selectorIngredientes && (
          <SelectorIngredientes
            programa={programa}
            menu={menu}
            prep={prep}
            cerrar={() => setSelectorIngredientes(false)}
            actualizar={() => cargar(new AbortController().signal)}
          />
        )}
        <div className="mt-4 flex shrink-0 items-center justify-between gap-3">
          <h3 className="font-bold">Ingredientes y gramajes</h3>
          <button
            type="button"
            onClick={() => setSelectorIngredientes(true)}
            disabled={busy}
            className="inline-flex shrink-0 items-center gap-1.5 rounded-lg border border-blue-200 bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-800 disabled:opacity-50"
          >
            <FaPlus />
            Agregar ingrediente
          </button>
        </div>
        <div className="mt-2 min-h-0 flex-1 overflow-auto rounded-xl border border-slate-200">
          <table className="min-w-full table-fixed text-sm">
            <thead className="sticky top-0 z-20 border-b border-slate-200 bg-slate-100 text-slate-600">
              <tr>
                <th className="sticky left-0 z-30 w-64 bg-slate-100 px-3 py-2.5 text-left">
                  Ingrediente
                </th>
                {gruposGramajes.map((g) => (
                  <th
                    key={g.programaModalidadGrupoId}
                    className="min-w-36 whitespace-normal px-3 py-2.5 text-center leading-5"
                  >
                    {g.grupoNombre}
                  </th>
                ))}
                <th className="w-24 px-3 py-2.5 text-center">Acciones</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {(matriz?.ingredientes || []).length ? (
                (matriz.ingredientes || []).map((i) => (
                  <tr
                    key={i.menuPreparacionProductoId}
                    className="hover:bg-blue-50/40"
                  >
                    <td className="sticky left-0 z-10 bg-white px-3 py-2 text-slate-800">
                      <div className="flex flex-wrap items-baseline gap-x-1.5">
                        <span className="font-semibold">{i.descripcion}</span>
                        <small className="text-xs text-slate-500">
                          ·{" "}
                          {i.unidadSimbolo ||
                            i.unidadCodigo ||
                            i.unidadNombre ||
                            "Unidad no definida"}
                        </small>
                      </div>
                      {i.clasificacionIngrediente && (
                        <span
                          className={`mt-1 block w-fit rounded-full px-2 py-0.5 text-[10px] font-bold ${i.clasificacionIngrediente === "BASE" ? "bg-blue-50 text-blue-700" : "bg-amber-50 text-amber-700"}`}
                        >
                          {i.clasificacionIngrediente === "BASE"
                            ? "Base"
                            : "Personalizado"}
                        </span>
                      )}
                    </td>
                    {gruposGramajes.map((grupo) => {
                      const g = i.gramajes.find(
                        (celda) =>
                          Number(celda.programaModalidadGrupoId) ===
                          grupo.programaModalidadGrupoId,
                      );
                      const clave = `${i.menuPreparacionProductoId}:${grupo.programaModalidadGrupoId}`;
                      return (
                        <td key={clave} className="px-3 py-2 text-center">
                          <input
                            disabled={busy}
                            value={
                              cambios[clave] ??
                              g?.cantidadBrutaPorBeneficiario ??
                              ""
                            }
                            onChange={(e) =>
                              setCambios((v) => ({
                                ...v,
                                [clave]: e.target.value,
                              }))
                            }
                            inputMode="decimal"
                            className="h-9 w-full min-w-24 rounded-lg border border-slate-300 px-2 text-center outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
                            placeholder="—"
                          />
                        </td>
                      );
                    })}
                    <td className="px-3 py-2 text-center">
                      <button
                        type="button"
                        onClick={() => setRetiroPendiente(i)}
                        disabled={busy}
                        className="inline-flex h-9 w-9 items-center justify-center rounded-lg bg-red-50 text-red-700 hover:bg-red-100 disabled:opacity-50"
                        title="Retirar ingrediente"
                        aria-label={`Retirar ${i.descripcion}`}
                      >
                        <FaTrash />
                      </button>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td
                    colSpan={(matriz?.gruposBeneficiarios || []).length + 2}
                    className="px-3 py-5 text-center text-sm text-slate-500"
                  >
                    Esta preparación no tiene ingredientes independientes.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
        <section className="mt-4 shrink-0">
          <h3 className="flex items-center gap-2 font-bold">
            <FaClockRotateLeft />
            Historial de confirmaciones
          </h3>
          {historial.length ? (
            <div className="mt-2 space-y-1">
              {historial.map((h) => (
                <div
                  key={h.confirmacionId}
                  className="flex justify-between rounded-lg border border-slate-200 px-3 py-2 text-xs"
                >
                  <span>
                    {h.confirmadaAt} ·{" "}
                    {Number(h.estado) ? "Vigente" : "Anulada"}
                  </span>
                  {Number(h.estado) === 1 && (
                    <button
                      onClick={() =>
                        setAnulacionPendiente({ registro: h, motivo: "" })
                      }
                      className="text-red-700"
                    >
                      Anular
                    </button>
                  )}
                </div>
              ))}
            </div>
          ) : (
            <p className="mt-2 rounded-lg bg-slate-50 px-3 py-2 text-sm text-slate-500">
              No hay confirmaciones registradas para esta preparación.
            </p>
          )}
        </section>
        {error && <p className="mt-3 shrink-0 text-sm text-red-700">{error}</p>}
      </Modal>
      {retiroPendiente && (
        <Modal
          titulo="Retirar ingrediente"
          cerrar={() => !busy && setRetiroPendiente(null)}
          claseModal="max-w-md"
          claseContenido=""
        >
          <p className="text-sm text-slate-700">
            ¿Deseas retirar <b>{retiroPendiente.descripcion}</b>?
          </p>
          <p className="mt-3 rounded-lg bg-amber-50 px-3 py-2 text-sm text-amber-800">
            El retiro afecta únicamente la preparación de este menú.
          </p>
          <footer className="mt-5 flex justify-end gap-3 border-t border-slate-200 pt-4">
            <button
              type="button"
              onClick={() => setRetiroPendiente(null)}
              disabled={busy}
              className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold"
            >
              Cancelar
            </button>
            <button
              type="button"
              onClick={() => retirar(retiroPendiente)}
              disabled={busy}
              className="rounded-lg bg-red-700 px-4 py-2 text-sm font-semibold text-white hover:bg-red-800 disabled:opacity-50"
            >
              {busy ? "Retirando…" : "Retirar"}
            </button>
          </footer>
        </Modal>
      )}
      {anulacionPendiente && (
        <Modal
          titulo="Anular confirmación"
          cerrar={() => !busy && setAnulacionPendiente(null)}
          claseModal="max-w-md"
          claseContenido=""
        >
          <p className="text-sm text-slate-700">
            Indica el motivo para anular esta confirmación.
          </p>
          <label className="mt-4 block text-sm font-semibold">
            Motivo
            <textarea
              value={anulacionPendiente.motivo}
              onChange={(e) =>
                setAnulacionPendiente((x) => ({ ...x, motivo: e.target.value }))
              }
              rows="3"
              className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
            />
          </label>
          <footer className="mt-5 flex justify-end gap-3 border-t border-slate-200 pt-4">
            <button
              type="button"
              onClick={() => setAnulacionPendiente(null)}
              disabled={busy}
              className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold"
            >
              Cancelar
            </button>
            <button
              type="button"
              onClick={anular}
              disabled={busy}
              className="rounded-lg bg-red-700 px-4 py-2 text-sm font-semibold text-white hover:bg-red-800 disabled:opacity-50"
            >
              {busy ? "Anulando…" : "Anular"}
            </button>
          </footer>
        </Modal>
      )}
    </>
  );
}
function SelectorIngredientes({ programa, menu, prep, cerrar, actualizar }) {
  const [datos, setDatos] = useState([]),
    [seleccion, setSeleccion] = useState(new Set()),
    [q, setQ] = useState(""),
    [error, setError] = useState(""),
    [busy, setBusy] = useState(false);
  useEffect(() => {
    const c = new AbortController();
    ingredientesMenuDisponibles(
      {
        programaId: programa,
        menuId: menu,
        menuPreparacionId: prep.menuPreparacionId,
        q,
        pagina: 1,
        limite: 50,
      },
      c.signal,
    )
      .then((r) => !c.signal.aborted && setDatos(r.data || []))
      .catch((e) => !c.signal.aborted && setError(e.message));
    return () => c.abort();
  }, [programa, menu, prep.menuPreparacionId, q]);
  const alternar = (id) =>
    setSeleccion((v) => {
      const n = new Set(v);
      n.has(id) ? n.delete(id) : n.add(id);
      return n;
    });
  const guardar = async () => {
    if (!seleccion.size) return;
    setBusy(true);
    try {
      await agregarIngredientesMenu({
        programaId: Number(programa),
        menuId: Number(menu),
        menuPreparacionId: prep.menuPreparacionId,
        productoIds: [...seleccion].map(Number),
      });
      toast.success("Ingredientes agregados correctamente.");
      actualizar();
      cerrar();
    } catch (e) {
      setError(e.message);
    } finally {
      setBusy(false);
    }
  };
  const disponibles = datos.filter((x) => !x.asociadoVigentemente);
  return (
    <Modal
      titulo="Agregar ingredientes"
      cerrar={cerrar}
      pie={
        <Pie
          cerrar={cerrar}
          guardar={guardar}
          busy={busy}
          deshabilitarGuardar={!seleccion.size}
          text={`Agregar (${seleccion.size})`}
        />
      }
    >
      <input
        value={q}
        onChange={(e) => setQ(e.target.value)}
        placeholder="Buscar ingredientes"
        className="h-11 w-full rounded-xl border border-slate-300 px-3 outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
      />
      <div className="mt-3 min-h-0 flex-1 space-y-2 overflow-y-auto">
        {disponibles.length ? (
          disponibles.map((x) => {
            const id = String(x.productoId),
              activo = seleccion.has(id);
            return (
              <label
                key={x.productoId}
                className={`flex cursor-pointer gap-3 rounded-xl border px-3 py-2.5 ${activo ? "border-blue-300 bg-blue-50" : "border-slate-200 bg-white hover:bg-blue-50"}`}
              >
                <input
                  type="checkbox"
                  checked={activo}
                  onChange={() => alternar(id)}
                  className="accent-blue-800"
                />
                <span>
                  <b className="text-sm">
                    {x.codigo} · {x.nombre}
                  </b>
                  <small className="block text-xs text-slate-500">
                    {x.unidadSimbolo ||
                      x.unidadCodigo ||
                      x.unidadNombre ||
                      "Unidad de gramaje pendiente"}
                  </small>
                </span>
              </label>
            );
          })
        ) : (
          <p className="rounded-lg bg-slate-50 px-3 py-3 text-sm text-slate-500">
            No hay ingredientes disponibles para agregar.
          </p>
        )}
      </div>
      {error && <p className="mt-2 text-sm text-red-700">{error}</p>}
    </Modal>
  );
}
function Modal({
  titulo,
  cerrar,
  children,
  pie,
  claseModal = "",
  claseContenido = "",
}) {
  return (
    <div className="fixed inset-0 z-[120] flex items-center justify-center bg-slate-950/40 p-4">
      <section
        role="dialog"
        aria-modal="true"
        className={`flex ${claseModal || "h-[80vh] max-w-6xl"} w-full flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-xl`}
      >
        <header className="flex shrink-0 items-center justify-between border-b border-slate-200 p-4">
          <h2 className="font-bold text-slate-800">{titulo}</h2>
          <button
            onClick={cerrar}
            className="rounded-lg p-2 text-slate-500 hover:bg-slate-100"
          >
            <FaXmark />
          </button>
        </header>
        <div
          className={`flex min-h-0 ${claseContenido || "flex-1 overflow-hidden"} flex-col p-5`}
        >
          {children}
        </div>
        {pie}
      </section>
    </div>
  );
}
function Pie({
  cerrar,
  guardar,
  confirmar,
  busy,
  text,
  deshabilitarGuardar = false,
}) {
  return (
    <footer className="flex shrink-0 justify-end gap-3 border-t border-slate-200 bg-white p-4">
      <button
        onClick={cerrar}
        disabled={busy}
        className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold"
      >
        Cancelar
      </button>
      <button
        onClick={guardar}
        disabled={busy || deshabilitarGuardar}
        className="rounded-lg bg-blue-800 px-4 py-2 text-sm font-semibold text-white disabled:opacity-50"
      >
        {busy ? "Guardando…" : text}
      </button>
      {confirmar && (
        <button
          onClick={confirmar}
          disabled={busy}
          className="inline-flex items-center gap-2 rounded-lg bg-emerald-700 px-4 py-2 text-sm font-semibold text-white disabled:opacity-50"
        >
          <FaCheck />
          Confirmar
        </button>
      )}
    </footer>
  );
}
