import { useCallback, useEffect, useState } from "react";
import {
  FaBuilding,
  FaCheck,
  FaSchool,
  FaEye,
  FaFilter,
  FaMagnifyingGlass,
  FaPencil,
  FaPlus,
  FaPowerOff,
  FaRightLeft,
  FaXmark,
} from "react-icons/fa6";
import { toast } from "react-toastify";
import ImportarSedesExcel from "./ImportarSedesExcel";
import {
  actualizarSede,
  cambiarEstadoSede,
  cambiarInstitucionSede,
  catalogoSedes,
  crearSede,
  detalleSede,
  historialSede,
  listarSedes,
} from "../services/sedesEducativasService";
const blank = {
  nombre: "",
  codigoDane: "",
  codigoInterface: "",
  departamentoId: "",
  municipioId: "",
  tipoZona: "",
  direccion: "",
  telefono: "",
  contacto: "",
  observaciones: "",
  estado: 1,
  institucionId: "",
  fechaInicio: new Date().toISOString().slice(0, 10),
};
const Campo = ({ children }) => (
  <label className="block text-sm font-bold text-slate-700">{children}</label>
);
const F = (v) =>
  v
    ? new Intl.DateTimeFormat("es-CO", { dateStyle: "medium" }).format(
        new Date(`${v}T00:00:00`),
      )
    : "-";
