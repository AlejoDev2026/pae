import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { useLocation, useNavigate, useParams } from "react-router";
import {
  FaArrowLeft,
  FaCalendarDay,
  FaCalendarDays,
  FaCalendarPlus,
  FaCheck,
  FaChevronLeft,
  FaChevronRight,
  FaCircleInfo,
  FaClockRotateLeft,
  FaLayerGroup,
  FaMagnifyingGlass,
  FaTrash,
  FaTriangleExclamation,
  FaUtensils,
} from "react-icons/fa6";
import { toast } from "react-toastify";
import {
  detalleCalendario,
  diagnosticoCalendario,
  guardarCalendario,
  historialCalendario,
  listarCalendario,
  listarMenusCalendarioDisponibles,
  moverCalendario,
  retirarCalendario,
} from "../services/menusCiclosService";
import {
  fechaReferenciaPrograma,
  useProgramaContext,
} from "../context/ProgramaContext";
import { obtenerFestivoColombia } from "../utils/festivosColombia";

const iso = (d) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
const parse = (v) => new Date(`${v}T12:00:00`);
const fm = (v) => (v ? v.split("-").reverse().join("/") : "-");
const inicioSemana = (fecha) => {
  const resultado = new Date(fecha);
  resultado.setDate(resultado.getDate() - ((resultado.getDay() + 6) % 7));
  return resultado;
};
const sumarDias = (fecha, dias) =>
  new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate() + dias);
const rangoSemana = (inicio, fin) => {
  const mismoMes = inicio.getMonth() === fin.getMonth();
  const mismoAno = inicio.getFullYear() === fin.getFullYear();
  const formatoCompleto = new Intl.DateTimeFormat("es-CO", {
    day: "numeric",
    month: "long",
    year: "numeric",
  });
  if (mismoMes && mismoAno)
    return `${inicio.getDate()} al ${fin.getDate()} de ${new Intl.DateTimeFormat("es-CO", { month: "long", year: "numeric" }).format(fin)}`;
  return `${formatoCompleto.format(inicio)} al ${formatoCompleto.format(fin)}`;
};
const daysName = ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"];
const tones = [
  "border-sky-200 bg-sky-50 text-sky-900",
  "border-violet-200 bg-violet-50 text-violet-900",
  "border-emerald-200 bg-emerald-50 text-emerald-900",
  "border-amber-200 bg-amber-50 text-amber-900",
  "border-rose-200 bg-rose-50 text-rose-900",
  "border-indigo-200 bg-indigo-50 text-indigo-900",
];
const tone = (id) => tones[Number(id) % tones.length];
const state = (s, ok = true) =>
  !ok
    ? ["No programable", "border-red-200 bg-red-50 text-red-700"]
    : {
        CONFIRMADA: [
          "Confirmado",
          "border-emerald-200 bg-emerald-50 text-emerald-700",
        ],
        PENDIENTE_CONFIGURACION: [
          "Configuración pendiente",
          "border-amber-200 bg-amber-50 text-amber-800",
        ],
        PENDIENTE_CONFIRMACION: [
          "Por confirmar",
          "border-blue-200 bg-blue-50 text-blue-800",
        ],
        REQUIERE_RECONFIRMACION: [
          "Por reconfirmar",
          "border-violet-200 bg-violet-50 text-violet-800",
        ],
        NO_DISPONIBLE: [
          "Configuración requerida",
          "border-amber-200 bg-amber-50 text-amber-800",
        ],
      }[s] || [
        "Configuración requerida",
        "border-slate-200 bg-slate-50 text-slate-700",
      ];
const Btn = ({ children, primary, danger, ...props }) => (
  <button
    type="button"
    {...props}
    className={`inline-flex h-10 items-center justify-center gap-2 rounded-lg px-4 text-sm font-semibold disabled:cursor-not-allowed disabled:opacity-50 ${primary ? "bg-blue-800 text-white hover:bg-blue-900" : danger ? "border border-red-200 bg-red-50 text-red-700 hover:bg-red-100" : "border border-slate-300 text-slate-700 hover:bg-slate-50"} ${props.className || ""}`}
  >
    {children}
  </button>
);

export default function ProgramaCalendarioAlimentario() {
  const { idPrograma } = useParams();
  const nav = useNavigate();
  const loc = useLocation();
  const { programa, cargarPrograma } = useProgramaContext();
  const p = Number(programa?.id) === Number(idPrograma) ? programa : null;
  const back = loc.state?.calendario;
  const [mod, setMod] = useState(back?.modalidadId || "");
  const [month, setMonth] = useState(back?.mes ? parse(back.mes) : null);
  const [selected, setSelected] = useState(back?.fecha || "");
  const [q, setQ] = useState(back?.q || "");
  const [vista, setVista] = useState(back?.vista === "semana" ? "semana" : "mes");
  const [menus, setMenus] = useState([]);
  const [rows, setRows] = useState([]);
  const [dialog, setDialog] = useState(() =>
    back?.dialog?.tipo === "detalle"
      ? { t: "detail", id: back.dialog.programacionId }
      : null,
  );
  const [drag, setDrag] = useState(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [loading, setLoading] = useState(false);
  const restauracionDiagnosticoConsumida = useRef(false);
  const mods = useMemo(
    () => (p?.modalidades || []).filter((x) => x.vinculada),
    [p],
  );
  const days = useMemo(() => {
    if (vista === "semana") {
      const inicio = inicioSemana(selected ? parse(selected) : month || new Date());
      return Array.from({ length: 7 }, (_, i) => sumarDias(inicio, i));
    }
    if (!month) return [];
    const d = new Date(month);
    d.setDate(1 - ((d.getDay() + 6) % 7));
    return Array.from(
      { length: 42 },
      (_, i) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + i),
    );
  }, [month, selected, vista]);
  const fechaReferenciaVisible = useMemo(() => {
    if (!p || !days.length) return selected || "";
    const fechasVisibles = days.map(iso);
    if (selected && fechasVisibles.includes(selected) && selected >= p.fechaInicio && selected <= p.fechaFin)
      return selected;
    return fechasVisibles.find((fecha) => fecha >= p.fechaInicio && fecha <= p.fechaFin) || fechaReferenciaPrograma(p);
  }, [days, p, selected]);
  useEffect(() => {
    cargarPrograma(idPrograma).catch((e) => setError(e.message));
  }, [cargarPrograma, idPrograma]);
  useEffect(() => {
    if (!p) return;
    const r = fechaReferenciaPrograma(p),
      d = parse(r);
    setMonth((x) => x || new Date(d.getFullYear(), d.getMonth(), 1));
    setSelected((x) => x || r);
    setMod((x) => x || String(mods[0]?.id || ""));
  }, [mods, p]);
  const load = useCallback(async (signal) => {
    if (!p || !mod || !days.length) return;
    setLoading(true);
    setError("");
    try {
      const fechaDesde = iso(days[0]) < p.fechaInicio ? p.fechaInicio : iso(days[0]);
      const fechaHasta = iso(days[days.length - 1]) > p.fechaFin ? p.fechaFin : iso(days[days.length - 1]);
      const [a, b] = await Promise.all([
        fechaDesde <= fechaHasta
          ? listarCalendario({ programaId: idPrograma, modalidadId: mod, fechaDesde, fechaHasta }, signal)
          : Promise.resolve({ data: [] }),
        listarMenusCalendarioDisponibles({
          programaId: idPrograma,
          modalidadId: mod,
          fechaReferencia: fechaReferenciaVisible,
          q,
        }, signal),
      ]);
      if (signal?.aborted) return;
      setRows(a.data || []);
      setMenus(b.data || []);
    } catch (e) {
      if (!signal?.aborted) setError(e.message);
    } finally {
      if (!signal?.aborted) setLoading(false);
    }
  }, [days, fechaReferenciaVisible, idPrograma, mod, p, q]);
  useEffect(() => {
    const controlador = new AbortController();
    load(controlador.signal);
    return () => controlador.abort();
  }, [load]);
  useEffect(() => {
    if (restauracionDiagnosticoConsumida.current || dialog || back?.dialog?.tipo !== "diagnostico") return;
    const item = menus.find(
      (x) =>
        String(x.menuModalidadId) === String(back.dialog.menuModalidadId),
    );
    if (item) {
      restauracionDiagnosticoConsumida.current = true;
      setDialog({ t: "diagnosis", item, fecha: back.dialog.fecha || selected });
      const calendarioSinInstruccion = { ...back };
      delete calendarioSinInstruccion.dialog;
      nav(loc.pathname, {
        replace: true,
        state: { ...loc.state, calendario: calendarioSinInstruccion },
      });
    }
  }, [back, dialog, loc.pathname, loc.state, menus, nav, selected]);
  const byDate = useMemo(
    () =>
      rows.reduce((map, row) => {
        const collection = map.get(row.fecha) || Object.assign([], row);
        collection.push(row);
        map.set(row.fecha, collection);
        return map;
      }, new Map()),
    [rows],
  );
  const context = (dialogo, fechaContexto = selected) => ({
    origen: "calendario",
    rutaRetorno: `/planeacion/programas/${idPrograma}/calendario`,
    calendario: {
      modalidadId: mod,
      mes: iso(month),
      fecha: fechaContexto,
      q,
      vista,
      ...(dialogo ? { dialog: dialogo } : {}),
    },
  });
  const save = async (request, message) => {
    setBusy(true);
    try {
      await request();
      toast.success(message);
      await load();
      setDialog(null);
    } finally {
      setBusy(false);
    }
  };
  if (!p || !month)
    return (
      <main className="w-full p-4 sm:p-6 lg:p-8">
        <article className="rounded-2xl bg-white p-6 text-slate-600 shadow-lg">
          Cargando calendario…
        </article>
      </main>
    );
  const ref = fechaReferenciaPrograma(p);
  const tituloCalendario =
    vista === "semana"
      ? rangoSemana(days[0], days[days.length - 1])
      : new Intl.DateTimeFormat("es-CO", { month: "long", year: "numeric" })
          .format(month)
          .replace(/^./, (letter) => letter.toUpperCase());
  const navegarPeriodo = (direccion) => {
    const ajustarFechaSeleccionada = (desde, hasta, candidata) => {
      const inicioValido = iso(desde) < p.fechaInicio ? p.fechaInicio : iso(desde);
      const finValido = iso(hasta) > p.fechaFin ? p.fechaFin : iso(hasta);
      if (inicioValido > finValido) return iso(candidata);
      const fechaCandidata = iso(candidata);
      if (fechaCandidata < inicioValido) return inicioValido;
      if (fechaCandidata > finValido) return finValido;
      return fechaCandidata;
    };
    if (vista === "semana") {
      const destino = sumarDias(days[0], direccion * 7);
      setMonth(new Date(destino.getFullYear(), destino.getMonth(), 1));
      setSelected(ajustarFechaSeleccionada(destino, sumarDias(destino, 6), destino));
      return;
    }
    const destino = new Date(month.getFullYear(), month.getMonth() + direccion, 1);
    const ultimoDia = new Date(destino.getFullYear(), destino.getMonth() + 1, 0);
    const diaPreferido = selected ? parse(selected).getDate() : 1;
    const candidata = new Date(destino.getFullYear(), destino.getMonth(), Math.min(diaPreferido, ultimoDia.getDate()));
    setMonth(destino);
    setSelected(ajustarFechaSeleccionada(destino, ultimoDia, candidata));
  };
  const irAReferencia = () => {
    const fecha = parse(ref);
    setSelected(ref);
    setMonth(new Date(fecha.getFullYear(), fecha.getMonth(), 1));
  };
  return (
    <main className="flex h-full min-h-0 w-full min-w-0 flex-1 flex-col overflow-hidden px-4 py-3 sm:px-6 lg:px-8">
      <article className="flex h-full min-h-0 min-w-0 flex-1 flex-col rounded-2xl bg-white p-5 shadow-lg sm:p-6">
        <header className="flex flex-col gap-4 border-b border-slate-100 pb-5 lg:flex-row lg:items-center lg:justify-between">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800">
              <FaCalendarDay />
            </div>
            <div>
              <h1 className="text-xl font-bold text-slate-800">
                Calendario alimentario
              </h1>
              <p className="text-sm text-slate-500">
                {p.codigo} · {p.nombre} · Año {p.anioEscolar}
              </p>
            </div>
          </div>
          <div className="flex flex-wrap gap-2">
            <Btn
              onClick={() => setDialog({ t: "history" })}
              className="border-blue-200 bg-blue-50 text-blue-800 hover:bg-blue-100"
            >
              <FaClockRotateLeft />
              Historial
            </Btn>
            <Btn
              onClick={() => nav(`/planeacion/programas/ficha/${idPrograma}`)}
            >
              <FaArrowLeft />
              Volver a la ficha técnica
            </Btn>
          </div>
        </header>
        {error && (
          <p className="mt-4 rounded-xl border border-red-200 bg-red-50 p-3 text-sm text-red-700">
            {error}
          </p>
        )}
        <div className="mt-5 grid min-h-0 flex-1 gap-5 xl:grid-cols-[320px_minmax(0,1fr)]">
          <aside className="h-full min-h-0 overflow-x-hidden overflow-y-auto rounded-2xl border border-slate-200 bg-slate-50 p-4">
            <div className="flex items-center justify-between gap-3 border-b border-slate-200 pb-3">
              <div className="flex items-center gap-1.5">
                <h2 className="font-bold text-slate-800">Menús disponibles</h2>
                <span className="group relative">
                  <button
                    type="button"
                    aria-label="Ayuda para programar menús"
                    className="rounded-md p-1 text-slate-500 hover:bg-white hover:text-blue-800 focus:outline-none focus:ring-2 focus:ring-blue-200"
                  >
                    <FaCircleInfo />
                  </button>
                  <span
                    role="tooltip"
                    className="pointer-events-none absolute left-0 top-full z-20 mt-2 hidden w-56 rounded-lg border border-slate-200 bg-white p-2 text-xs font-medium text-slate-600 shadow-lg group-hover:block group-focus-within:block"
                  >
                    Arrastra un menú a una fecha o selecciónalo para
                    programarlo.
                  </span>
                </span>
              </div>
              <span className="rounded-full bg-white px-2 py-1 text-xs font-bold text-slate-600">
                {menus.length}
              </span>
            </div>
            <label className="relative mt-3 block">
              <span className="sr-only">Buscar menú</span>
              <FaMagnifyingGlass className="absolute left-3 top-3.5 text-slate-400" />
              <input
                value={q}
                onChange={(e) => setQ(e.target.value)}
                placeholder="Buscar menú..."
                className="h-11 w-full rounded-xl border border-slate-300 bg-white pl-10 pr-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
              />
            </label>
            <div className="mt-3 space-y-3">
              {loading ? (
                <Loading text="Consultando menús…" />
              ) : !menus.length ? (
                <Loading text="No hay menús para esta búsqueda." />
              ) : (
                menus.map((x) => (
                  <MenuCard
                    key={x.menuModalidadId}
                    item={x}
                    onDragStart={(event) => {
                      const arrastre = { kind: "new", menu: x };
                      event.dataTransfer.effectAllowed = "copy";
                      event.dataTransfer.setData(
                        "application/json",
                        JSON.stringify(arrastre),
                      );
                      setDrag(arrastre);
                    }}
                    onDragEnd={() => setDrag(null)}
                    onProgram={() =>
                      setDialog({
                        t: "assign",
                        date: selected,
                        current: byDate.get(selected),
                        menu: x,
                      })
                    }
                    onDiagnosis={() =>
                      setDialog({ t: "diagnosis", item: x, fecha: selected })
                    }
                  />
                ))
              )}
            </div>
          </aside>
          <section className="flex min-h-0 flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white">
            <header className="shrink-0 flex flex-col gap-3 border-b border-slate-200 bg-slate-50 px-4 py-3 sm:flex-row sm:items-center">
              <div>
                <h2 className="text-lg font-bold text-slate-800">{tituloCalendario}</h2>
                <p className="text-xs text-slate-500">
                  Fecha de referencia: {fm(fechaReferenciaVisible)}
                </p>
              </div>
              <div className="ml-auto flex flex-wrap items-center gap-2">
                <div className="inline-flex h-10 rounded-xl border border-slate-300 bg-white p-1 text-xs font-semibold">
                  <button type="button" onClick={() => setVista("mes")} className={`rounded-lg px-3 ${vista === "mes" ? "bg-blue-800 text-white" : "text-slate-600 hover:bg-slate-100"}`}>Mes</button>
                  <button type="button" onClick={() => setVista("semana")} className={`rounded-lg px-3 ${vista === "semana" ? "bg-blue-800 text-white" : "text-slate-600 hover:bg-slate-100"}`}>Semana</button>
                </div>
                <label className="w-full sm:w-64 xl:w-60">
                  <span className="sr-only">Modalidad</span>
                  <select
                    value={mod}
                    onChange={(e) => setMod(e.target.value)}
                    className="h-10 w-full rounded-xl border border-slate-300 bg-white px-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
                  >
                    {mods.map((x) => (
                      <option value={x.id} key={x.id}>
                        {x.codigo} · {x.nombre}
                      </option>
                    ))}
                  </select>
                </label>
                <Btn
                  onClick={() => navegarPeriodo(-1)}
                  aria-label={vista === "semana" ? "Semana anterior" : "Mes anterior"}
                  className="w-10 px-0"
                >
                  <FaChevronLeft />
                </Btn>
                <Btn
                  onClick={irAReferencia}
                >
                  Hoy
                </Btn>
                <Btn
                  onClick={() => navegarPeriodo(1)}
                  aria-label={vista === "semana" ? "Semana siguiente" : "Mes siguiente"}
                  className="w-10 px-0"
                >
                  <FaChevronRight />
                </Btn>
              </div>
            </header>
            <div className="grid shrink-0 grid-cols-7 border-b border-slate-200 bg-slate-100 text-center text-xs font-semibold text-slate-600">
              {daysName.map((x, indice) => (
                <div className="px-1 py-3" key={x}>
                  {vista === "semana" ? <><span className="block">{x}</span><span className="block text-sm text-slate-800">{days[indice]?.getDate()}</span></> : x}
                </div>
              ))}
            </div>
            <div className={`grid min-h-0 flex-1 grid-cols-7 ${vista === "semana" ? "grid-rows-1" : "grid-rows-6"}`}>
              {days.map((d) => (
                <Cell
                  key={iso(d)}
                  date={d}
                  row={byDate.get(iso(d))}
                  program={p}
                  month={month}
                  weekly={vista === "semana"}
                  festivo={obtenerFestivoColombia(iso(d))}
                  selected={selected}
                  drag={drag}
                  onSelect={setSelected}
                  onDragStart={(row, event) => {
                    const movimiento = {
                      kind: "move",
                      programacionId: Number(row.programacionId),
                      menuId: Number(row.menuId),
                      menuModalidadId: Number(row.menuModalidadId),
                      nombreMenu: row.nombreMenu,
                      modalidadId: Number(row.modalidadId),
                      fecha: row.fecha || iso(d),
                    };
                    event.dataTransfer.effectAllowed = "move";
                    event.dataTransfer.setData(
                      "application/json",
                      JSON.stringify(movimiento),
                    );
                    setDrag(movimiento);
                  }}
                  onDragEnd={() => setDrag(null)}
                  onDrop={(target, existing, event) => {
                    let arrastre = drag;
                    try {
                      const datos = event.dataTransfer.getData("application/json");
                      if (datos) arrastre = JSON.parse(datos);
                    } catch {
                      // Conserva el estado de React cuando el navegador no expone dataTransfer.
                    }
                    if (arrastre?.kind === "new")
                      setDialog({
                        t: "assign",
                        date: target,
                        current: existing,
                        menu: arrastre.menu,
                      });
                    if (
                      arrastre?.kind === "move" &&
                      arrastre.fecha !== target &&
                      Number.isInteger(arrastre.programacionId)
                    )
                      setDialog({
                        t: "move",
                        origin: arrastre,
                        target,
                        current: existing,
                      });
                    setDrag(null);
                  }}
                  onOpen={(row) =>
                    row
                      ? setDialog({ t: "detail", id: row.programacionId })
                      : setDialog({ t: "assign", date: iso(d), current: null })
                  }
                  onDiagnosis={(item, date) =>
                    setDialog({ t: "diagnosis", item, fecha: date })
                  }
                />
              ))}
            </div>
          </section>
        </div>
      </article>
      {dialog && (
        <Dialog
          d={dialog}
          menus={menus}
          program={idPrograma}
          mod={mod}
          nav={nav}
          close={() => {
            setDrag(null);
            setDialog(null);
          }}
          save={save}
          busy={busy}
          context={context}
        />
      )}
    </main>
  );
}