export default function SedesEducativas() {
  const [items, setItems] = useState([]),
    [total, setTotal] = useState(0),
    [pg, setPg] = useState(1),
    [pages, setPages] = useState(1),
    [load, setLoad] = useState(true),
    [modal, setModal] = useState(null),
    [form, setForm] = useState(blank),
    [detail, setDetail] = useState(null),
    [history, setHistory] = useState([]),
    [save, setSave] = useState(false),
    [importandoExcel, setImportandoExcel] = useState(false),
    [filters, setFilters] = useState({
      q: "",
      departamentoId: "",
      municipioId: "",
      institucionId: "",
      tipoZona: "",
      estado: "",
    });
  const [draft, setDraft] = useState(filters);
  const cargar = useCallback(
    async (signal) => {
      setLoad(true);
      try {
        const r = await listarSedes(
          { ...filters, pagina: pg, limite: 50 },
          signal,
        );
        setItems(r.data || []);
        setTotal(+r.total || 0);
        setPages(+r.totalPaginas || 1);
      } catch (e) {
        if (e.name !== "AbortError") toast.error(e.message);
      } finally {
        if (!signal?.aborted) setLoad(false);
      }
    },
    [filters, pg],
  );
  useEffect(() => {
    const c = new AbortController();
    cargar(c.signal);
    return () => c.abort();
  }, [cargar]);
  const guardar = async (e) => {
    e.preventDefault();
    if (save) return;
    if (
      !form.nombre.trim() ||
      !form.departamentoId ||
      !form.municipioId ||
      !form.tipoZona ||
      (!form.id && !form.institucionId)
    )
      return toast.warning("Completa los campos obligatorios");
    setSave(true);
    try {
      const r = form.id
        ? await actualizarSede({ ...form, idSede: form.id })
        : await crearSede(form);
      toast.success(r.mensaje);
      setModal(null);
      cargar();
    } catch (x) {
      toast.error(x.message);
    } finally {
      setSave(false);
    }
  };
  const ver = async (id) => {
    setModal("detalle");
    setDetail(null);
    setHistory([]);
    try {
      const [d, h] = await Promise.all([detalleSede(id), historialSede(id)]);
      setDetail(d.data);
      setHistory(h.data || []);
    } catch (e) {
      toast.error(e.message);
      setModal(null);
    }
  };
  const editar = async (id) => {
    try {
      const respuesta = await detalleSede(id);
      const sede = respuesta.data || {};
      setForm({
        ...sede,
        codigoDane: sede.codigoDane || "",
        codigoInterface: sede.codigoInterface || "",
        institucionId: "",
      });
      setModal("form");
    } catch (error) {
      toast.error(error.message);
    }
  };
  return (
    <div className="w-full p-4 sm:p-6 lg:p-8">
      <article className="min-h-[calc(100vh-4rem)] rounded-2xl bg-white p-5 shadow-lg sm:p-6">
        <header className="flex flex-col gap-4 border-b border-slate-100 pb-5 lg:flex-row lg:items-center lg:justify-between">
          <div className="flex items-center gap-3">
            <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800">
              <FaSchool className="text-lg" />
            </span>
            <div>
              <h1 className="text-xl font-bold text-slate-800">
                Sedes educativas
              </h1>
              <p className="text-sm text-slate-500">
                Administra las sedes y sus vinculaciones con instituciones.
              </p>
            </div>
          </div>
          <div className="flex flex-wrap gap-2"><button type="button" onClick={() => setImportandoExcel(true)} className="inline-flex items-center justify-center gap-2 rounded-lg border border-blue-200 bg-blue-50 px-4 py-2 text-sm font-semibold text-blue-800 hover:bg-blue-100">Importar Excel</button><button
            onClick={() => {
              setForm(blank);
              setModal("form");
            }}
            className="inline-flex items-center justify-center gap-2 rounded-lg bg-blue-800 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-900"
          >
            <FaPlus />
            Nueva sede
          </button></div>
        </header>
        <section className="mt-5 rounded-2xl border border-slate-200 bg-slate-50 p-4">
          <div className="flex gap-3">
            <label className="relative flex-1">
              <span className="mb-1 block text-sm font-semibold">Buscar</span>
              <FaMagnifyingGlass className="absolute bottom-3 left-3 text-slate-400" />
              <input
                value={filters.q}
                onChange={(e) => {
                  setPg(1);
                  setFilters({ ...filters, q: e.target.value });
                }}
                placeholder="Sede, institución o código..."
                className="h-11 w-full rounded-xl border border-slate-300 pl-10"
              />
            </label>
            <button
              onClick={() => {
                setDraft(filters);
                setModal("filters");
              }}
              className="mt-6 h-11 rounded-xl border border-slate-300 bg-white px-4 font-semibold"
            >
              <FaFilter className="mr-2 inline" />
              Filtros
            </button>
          </div>
        </section>
        <section className="mt-6 overflow-hidden rounded-2xl border border-slate-200">
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm">
              <thead className="bg-slate-100 text-left text-slate-600">
                <tr>
                  {[
                    "Sede",
                    "Municipio",
                    "Institución principal",
                    "Zona",
                    "Estado",
                    "Acciones",
                  ].map((x) => (
                    <th
                      key={x}
                      className={`px-5 py-4 ${["Zona", "Estado", "Acciones"].includes(x) ? "text-center" : ""} ${x === "Acciones" ? "w-[410px] whitespace-nowrap" : ""}`}
                    >
                      {x}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {load ? (
                  <tr>
                    <td colSpan="6" className="p-12 text-center">
                      Cargando sedes...
                    </td>
                  </tr>
                ) : !items.length ? (
                  <tr>
                    <td colSpan="6" className="p-12 text-center text-slate-500">
                      No hay sedes registradas.
                    </td>
                  </tr>
                ) : (
                  items.map((s) => (
                    <tr key={s.id} className="hover:bg-blue-50/40">
                      <td className="px-5 py-4">
                        <p className="font-bold">{s.nombre}</p>
                      </td>
                      <td className="px-5 py-4">
                        {s.municipio}
                        <small className="block text-slate-500">
                          {s.departamento}
                        </small>
                      </td>
                      <td className="px-5 py-4">
                        {s.institucion || "Sin vinculación"}
                        <small className="block text-slate-500">
                          {s.institucionCodigoDane || "Sin código DANE"}
                        </small>
                      </td>
                      <td className="px-5 py-4 text-center">
                        <span className="rounded-full border border-blue-100 bg-blue-50 px-3 py-1 text-xs font-bold text-blue-700">
                          {s.tipoZona}
                        </span>
                      </td>
                      <td className="px-5 py-4 text-center">
                        <span
                          className={`rounded-full border px-3 py-1 text-xs font-bold ${s.estado ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-red-200 bg-red-50 text-red-700"}`}
                        >
                          {s.estado ? "Activa" : "Inactiva"}
                        </span>
                      </td>
                      <td className="px-5 py-4">
                        <div className="flex justify-center gap-2">
                          <button
                            onClick={() => ver(s.id)}
                            className="inline-flex items-center gap-2 rounded-lg bg-blue-50 px-3 py-2 text-xs font-semibold text-blue-700 hover:bg-blue-100"
                            title="Ver"
                          >
                            <FaEye />
                            Ver
                          </button>
                          <button
                            onClick={() => editar(s.id)}
                            className="inline-flex items-center gap-2 rounded-lg bg-amber-50 px-3 py-2 text-xs font-semibold text-amber-700 hover:bg-amber-100"
                            title="Editar"
                          >
                            <FaPencil />
                            Editar
                          </button>
                          <button
                            onClick={() => {
                              setForm({
                                ...s,
                                institucionId: "",
                                fechaInicio: new Date()
                                  .toISOString()
                                  .slice(0, 10),
                                motivoCambio: "",
                              });
                              setModal("change");
                            }}
                            className="inline-flex items-center gap-2 rounded-lg bg-indigo-50 px-3 py-2 text-xs font-semibold text-indigo-700 hover:bg-indigo-100"
                            title="Cambiar institución"
                          >
                            <FaRightLeft />
                            Cambiar
                          </button>
                          <button
                            onClick={() => setModal({ state: s })}
                            className={`inline-flex items-center gap-2 rounded-lg px-3 py-2 text-xs font-semibold ${s.estado ? "bg-red-50 text-red-700 hover:bg-red-100" : "bg-emerald-50 text-emerald-700 hover:bg-emerald-100"}`}
                          >
                            <FaPowerOff />
                            {s.estado ? "Inactivar" : "Activar"}
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
          <footer className="flex justify-between border-t border-slate-200 p-3 text-sm text-slate-600">
            <span>{total} registro(s)</span>
            <span>
              <button
                disabled={pg === 1}
                onClick={() => setPg(pg - 1)}
                className="mr-3 disabled:opacity-40"
              >
                Anterior
              </button>
              Página {pg} de {pages}
              <button
                disabled={pg === pages}
                onClick={() => setPg(pg + 1)}
                className="ml-3 disabled:opacity-40"
              >
                Siguiente
              </button>
            </span>
          </footer>
        </section>
      </article>
      {modal === "form" && (
        <Form
          data={form}
          setData={setForm}
          save={save}
          edit={!!form.id}
          close={() => !save && setModal(null)}
          submit={guardar}
        />
      )}{" "}
      {modal === "filters" && (
        <Filters
          value={draft}
          setValue={setDraft}
          close={() => setModal(null)}
          apply={() => {
            setPg(1);
            setFilters(draft);
            setModal(null);
          }}
        />
      )}
      {importandoExcel && <ImportarSedesExcel onClose={() => setImportandoExcel(false)} onImported={cargar} />}
      {modal === "detalle" && (
        <Dialog title="Detalle de la sede" close={() => setModal(null)}>
          {detail ? (
            <>
              <div className="grid gap-3 sm:grid-cols-2">
                {[
                  ["Nombre", detail.nombre],
                  ["Código DANE de la sede", detail.codigoDane || "No registrado"],
                  ["Código Interface", detail.codigoInterface || "No registrado"],
                  ["Estado", detail.estado ? "Activa" : "Inactiva"],
                  ["Zona", detail.tipoZona],
                  ["Ubicación", `${detail.municipio}, ${detail.departamento}`],
                  ["Institución", detail.institucion || "-"],
                  [
                    "Código DANE institucional",
                    detail.institucionCodigoDane || "Sin registrar",
                  ],
                  ["Inicio de vínculo", F(detail.fechaInicio)],
                  ["Dirección", detail.direccion || "-"],
                ].map(([a, b]) => (
                  <div key={a}>
                    <p className="text-xs font-bold uppercase text-slate-400">
                      {a}
                    </p>
                    <p>{b}</p>
                  </div>
                ))}
              </div>
              <h3 className="mt-6 border-t border-slate-200 pt-4 font-bold text-slate-800">
                Historial de instituciones
              </h3>
              {history.map((h) => (
                <p
                  key={h.id}
                  className="mt-2 rounded-lg bg-slate-50 p-3 text-sm"
                >
                  <b>{h.institucion}</b> · {F(h.fechaInicio)} — {F(h.fechaFin)}
                  {h.motivoCambio ? ` · ${h.motivoCambio}` : ""}
                </p>
              ))}
            </>
          ) : (
            "Cargando..."
          )}
        </Dialog>
      )}
      {modal === "change" && (
        <Change
          data={form}
          setData={setForm}
          save={save}
          close={() => setModal(null)}
          done={async () => {
            setSave(true);
            try {
              const r = await cambiarInstitucionSede({
                idSede: form.id,
                institucionId: form.institucionId,
                fechaInicio: form.fechaInicio,
                motivoCambio: form.motivoCambio,
              });
              toast.success(r.mensaje);
              setModal(null);
              cargar();
            } catch (e) {
              toast.error(e.message);
            } finally {
              setSave(false);
            }
          }}
        />
      )}{" "}
      {modal?.state && (
        <Dialog title="Cambiar estado" close={() => setModal(null)}>
          <p>¿Confirma cambiar el estado de esta sede?</p>
          <button
            disabled={save}
            onClick={async () => {
              setSave(true);
              try {
                const r = await cambiarEstadoSede(
                  modal.state.id,
                  modal.state.estado ? 0 : 1,
                );
                toast.success(r.mensaje);
                setModal(null);
                cargar();
              } catch (e) {
                toast.error(e.message);
              } finally {
                setSave(false);
              }
            }}
            className="mt-4 inline-flex items-center gap-2 rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white hover:bg-blue-900 disabled:opacity-50"
          >
            Confirmar
          </button>
        </Dialog>
      )}
    </div>
  );
}
function Dialog({ title, close, children }) {
  return (
    <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/40 p-4">
      <section
        role="dialog"
        aria-modal="true"
        className="max-h-[92vh] w-full max-w-5xl overflow-y-auto rounded-2xl bg-white shadow-2xl"
      >
        <header className="flex items-center justify-between bg-[#2446bf] px-5 py-3 text-white">
          <h2 className="text-lg font-black">{title}</h2>
          <button
            type="button"
            onClick={close}
            className="rounded-lg p-2 hover:bg-white/15"
          >
            <FaXmark />
          </button>
        </header>
        <div className="px-5 py-4">{children}</div>
      </section>
    </div>
  );
}
function Form({ data, setData, save, edit, close, submit }) {
  const [deps, setDeps] = useState([]),
    [muns, setMuns] = useState([]),
    [inst, setInst] = useState([]);
  useEffect(() => {
    catalogoSedes("departamentos").then((r) => setDeps(r.data || []));
    catalogoSedes("instituciones").then((r) => setInst(r.data || []));
    if (data.departamentoId)
      catalogoSedes("municipios", { departamentoId: data.departamentoId }).then(
        (r) => setMuns(r.data || []),
      );
  }, [data.departamentoId]);
  const a = (k, v) => setData({ ...data, [k]: v });
  const field =
    "mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100";
  const municipio = muns.find((x) => String(x.id) === String(data.municipioId));
  const departamento = deps.find(
    (x) => String(x.id) === String(data.departamentoId),
  );
  const institucion = inst.find(
    (x) => String(x.id) === String(data.institucionId),
  );
  return (
    <Dialog title={edit ? "Editar sede" : "Nueva sede"} close={close}>
      <form
        onSubmit={submit}
        className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_338px]"
      >
        <div className="space-y-3">
          <section>
            <p className="mb-2 text-[11px] font-bold uppercase tracking-wide text-slate-400">
              Información general
            </p>
            <div className="space-y-3">
              <Campo>
                Nombre de la sede *
                <input
                  required
                  value={data.nombre}
                  onChange={(e) => a("nombre", e.target.value)}
                  className={field}
                />
              </Campo>
              <div className="grid gap-3 sm:grid-cols-2">
                <Campo>
                  Código DANE
                  <input
                    maxLength="50"
                    value={data.codigoDane || ""}
                    onChange={(e) => a("codigoDane", e.target.value)}
                    className={field}
                  />
                </Campo>
                <Campo>
                  Código Interface
                  <input
                    maxLength="50"
                    value={data.codigoInterface || ""}
                    onChange={(e) => a("codigoInterface", e.target.value)}
                    className={field}
                  />
                </Campo>
              </div>
              <div className="grid gap-3 sm:grid-cols-2">
                <Campo>
                  Tipo de zona *
                  <select
                    required
                    value={data.tipoZona}
                    onChange={(e) => a("tipoZona", e.target.value)}
                    className={field}
                  >
                    <option value="">Selecciona una opción</option>
                    <option>RURAL</option>
                    <option>URBANO</option>
                  </select>
                </Campo>
                <Campo>
                  Estado
                  <select
                    value={data.estado}
                    onChange={(e) => a("estado", +e.target.value)}
                    className={field}
                  >
                    <option value="1">Activa</option>
                    <option value="0">Inactiva</option>
                  </select>
                </Campo>
              </div>
            </div>
          </section>
          <section>
            <p className="mb-2 text-[11px] font-bold uppercase tracking-wide text-slate-400">
              Ubicación geográfica
            </p>
            <div className="space-y-3">
              <div className="grid gap-3 sm:grid-cols-2">
                <Campo>
                  Departamento *
                  <select
                    required
                    value={data.departamentoId}
                    onChange={(e) =>
                      setData({
                        ...data,
                        departamentoId: e.target.value,
                        municipioId: "",
                      })
                    }
                    className={field}
                  >
                    <option value="">Selecciona un departamento</option>
                    {deps.map((x) => (
                      <option value={x.id} key={x.id}>
                        {x.nombre}
                      </option>
                    ))}
                  </select>
                </Campo>
                <Campo>
                  Municipio *
                  <select
                    required
                    disabled={!data.departamentoId}
                    value={data.municipioId}
                    onChange={(e) => a("municipioId", e.target.value)}
                    className={field}
                  >
                    <option value="">Selecciona un municipio</option>
                    {muns.map((x) => (
                      <option value={x.id} key={x.id}>
                        {x.nombre}
                      </option>
                    ))}
                  </select>
                </Campo>
              </div>
              <div className="grid gap-3 sm:grid-cols-2">
                <Campo>
                  Dirección
                  <input
                    value={data.direccion || ""}
                    onChange={(e) => a("direccion", e.target.value)}
                    className={field}
                  />
                </Campo>
                {!edit && (
                  <Campo>
                    Fecha de vinculación *
                    <input
                      required
                      type="date"
                      value={data.fechaInicio}
                      onChange={(e) => a("fechaInicio", e.target.value)}
                      className={field}
                    />
                  </Campo>
                )}
              </div>
            </div>
          </section>
          {!edit && (
            <section>
              <p className="mb-2 text-[11px] font-bold uppercase tracking-wide text-slate-400">
                Vinculación institucional
              </p>
              <div>
                <Campo>
                  Institución principal *
                  <select
                    required
                    value={data.institucionId}
                    onChange={(e) => a("institucionId", e.target.value)}
                    className={field}
                  >
                    <option value="">Selecciona una institución</option>
                    {inst.map((x) => (
                      <option key={x.id} value={x.id}>
                        {x.nombre}
                        {x.codigoDane ? ` (${x.codigoDane})` : ""}
                      </option>
                    ))}
                  </select>
                </Campo>
              </div>
            </section>
          )}
          <section>
            <p className="mb-2 text-[11px] font-bold uppercase tracking-wide text-slate-400">
              Información de contacto
            </p>
            <div className="space-y-3">
              <div className="grid gap-3 sm:grid-cols-2">
                <Campo>
                  Teléfono
                  <input
                    value={data.telefono || ""}
                    onChange={(e) => a("telefono", e.target.value)}
                    className={field}
                  />
                </Campo>
                <Campo>
                  Contacto
                  <input
                    value={data.contacto || ""}
                    onChange={(e) => a("contacto", e.target.value)}
                    className={field}
                  />
                </Campo>
              </div>
              <Campo>
                Observaciones
                <textarea
                  rows="2"
                  value={data.observaciones || ""}
                  onChange={(e) => a("observaciones", e.target.value)}
                  className="mt-1 w-full rounded-xl border border-slate-300 p-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
                />
              </Campo>
            </div>
          </section>
        </div>
        <aside className="h-fit rounded-2xl bg-[#2446bf] p-4 shadow-xl">
          <p className="text-xs font-black uppercase tracking-wide text-white">
            Vista previa
          </p>
          <div className="mt-4 rounded-xl bg-white p-4">
            <p className="font-bold text-slate-800">
              {data.nombre || "Nombre de la sede"}
            </p>
              {(data.codigoDane || data.codigoInterface) && (
                <div className="mt-2 space-y-1 text-xs text-slate-500">
                  {data.codigoDane && <p>Código DANE: {data.codigoDane}</p>}
                  {data.codigoInterface && (
                    <p>Código Interface: {data.codigoInterface}</p>
                  )}
                </div>
              )}
            <dl className="mt-4 space-y-3 text-sm">
              <div>
                <dt className="text-xs font-bold text-slate-400">Ubicación</dt>
                <dd className="mt-1 text-slate-700">
                  {municipio?.nombre || "Municipio pendiente"}
                  {departamento ? `, ${departamento.nombre}` : ""}
                </dd>
              </div>
              <div>
                <dt className="text-xs font-bold text-slate-400">Zona</dt>
                <dd className="mt-1">
                  <span className="rounded-full border border-blue-100 bg-blue-50 px-3 py-1 text-xs font-bold text-blue-700">
                    {data.tipoZona || "Zona pendiente"}
                  </span>
                </dd>
              </div>
              <div>
                <dt className="text-xs font-bold text-slate-400">
                  Institución principal
                </dt>
                <dd className="mt-1 text-slate-700">
                  {institucion?.nombre || "Pendiente por seleccionar"}
                </dd>
              </div>
              {!edit && (
                <div>
                  <dt className="text-xs font-bold text-slate-400">
                    Fecha de vinculación
                  </dt>
                  <dd className="mt-1 text-slate-700">
                    {data.fechaInicio ? F(data.fechaInicio) : "Pendiente"}
                  </dd>
                </div>
              )}
              <div>
                <dt className="text-xs font-bold text-slate-400">Dirección</dt>
                <dd className="mt-1 text-slate-700">
                  {data.direccion || "Dirección pendiente"}
                </dd>
              </div>
            </dl>
          </div>
        </aside>
        <footer className="col-span-full flex justify-end gap-3 border-t border-slate-200 pt-3">
          <button
            type="button"
            onClick={close}
            className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold"
          >
            Cancelar
          </button>
          <button
            disabled={save}
            className="rounded-xl bg-[#2446bf] px-4 py-2 text-sm font-bold text-white disabled:opacity-50"
          >
            <FaCheck className="mr-2 inline" />
            {save ? "Guardando..." : edit ? "Guardar cambios" : "Guardar sede"}
          </button>
        </footer>
      </form>
    </Dialog>
  );
}
function Change({ data, setData, save, close, done }) {
  const [i, setI] = useState([]);
  useEffect(() => {
    catalogoSedes("instituciones").then((r) => setI(r.data || []));
  }, []);
  return (
    <Dialog title="Cambiar institución" close={close}>
      <Campo>
        Nueva institución
        <select
          value={data.institucionId}
          onChange={(e) => setData({ ...data, institucionId: e.target.value })}
          className="mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
        >
          <option value="">Seleccione</option>
          {i.map((x) => (
            <option key={x.id} value={x.id}>
              {x.nombre}
            </option>
          ))}
        </select>
      </Campo>
      <Campo>
        Fecha efectiva
        <input
          type="date"
          value={data.fechaInicio}
          onChange={(e) => setData({ ...data, fechaInicio: e.target.value })}
          className="mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
        />
      </Campo>
      <Campo>
        Motivo
        <textarea
          value={data.motivoCambio}
          onChange={(e) => setData({ ...data, motivoCambio: e.target.value })}
          className="mt-1 w-full rounded-xl border border-slate-300 p-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
        />
      </Campo>
      <button
        disabled={save || !data.institucionId}
        onClick={done}
        className="mt-4 inline-flex items-center gap-2 rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white hover:bg-blue-900 disabled:opacity-50"
      >
        {save ? "Guardando..." : "Confirmar cambio"}
      </button>
    </Dialog>
  );
}
function Filters({ value, setValue, close, apply }) {
  return (
    <Dialog title="Filtros" close={close}>
      <p className="text-sm text-slate-500">
        Use el buscador para nombre de sede o institución. Los filtros avanzados
        estarán disponibles al cargar los catálogos.
      </p>
      <div className="mt-4 flex justify-end gap-3">
        <button
          onClick={() =>
            setValue({
              q: value.q,
              departamentoId: "",
              municipioId: "",
              institucionId: "",
              tipoZona: "",
              estado: "",
            })
          }
        >
          Limpiar
        </button>
        <button
          onClick={apply}
          className="rounded-xl bg-blue-800 px-4 py-2 text-white"
        >
          Aplicar
        </button>
      </div>
    </Dialog>
  );
}