function MenuCard({ item, onDragStart, onDragEnd, onProgram, onDiagnosis }) {
  const [label, color] = state(
    item.estadoConfiguracion,
    item.disponibleProgramacion,
  );
  return (
    <article
      draggable={item.disponibleProgramacion}
      onDragStart={onDragStart}
      onDragEnd={onDragEnd}
      className={`rounded-xl border p-3 shadow-sm transition-shadow hover:shadow-md ${tone(item.menuModalidadId)} ${item.disponibleProgramacion ? "cursor-grab" : "opacity-80"}`}
    >
      <div className="flex justify-between gap-2">
        <h3 className="text-sm font-bold">{item.nombre}</h3>
        <button
          type="button"
          title="Ver diagnóstico"
          onClick={onDiagnosis}
          className="shrink-0 rounded-md p-1 hover:bg-white/70"
        >
          <FaCircleInfo />
        </button>
      </div>
      <p className="mt-2 text-xs">
        {item.cantidadPreparaciones} preparación
        {item.cantidadPreparaciones === 1 ? "" : "es"} ·{" "}
        {item.preparacionesConfirmadas || 0}/{item.cantidadPreparaciones}{" "}
        confirmadas
      </p>
      <span
        className={`mt-2 inline-flex rounded-full border px-2 py-0.5 text-xs font-semibold ${color}`}
      >
        {label}
      </span>
      <button
        type="button"
        disabled={!item.disponibleProgramacion}
        onClick={onProgram}
        className="mt-3 block text-xs font-bold underline underline-offset-2 disabled:no-underline"
      >
        Programar en fecha seleccionada
      </button>
    </article>
  );
}
function Cell({
  date,
  row: rows = [],
  program,
  month,
  weekly,
  festivo,
  selected,
  drag,
  onSelect,
  onDragStart,
  onDragEnd,
  onDrop,
  onOpen,
  onDiagnosis,
}) {
  const value = iso(date),
    valid = value >= program.fechaInicio && value <= program.fechaFin,
    out = !weekly && date.getMonth() !== month.getMonth(),
    visible = weekly ? rows : rows.slice(0, 4),
    extra = rows.length - visible.length,
    festivoVigente = Boolean(festivo) && valid;
  const act = () => {
    if (valid) {
      onSelect(value);
      onOpen(null);
    }
  };
  return (
    <div
      role="button"
      tabIndex={valid ? 0 : -1}
      onDragOver={(e) => valid && e.preventDefault()}
      onDrop={(event) => valid && onDrop(value, rows, event)}
      onClick={act}
      onKeyDown={(e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          act();
        }
      }}
      title={festivoVigente ? festivo.nombre : undefined}
      className={`relative min-h-0 overflow-hidden border-b border-r border-slate-100 p-1.5 text-left ${weekly ? "flex flex-col" : ""} ${out ? "bg-slate-50/70 text-slate-400" : festivoVigente ? "bg-red-50/70" : "bg-white"} ${valid ? "cursor-pointer hover:bg-blue-50/40" : "cursor-not-allowed bg-slate-100/80 text-slate-400"} ${selected === value ? `${festivoVigente ? "" : "bg-blue-50"} ring-2 ring-inset ring-blue-200` : ""}`}
    >
      <span className={`inline-flex h-5 min-w-5 items-center justify-center rounded-md px-1 text-xs font-bold ${festivoVigente ? "text-red-700" : ""}`}>
        {date.getDate()}
      </span>
      {festivoVigente && (
        <span className="mb-1 block truncate text-[10px] font-bold text-red-700" title={festivo.nombre}>
          {weekly ? festivo.nombre : "Festivo"}
        </span>
      )}
      <div className={`mt-1 space-y-1 ${weekly ? "min-h-0 flex-1 overflow-y-auto pr-0.5" : ""}`}>
        {visible.map((row) => (
          <article
            key={row.programacionId}
            draggable={valid}
            onDragStart={(e) => {
              e.stopPropagation();
              onSelect(value);
              onDragStart(row, e);
            }}
            onDragEnd={onDragEnd}
            onClick={(e) => {
              e.stopPropagation();
              onOpen(row);
            }}
            className={`flex ${weekly ? "min-h-8" : "h-7"} items-center gap-1 rounded-md border px-1.5 text-xs shadow-sm ${tone(row.menuModalidadId)}`}
          >
            <b
              title={row.nombreMenu}
              className="min-w-0 flex-1 truncate leading-none"
            >
              {row.nombreMenu}
            </b>
            <button
              type="button"
              title={`Ver detalle y diagnóstico de ${row.nombreMenu}`}
              aria-label={`Ver detalle y diagnóstico de ${row.nombreMenu}`}
              onClick={(e) => {
                e.stopPropagation();
                onDiagnosis(row, value);
              }}
              className="shrink-0 rounded p-0.5 hover:bg-white/70 focus:outline-none focus:ring-2 focus:ring-white"
            >
              <FaCircleInfo />
            </button>
          </article>
        ))}
      </div>
      {extra > 0 && (
        <span className="mt-1 block text-center text-[10px] font-bold text-blue-800">
          +{extra} menú{extra === 1 ? "" : "s"} adicional
          {extra === 1 ? "" : "es"}
        </span>
      )}
      {drag && valid && (
        <span className="sr-only">Suelta aquí para programar</span>
      )}
    </div>
  );
}

function Dialog({ d, menus, program, mod, nav, close, save, busy, context }) {
  const { programa: programaContexto } = useProgramaContext();
  const modalidadSeleccionada = (programaContexto?.modalidades || []).find(
    (x) => String(x.id) === String(mod),
  );
  const [data, setData] = useState(null);
  const [list, setList] = useState([]);
  const [menu, setMenu] = useState(d.menu?.menuModalidadId || "");
  const [reason, setReason] = useState("");
  const [error, setError] = useState("");
  const [confirmandoRetiro, setConfirmandoRetiro] = useState(false);
  useEffect(() => {
    const c = new AbortController();
    const req =
      d.t === "detail"
        ? detalleCalendario(
            { programaId: program, programacionId: d.id },
            c.signal,
          )
        : d.t === "history"
          ? historialCalendario(
              { programaId: program, modalidadId: mod, pagina: 1, limite: 50 },
              c.signal,
            )
          : d.t === "diagnosis"
            ? diagnosticoCalendario(
                {
                  programaId: program,
                  menuModalidadId: d.item.menuModalidadId,
                  fechaReferencia: d.fecha,
                },
                c.signal,
              )
            : null;
    if (req)
      req
        .then((x) =>
          d.t === "history" ? setList(x.data || []) : setData(x.data),
        )
        .catch((e) => !c.signal.aborted && setError(e));
    return () => c.abort();
  }, [d, mod, program]);
  const limpiarError = () => setError("");
  const action = async (req, msg) => {
    limpiarError();
    try {
      await save(req, msg);
    } catch (e) {
      setError(e);
    }
  };
  const selected = menus.find(
    (x) => String(x.menuModalidadId) === String(menu),
  );
  const title = {
    assign: d.current ? "Reemplazar menú" : "Programar menú",
    move: "Trasladar programación",
    detail: "Detalle de programación",
    diagnosis: "Diagnóstico del menú",
    history: "Historial de programación",
  }[d.t];
  const festivoDestino = obtenerFestivoColombia(
    d.t === "move" ? d.target : d.date,
  );
  const programacionId = Number(data?.programacionId ?? data?.id ?? d.id);
  const programacionValida =
    Number.isInteger(programacionId) && programacionId > 0;
  const confirmacionDirecta = d.t === "assign" && Boolean(d.menu);
  const duplicado =
    confirmacionDirecta &&
    (Array.isArray(d.current) ? d.current : []).some(
      (x) => Number(x.menuId) === Number(d.menu.menuId),
    );
  useEffect(() => {
    if (duplicado) {
      toast.error("Este menú ya está programado para la fecha seleccionada.");
      close();
    }
  }, [close, duplicado]);
  if (confirmacionDirecta) {
    if (duplicado) return null;
    const advertenciaNutricional = d.menu.requiereRevision;
    const [estadoNutricional, claseNutricional] = state(
      d.menu.estadoConfiguracion,
      d.menu.disponibleProgramacion,
    );
    const fechaProgramacion = parse(d.date);
    const diaSemana = new Intl.DateTimeFormat("es-CO", { weekday: "long" })
      .format(fechaProgramacion)
      .replace(/^./, (letra) => letra.toUpperCase());
    const nombreModalidad = modalidadSeleccionada
      ? `${modalidadSeleccionada.codigo} · ${modalidadSeleccionada.nombre}`
      : "Modalidad seleccionada";
    return (
      <div className="fixed inset-0 z-[160] flex items-center justify-center bg-slate-950/40 p-4">
        <section
          role="dialog"
          aria-modal="true"
          aria-labelledby="confirmar-programacion"
          className="max-h-[90vh] w-full max-w-[540px] overflow-y-auto rounded-2xl border border-slate-200 bg-white shadow-2xl"
        >
          <header className="flex items-center justify-between border-b border-slate-100 px-5 py-4 sm:px-6">
            <div className="flex items-center gap-3">
              <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800">
                <FaCalendarPlus className="text-lg" />
              </div>
              <div>
                <h2
                  id="confirmar-programacion"
                  className="text-lg font-bold text-slate-800"
                >
                  Confirmar programación
                </h2>
                <p className="text-sm text-slate-500">
                  Agregar menú al calendario alimentario.
                </p>
              </div>
            </div>
            <button
              type="button"
              onClick={close}
              aria-label="Cerrar"
              className="flex h-9 w-9 items-center justify-center rounded-lg text-xl text-slate-500 hover:bg-slate-100 focus:outline-none focus:ring-2 focus:ring-blue-200"
            >
              ×
            </button>
          </header>
          <div className="space-y-4 p-5 sm:p-6">
            <article
              className={`rounded-xl border p-4 ${tone(d.menu.menuModalidadId)}`}
            >
              <div className="flex items-start gap-3">
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-white/70">
                  <FaUtensils />
                </div>
                <div className="min-w-0 flex-1">
                  <h3 className="font-bold leading-snug">{d.menu.nombre}</h3>
                  <p className="mt-1 text-xs">
                    {d.menu.cantidadPreparaciones} preparación
                    {Number(d.menu.cantidadPreparaciones) === 1 ? "" : "es"} ·{" "}
                    {d.menu.preparacionesConfirmadas || 0}/
                    {d.menu.cantidadPreparaciones} confirmadas
                  </p>
                  <span
                    className={`mt-2 inline-flex rounded-full border px-2 py-0.5 text-xs font-semibold ${claseNutricional}`}
                  >
                    {estadoNutricional}
                  </span>
                </div>
              </div>
            </article>
            <div className="grid gap-3 sm:grid-cols-2">
              <article className="rounded-xl border border-slate-200 bg-slate-50 p-4">
                <FaCalendarDays className="text-blue-800" />
                <p className="mt-2 text-xs font-semibold uppercase tracking-wide text-slate-500">
                  Fecha de programación
                </p>
                <p className="mt-1 font-bold text-slate-800">{fm(d.date)}</p>
                <p className="text-sm text-slate-500">{diaSemana}</p>
              </article>
              <article className="rounded-xl border border-slate-200 bg-slate-50 p-4">
                <FaLayerGroup className="text-blue-800" />
                <p className="mt-2 text-xs font-semibold uppercase tracking-wide text-slate-500">
                  Modalidad alimentaria
                </p>
                <p className="mt-1 font-bold text-slate-800">
                  {nombreModalidad}
                </p>
              </article>
            </div>
            <p className="flex gap-2 rounded-xl border border-blue-100 bg-blue-50 p-3 text-sm text-blue-900">
              <FaCircleInfo className="mt-0.5 shrink-0" />
              <span>
                Los demás menús programados para esta fecha se conservarán.
              </span>
            </p>
            {advertenciaNutricional && (
              <p className="flex gap-2 rounded-xl border border-amber-200 bg-amber-50 p-3 text-sm text-amber-800">
                <FaCircleInfo className="mt-0.5 shrink-0" />
                <span>
                  Este menú requiere revisión nutricional antes de su ejecución.
                </span>
              </p>
            )}
            <ModalError error={error} />
            <AdvertenciaFestivo festivo={festivoDestino} />
            <Footer close={close}>
              <Btn
                primary
                disabled={busy}
                onClick={() =>
                  action(
                    () =>
                      guardarCalendario({
                        programaId: Number(program),
                        modalidadId: Number(mod),
                        menuModalidadId: Number(d.menu.menuModalidadId),
                        fecha: d.date,
                        operacion: "AGREGAR",
                      }),
                    "Programación guardada correctamente.",
                  )
                }
              >
                {busy ? (
                  "Guardando…"
                ) : (
                  <>
                    <FaCheck />
                    {festivoDestino ? "Programar en festivo" : "Confirmar programación"}
                  </>
                )}
              </Btn>
            </Footer>
          </div>
        </section>
      </div>
    );
  }
  return (
    <div className="fixed inset-0 z-[160] flex items-center justify-center bg-slate-950/40 p-4">
      <section
        role="dialog"
        aria-modal="true"
        className="max-h-[90vh] w-full max-w-2xl overflow-y-auto rounded-2xl border border-slate-200 bg-white shadow-2xl"
      >
        <header className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
          <h2 className="text-lg font-bold text-slate-800">{title}</h2>
          <button
            type="button"
            onClick={close}
            className="flex h-9 w-9 items-center justify-center rounded-lg text-xl text-slate-500 hover:bg-slate-100"
          >
            ×
          </button>
        </header>
        <div className="p-5">
          <ModalError error={error} />
          {(d.t === "assign" || d.t === "move") && (
            <AdvertenciaFestivo festivo={festivoDestino} />
          )}
          {d.t === "assign" && (
            <>
              <p className="text-sm text-slate-600">
                Fecha seleccionada: <b>{fm(d.date)}</b>
              </p>
              {d.current && (
                <p className="mt-3 rounded-xl border border-amber-200 bg-amber-50 p-3 text-sm text-amber-800">
                  Se reemplazará <b>{d.current.nombreMenu}</b>. Indica el
                  motivo.
                </p>
              )}
              <label className="mt-4 block text-sm font-semibold text-slate-700">
                Menú disponible
                <select
                  value={menu}
                  onChange={(e) => {
                    limpiarError();
                    setMenu(e.target.value);
                  }}
                  className="mt-1 h-11 w-full rounded-xl border border-slate-300 bg-white px-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
                >
                  <option value="">Selecciona un menú</option>
                  {menus
                    .filter((x) => x.disponibleProgramacion)
                    .map((x) => (
                      <option value={x.menuModalidadId} key={x.menuModalidadId}>
                        {x.nombre}
                      </option>
                    ))}
                </select>
              </label>
              {selected && (
                <p className="mt-2 text-xs text-slate-500">
                  {selected.cantidadPreparaciones} preparaciones ·{" "}
                  {selected.preparacionesConfirmadas || 0} confirmadas.
                </p>
              )}
              {d.current && (
                <Field
                  label="Motivo"
                  value={reason}
                  set={(valor) => {
                    limpiarError();
                    setReason(valor);
                  }}
                  placeholder="Describe el motivo del reemplazo"
                />
              )}
              <Footer close={close}>
                <Btn
                  primary
                  disabled={!menu || (d.current && !reason.trim()) || busy}
                  onClick={() =>
                    action(
                      () =>
                        guardarCalendario({
                          programaId: Number(program),
                          modalidadId: Number(mod),
                          menuModalidadId: Number(menu),
                          fecha: d.date,
                          programacionIdEsperada:
                            d.current?.programacionId || null,
                          motivo: reason,
                        }),
                      "Programación actualizada.",
                    )
                  }
                >
                  {busy ? "Guardando…" : festivoDestino ? "Programar en festivo" : "Confirmar programación"}
                </Btn>
              </Footer>
            </>
          )}
          {d.t === "move" && (
            <>
              <p className="rounded-xl border border-blue-100 bg-blue-50 p-3 text-sm text-blue-900">
                <b>{d.origin.nombreMenu}</b>
                <br />
                {fm(d.origin.fecha)} → {fm(d.target)}
                <br />
                <span className="text-xs">
                  {modalidadSeleccionada
                    ? `${modalidadSeleccionada.codigo} · ${modalidadSeleccionada.nombre}`
                    : "Modalidad alimentaria"}
                </span>
              </p>
              <Field
                label="Motivo del traslado"
                value={reason}
                set={(valor) => {
                  limpiarError();
                  setReason(valor);
                }}
                placeholder="Describe el motivo obligatorio"
              />
              <Footer close={close}>
                <Btn
                  primary
                  disabled={!reason.trim() || busy}
                  onClick={() =>
                    action(
                      () =>
                        moverCalendario({
                          programaId: Number(program),
                          programacionId: d.origin.programacionId,
                          fechaDestino: d.target,
                          motivo: reason.trim(),
                        }),
                      "Programación trasladada.",
                    )
                  }
                >
                  {busy ? "Trasladando…" : festivoDestino ? "Trasladar a festivo" : "Trasladar"}
                </Btn>
              </Footer>
            </>
          )}
          {d.t === "detail" &&
            (!data ? (
              <Loading />
            ) : confirmandoRetiro ? (
              <>
                <article
                  className={`rounded-xl border p-4 ${tone(data.menuModalidadId)}`}
                >
                  <b>{data.nombreMenu}</b>
                  <p className="mt-1 text-sm">
                    Programado para {fm(data.fecha)}
                  </p>
                  <p className="mt-2 text-xs">
                    {modalidadSeleccionada
                      ? `${modalidadSeleccionada.codigo} · ${modalidadSeleccionada.nombre}`
                      : "Modalidad alimentaria"}
                  </p>
                </article>
                <p className="mt-4 flex gap-2 rounded-xl border border-blue-100 bg-blue-50 p-3 text-sm text-blue-900">
                  <FaCircleInfo className="mt-0.5 shrink-0" />
                  Los demás menús programados para esta fecha permanecerán
                  intactos.
                </p>
                <Field
                  label="Motivo para retirar"
                  value={reason}
                  set={(valor) => {
                    limpiarError();
                    setReason(valor);
                  }}
                  placeholder="Indica el motivo obligatorio del retiro"
                />
                <Footer
                  close={() => {
                    setError("");
                    setConfirmandoRetiro(false);
                  }}
                >
                  <Btn
                    danger
                    disabled={!reason.trim() || busy || !programacionValida}
                    onClick={() => {
                      setError("");
                      if (!programacionValida) {
                        setError(
                          "La programación seleccionada no es válida. Actualiza el calendario e inténtalo nuevamente.",
                        );
                        return;
                      }
                      action(
                        () =>
                          retirarCalendario({
                            programaId: Number(program),
                            programacionId,
                            motivo: reason.trim(),
                          }),
                        "Programación retirada.",
                      );
                    }}
                  >
                    <FaTrash />
                    {busy ? "Retirando…" : "Confirmar retiro"}
                  </Btn>
                </Footer>
              </>
            ) : (
              <>
                <div
                  className={`rounded-xl border p-4 ${tone(data.menuModalidadId)}`}
                >
                  <b>{data.nombreMenu}</b>
                  <p className="mt-1 text-sm">
                    Programado para {fm(data.fecha)}
                  </p>
                  <p className="mt-2 text-xs">
                    {data.preparaciones || 0} preparaciones ·{" "}
                    {data.preparacionesConfirmadas || 0} confirmadas
                  </p>
                  <span
                    className={`mt-3 inline-flex rounded-full border px-2 py-0.5 text-xs font-semibold ${state(data.estadoConfiguracion, data.disponibleProgramacion)[1]}`}
                  >
                    {
                      state(
                        data.estadoConfiguracion,
                        data.disponibleProgramacion,
                      )[0]
                    }
                  </span>
                </div>
                <Btn
                  onClick={() =>
                    nav(
                      `/planeacion/programas/${program}/menus/${data.menuId}/preparaciones`,
                      {
                        state: context(
                          { tipo: "detalle", programacionId: d.id },
                          data.fecha,
                        ),
                      },
                    )
                  }
                  className="mt-4"
                >
                  {data.requiereRevision
                    ? "Corregir configuración"
                    : "Ver configuración"}
                </Btn>
                <Footer close={close}>
                  <Btn
                    danger
                    disabled={busy || !programacionValida}
                    onClick={() => {
                      setError("");
                      setConfirmandoRetiro(true);
                    }}
                  >
                    <FaTrash />
                    Retirar programación
                  </Btn>
                </Footer>
              </>
            ))}
          {d.t === "diagnosis" &&
            (!data ? (
              <Loading />
            ) : (
              <>
                <div className="rounded-xl border border-blue-100 bg-blue-50 p-4 text-sm text-blue-900">
                  <b>{data.nombreMenu}</b>
                  <p className="mt-1">
                    {data.preparacionesConfirmadas}/{data.preparacionesTotal}{" "}
                    preparaciones confirmadas.
                  </p>
                  <p className="mt-1 text-xs">
                    Fecha evaluada: {fm(data.fechaReferencia)}
                  </p>
                </div>
                {data.causasGenerales?.map((x, i) => (
                  <Cause
                    key={`${x.codigo}-${i}`}
                    cause={x}
                    menuId={data.menuId}
                    nav={nav}
                    program={program}
                    context={() =>
                      context(
                        { tipo: "diagnostico", menuModalidadId: data.menuModalidadId, fecha: d.fecha },
                        d.fecha,
                      )
                    }
                  />
                ))}
                {data.preparaciones.map((x) => (
                  <article
                    className="mt-3 rounded-xl border border-slate-200 p-4"
                    key={x.menuPreparacionId}
                  >
                    <div className="flex justify-between gap-3">
                      <b>{x.nombre}</b>
                      <span
                        className={`h-fit rounded-full border px-2 py-0.5 text-xs font-semibold ${state(x.estadoFuncional)[1]}`}
                      >
                        {state(x.estadoFuncional)[0]}
                      </span>
                    </div>
                    {!x.causas.length ? (
                      <p className="mt-2 text-sm text-emerald-700">
                        Configuración confirmada.
                      </p>
                    ) : (
                      x.causas.map((c, i) => (
                        <Cause
                          key={`${c.codigo}-${i}`}
                          cause={c}
                          menuId={data.menuId}
                          nav={nav}
                          program={program}
                          context={() =>
                            context(
                              { tipo: "diagnostico", menuModalidadId: data.menuModalidadId, fecha: d.fecha },
                              d.fecha,
                            )
                          }
                        />
                      ))
                    )}
                  </article>
                ))}
              </>
            ))}
          {d.t === "history" &&
            (!list.length ? (
              <Loading text="No hay movimientos para la modalidad seleccionada." />
            ) : (
              <div className="overflow-hidden rounded-xl border border-slate-200 divide-y divide-slate-100">
                {list.map((x) => (
                  <div className="p-4 text-sm" key={x.id}>
                    <div className="flex justify-between gap-2">
                      <b>{x.nombreMenu}</b>
                      <span
                        className={`rounded-full border px-2 py-0.5 text-xs font-semibold ${Number(x.estado) ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-slate-200 bg-slate-50 text-slate-600"}`}
                      >
                        {Number(x.estado) ? "Vigente" : "Retirado"}
                      </span>
                    </div>
                    <p className="mt-1 text-slate-500">
                      {fm(x.fecha)}
                      {x.motivoRetiro ? ` · ${x.motivoRetiro}` : ""}
                    </p>
                  </div>
                ))}
              </div>
            ))}
        </div>
      </section>
    </div>
  );
}
function AdvertenciaFestivo({ festivo }) {
  if (!festivo) return null;
  return (
    <section className="mb-4 rounded-xl border border-amber-200 bg-amber-50 p-3 text-sm text-amber-900">
      <p className="font-bold">Programación en día festivo.</p>
      <p className="mt-1">
        La fecha seleccionada corresponde al festivo de {festivo.nombre}. ¿Deseas continuar con la programación?
      </p>
    </section>
  );
}
function ModalError({ error }) {
  if (!error) return null;
  const mensaje = typeof error === "string" ? error : error.message;
  const duplicado = typeof error === "object" && error.tipoError === "menu_duplicado";
  return (
    <div
      role="alert"
      className={`mb-4 flex gap-2 rounded-xl border p-3 text-sm ${duplicado ? "border-amber-200 bg-amber-50 text-amber-900" : "border-red-200 bg-red-50 text-red-700"}`}
    >
      <FaTriangleExclamation className="mt-0.5 shrink-0" />
      <div>
        <p>{mensaje}</p>
        {duplicado && (
          <p className="mt-1 text-xs text-amber-800">
            Selecciona otra fecha o traslada un menú diferente.
          </p>
        )}
      </div>
    </div>
  );
}
function Field({ label, value, set, placeholder }) {
  return (
    <label className="mt-4 block text-sm font-semibold text-slate-700">
      {label}
      <textarea
        value={value}
        onChange={(e) => set(e.target.value)}
        placeholder={placeholder}
        className="mt-1 min-h-24 w-full rounded-xl border border-slate-300 p-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
      />
    </label>
  );
}
function Footer({ close, children }) {
  return (
    <footer className="mt-5 flex flex-wrap justify-end gap-2 border-t border-slate-100 pt-4">
      <Btn onClick={close}>Cancelar</Btn>
      {children}
    </footer>
  );
}
function Cause({ cause, menuId, nav, program, context }) {
  return (
    <div className="mt-3 rounded-lg bg-slate-50 p-3 text-sm text-slate-700">
      <p>{cause.mensaje}</p>
      <button
        type="button"
        onClick={() =>
          nav(
            `/planeacion/programas/${program}/menus/${menuId}/preparaciones`,
            { state: context() },
          )
        }
        className="mt-2 inline-flex items-center gap-1 font-bold text-blue-800 hover:underline"
      >
        <FaCircleInfo />
        Resolver
      </button>
    </div>
  );
}
function Loading({ text = "Consultando información…" }) {
  return (
    <p className="rounded-xl bg-slate-50 p-5 text-center text-sm text-slate-500">
      {text}
    </p>
  );
}
