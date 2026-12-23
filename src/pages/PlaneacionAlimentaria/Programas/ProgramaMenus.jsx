import { useCallback, useEffect, useState } from "react";
import {
  FaArrowLeft,
  FaBowlFood,
  FaFilter,
  FaGear,
  FaMagnifyingGlass,
  FaPencil,
  FaPlus,
  FaPowerOff,
  FaXmark,
} from "react-icons/fa6";
import { useNavigate, useParams } from "react-router";
import { toast } from "react-toastify";
import { useProgramaContext } from "../context/ProgramaContext";
import {
  cambiarEstadoMenu,
  detalleMenu,
  desvincularModalidadMenu,
  guardarMenu,
  listarMenus,
  vincularModalidadesMenu,
} from "../services/menusCiclosService";

const pill = (on) => (
  <span
    className={`rounded-full border px-2.5 py-1 text-xs font-bold ${on ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-slate-200 bg-slate-100 text-slate-700"}`}
  >
    {on ? "Activo" : "Inactivo"}
  </span>
);
export default function ProgramaMenus() {
  const { idPrograma } = useParams();
  const navigate = useNavigate();
  const { programa: contexto, cargarPrograma } = useProgramaContext();
  const programa =
    Number(contexto?.id) === Number(idPrograma) ? contexto : null;
  const modalidades = (programa?.modalidades || []).filter((x) => x.vinculada);
  const [filtro, setFiltro] = useState(""),
    [q, setQ] = useState(""),
    [filas, setFilas] = useState([]),
    [loading, setLoading] = useState(true),
    [error, setError] = useState(""),
    [form, setForm] = useState(null),
    [confirmar, setConfirmar] = useState(null),
    [busy, setBusy] = useState(false);
  const cargar = useCallback(
    async (signal) => {
      setLoading(true);
      try {
        const [, r] = await Promise.all([
          cargarPrograma(idPrograma),
          listarMenus(
            { programaId: idPrograma, modalidadId: filtro, q },
            signal,
          ),
        ]);
        if (signal.aborted) return;
        setFilas(r.data || []);
        setError("");
      } catch (e) {
        if (!signal.aborted) setError(e.message);
      } finally {
        if (!signal.aborted) setLoading(false);
      }
    },
    [idPrograma, filtro, q, cargarPrograma],
  );
  useEffect(() => {
    const c = new AbortController();
    cargar(c.signal);
    return () => c.abort();
  }, [cargar]);
  const editar = async (fila) => {
    setBusy(true);
    try {
      const r = await detalleMenu({ programaId: idPrograma, menuId: fila.id });
      setForm({ menu: r.data, modalidades: r.data.modalidades || [] });
    } catch (e) {
      toast.error(e.message);
    } finally {
      setBusy(false);
    }
  };
  const guardarEstado = async () => {
    setBusy(true);
    try {
      await cambiarEstadoMenu({
        menuId: confirmar.id,
        estado: Number(confirmar.estado) ? 0 : 1,
      });
      toast.success("Estado del menú actualizado.");
      setConfirmar(null);
      cargar(new AbortController().signal);
    } catch (e) {
      toast.error(e.message);
    } finally {
      setBusy(false);
    }
  };
  return (
    <main className="h-[calc(100dvh-4rem)] w-full min-w-0 p-4 sm:p-6 lg:p-8">
      <article className="flex h-full min-w-0 flex-col rounded-2xl bg-white p-5 shadow-lg sm:p-6">
        <header className="flex flex-col gap-4 border-b border-slate-100 pb-5 lg:flex-row lg:items-center lg:justify-between">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800">
              <FaBowlFood />
            </div>
            <div>
              <h1 className="text-xl font-bold text-slate-800">
                Menús alimentarios
              </h1>
              <p className="text-sm text-slate-500">
                {programa
                  ? `${programa.codigo} · ${programa.nombre} · Año ${programa.anioEscolar}`
                  : "Cargando contexto..."}
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() =>
              navigate(`/planeacion/programas/ficha/${idPrograma}`)
            }
            className="inline-flex h-10 items-center gap-2 self-start rounded-lg border border-slate-300 px-4 text-sm font-semibold text-slate-700 hover:bg-slate-50"
          >
            <FaArrowLeft />
            Volver a la ficha técnica
          </button>
        </header>
        <section className="mt-5 rounded-2xl border border-slate-200 bg-slate-50 p-4">
          <div className="flex flex-col gap-3 lg:flex-row lg:items-end">
            <label className="w-full lg:w-72">
              <span className="mb-1 inline-flex items-center gap-1.5 text-sm font-semibold">
                <FaFilter className="text-blue-800" />
                Modalidad
              </span>
              <select
                value={filtro}
                onChange={(e) => setFiltro(e.target.value)}
                className="h-11 w-full rounded-xl border border-slate-300 bg-white px-3 text-sm"
              >
                <option value="">Todas las modalidades</option>
                {modalidades.map((x) => (
                  <option key={x.id} value={x.id}>
                    {x.codigo} · {x.nombre}
                  </option>
                ))}
              </select>
            </label>
            <label className="min-w-0 flex-1">
              <span className="mb-1 block text-sm font-semibold">Buscar</span>
              <span className="relative block">
                <FaMagnifyingGlass className="absolute left-3 top-3.5 text-slate-400" />
                <input
                  value={q}
                  onChange={(e) => setQ(e.target.value)}
                  placeholder="Código, nombre o descripción"
                  className="h-11 w-full rounded-xl border border-slate-300 bg-white pl-10 pr-3 text-sm"
                />
              </span>
            </label>
            <button
              type="button"
              onClick={() => setForm({ menu: null, modalidades: [] })}
              disabled={busy}
              className="inline-flex h-11 items-center justify-center gap-2 rounded-xl bg-blue-800 px-4 text-sm font-semibold text-white hover:bg-blue-900 disabled:opacity-50"
            >
              <FaPlus />
              Nuevo menú
            </button>
          </div>
        </section>
        {error && (
          <p className="mt-4 rounded-xl border border-red-200 bg-red-50 p-3 text-sm text-red-700">
            {error}
          </p>
        )}
        <section className="mt-6 flex min-h-[360px] flex-1 flex-col overflow-hidden rounded-2xl border border-slate-200">
          <div className="min-h-0 flex-1 overflow-auto">
            <table className="min-w-[850px] w-full text-sm">
              <thead className="sticky top-0 z-10 border-b border-slate-200 bg-slate-100 text-left text-slate-600">
                <tr>
                  <th className="px-5 py-4">Código</th>
                  <th className="px-5 py-4">Menú y modalidades</th>
                  <th className="px-5 py-4">Estado</th>
                  <th className="px-5 py-4 text-center">Acciones</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {loading ? (
                  <Empty text="Cargando menús…" />
                ) : !filas.length ? (
                  <Empty text="No hay menús para los filtros seleccionados." />
                ) : (
                  filas.map((f) => (
                    <tr key={f.id} className="hover:bg-blue-50/40">
                      <td className="px-5 py-4 align-middle font-mono text-xs font-bold text-blue-800">
                        {f.codigo}
                      </td>
                      <td className="px-5 py-4 align-middle">
                        <b>{f.nombre}</b>
                        <div className="mt-2 flex flex-wrap gap-1.5">
                          {(f.modalidades || []).map((m) => (
                            <span
                              key={m.id}
                              className="rounded-full border border-blue-100 bg-blue-50 px-2 py-0.5 text-xs font-semibold text-blue-800"
                            >
                              {m.codigo} · {m.nombre}
                            </span>
                          ))}
                        </div>
                      </td>
                      <td className="px-5 py-4 align-middle">
                        {pill(Number(f.estado) === 1)}
                      </td>
                      <td className="px-5 py-4 align-middle">
                        <div className="flex justify-center gap-2">
                          <Action
                            title="Gestionar menú"
                        onClick={() =>
                          navigate(
                            `/planeacion/programas/${idPrograma}/menus/${f.id}/preparaciones`,
                            {
                              state: {
                                origen: "menus",
                                rutaRetorno: `/planeacion/programas/${idPrograma}/menus`,
                              },
                            },
                          )
                        }
                          >
                            <FaGear />
                          </Action>
                          <Action
                            title="Editar datos y modalidades"
                            onClick={() => editar(f)}
                            disabled={busy}
                          >
                            <FaPencil />
                          </Action>
                          <Action
                            title={
                              Number(f.estado)
                                ? "Inactivar menú"
                                : "Activar menú"
                            }
                            onClick={() => setConfirmar(f)}
                            disabled={busy}
                            danger={Number(f.estado)}
                          >
                            <FaPowerOff />
                          </Action>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </section>
        {form && (
          <FormMenu
            idPrograma={idPrograma}
            modalidades={modalidades}
            initial={form}
            close={() => setForm(null)}
            done={() => {
              setForm(null);
              cargar(new AbortController().signal);
            }}
          />
        )}
        {confirmar && (
          <ConfirmDialog
            text={`¿Deseas ${Number(confirmar.estado) ? "inactivar" : "activar"} ${confirmar.nombre}?`}
            close={() => setConfirmar(null)}
            accept={guardarEstado}
            busy={busy}
          />
        )}
      </article>
    </main>
  );
}
function FormMenu({ idPrograma, modalidades, initial, close, done }) {
  const menu = initial.menu;
  const iniciales = () =>
    new Set(
      (initial.modalidades || [])
        .filter(
          (modalidad) =>
            Number(modalidad.estado) === 1 && Number(modalidad.vigente) === 1,
        )
        .map((modalidad) => String(modalidad.modalidadId || modalidad.id)),
    );
  const [nombre, setNombre] = useState(menu?.nombre || ""),
    [descripcion, setDescripcion] = useState(menu?.descripcion || ""),
    [ids, setIds] = useState(iniciales),
    [bloqueos, setBloqueos] = useState({}),
    [error, setError] = useState(""),
    [busy, setBusy] = useState(false);
  const toggle = (id) => {
    const clave = String(id);
    if (bloqueos[clave]) return;
    setIds((actuales) => {
      const siguiente = new Set(actuales);
      siguiente.has(clave) ? siguiente.delete(clave) : siguiente.add(clave);
      return siguiente;
    });
  };
  const guardar = async () => {
    if (!nombre.trim()) return setError("Ingresa el nombre del menú.");
    if (!ids.size) return setError("Selecciona al menos una modalidad.");
    setBusy(true);
    setError("");
    try {
      if (!menu) {
        await guardarMenu({
          programaId: Number(idPrograma),
          nombre: nombre.trim(),
          descripcion: descripcion.trim(),
          modalidadIds: [...ids].map(Number),
        });
      } else {
        const anteriores = iniciales();
        const agregar = [...ids]
          .filter((id) => !anteriores.has(id))
          .map(Number);
        const retirar = [...anteriores]
          .filter((id) => !ids.has(id))
          .map(Number);
        await guardarMenu({
          programaId: Number(idPrograma),
          menuId: menu.id,
          nombre: nombre.trim(),
          descripcion: descripcion.trim(),
        });
        if (agregar.length)
          await vincularModalidadesMenu({
            programaId: Number(idPrograma),
            menuId: menu.id,
            modalidadIds: agregar,
          });
        for (const modalidadId of retirar) {
          try {
            await desvincularModalidadMenu({
              programaId: Number(idPrograma),
              menuId: menu.id,
              modalidadId,
            });
          } catch (e) {
            const clave = String(modalidadId);
            setIds((actuales) => new Set(actuales).add(clave));
            setBloqueos((actuales) => ({
              ...actuales,
              [clave]: e.message || "Esta modalidad no puede retirarse.",
            }));
            throw new Error(
              e.message || "No fue posible retirar una modalidad.",
            );
          }
        }
      }
      toast.success(
        menu ? "Menú actualizado correctamente." : "Menú creado correctamente.",
      );
      done();
    } catch (e) {
      setError(e.message || "No fue posible guardar el menú.");
    } finally {
      setBusy(false);
    }
  };
  return (
    <Modal title={menu ? "Editar menú" : "Nuevo menú"} close={close}>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="Nombre del menú *" value={nombre} set={setNombre} />
        <label className="sm:col-span-2">
          <span className="mb-1 block text-sm font-semibold">Descripción</span>
          <textarea
            value={descripcion}
            onChange={(e) => setDescripcion(e.target.value)}
            rows="2"
            className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
        </label>
      </div>
      <div className="mt-5 border-t border-slate-200 pt-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <h3 className="font-bold">Modalidades aplicables *</h3>
            <p className="text-sm text-slate-500">
              Selecciona las modalidades asociadas a este menú.
            </p>
          </div>
          <span className="rounded-full bg-blue-50 px-2.5 py-1 text-xs font-bold text-blue-800">
            {ids.size} seleccionada{ids.size === 1 ? "" : "s"}
          </span>
        </div>
        <div className="mt-3 grid gap-2 sm:grid-cols-2">
          {modalidades.map((modalidad) => {
            const clave = String(modalidad.id);
            const protegida = bloqueos[clave];
            return (
              <label
                key={modalidad.programaModalidadId || modalidad.id}
                className={`flex items-start gap-3 rounded-xl border p-3 ${ids.has(clave) ? "border-blue-300 bg-blue-50" : "border-slate-200"} ${protegida ? "cursor-not-allowed border-amber-200 bg-amber-50" : "cursor-pointer"}`}
              >
                <input
                  type="checkbox"
                  disabled={busy || !!protegida}
                  checked={ids.has(clave)}
                  onChange={() => toggle(modalidad.id)}
                  className="mt-0.5"
                />
                <span>
                  <b className="block text-sm">
                    {modalidad.codigo} · {modalidad.nombre}
                  </b>
                  {protegida ? (
                    <small className="mt-1 block text-amber-800">
                      Protegida: {protegida}
                    </small>
                  ) : (
                    <small className="text-slate-500">
                      Modalidad del programa
                    </small>
                  )}
                </span>
              </label>
            );
          })}
        </div>
        <p className="mt-3 text-xs text-slate-500">
          Las modalidades con gramajes o confirmaciones vigentes se protegen al
          intentar retirarlas.
        </p>
      </div>
      {error && <p className="mt-4 text-sm text-red-700">{error}</p>}
      <footer className="mt-5 flex justify-end gap-3 border-t border-slate-200 pt-4">
        <button
          type="button"
          onClick={close}
          disabled={busy}
          className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold"
        >
          Cancelar
        </button>
        <button
          type="button"
          onClick={guardar}
          disabled={busy}
          className="rounded-lg bg-blue-800 px-4 py-2 text-sm font-semibold text-white disabled:opacity-50"
        >
          {busy ? "Guardando…" : "Guardar"}
        </button>
      </footer>
    </Modal>
  );
}
function Modal({ title, close, children }) {
  return (
    <div className="fixed inset-0 z-[120] flex items-center justify-center bg-slate-950/40 p-4">
      <section
        role="dialog"
        aria-modal="true"
        className="flex max-h-[calc(100vh-2rem)] w-full max-w-2xl flex-col overflow-hidden rounded-2xl bg-white shadow-xl"
      >
        <header className="flex items-center justify-between border-b border-slate-200 p-5">
          <h2 className="text-lg font-bold">{title}</h2>
          <button type="button" onClick={close} className="p-2">
            <FaXmark />
          </button>
        </header>
        <div className="overflow-y-auto p-5">{children}</div>
      </section>
    </div>
  );
}
function Field({ label, value, set }) {
  return (
    <label>
      <span className="mb-1 block text-sm font-semibold">{label}</span>
      <input
        value={value}
        onChange={(e) => set(e.target.value)}
        className="h-10 w-full rounded-lg border border-slate-300 px-3 text-sm"
      />
    </label>
  );
}
function Action({ title, onClick, disabled, danger, children }) {
  return (
    <button
      type="button"
      title={title}
      aria-label={title}
      onClick={onClick}
      disabled={disabled}
      className={`flex h-9 w-9 items-center justify-center rounded-lg border disabled:opacity-50 ${danger ? "border-red-200 bg-red-50 text-red-700" : "border-blue-200 bg-blue-50 text-blue-700"}`}
    >
      {children}
    </button>
  );
}
function Empty({ text }) {
  return (
    <tr>
      <td colSpan="4" className="h-56 text-center text-sm text-slate-500">
        {text}
      </td>
    </tr>
  );
}
function ConfirmDialog({ text, close, accept, busy }) {
  return (
    <div className="fixed inset-0 z-[130] flex items-center justify-center bg-slate-950/40 p-4">
      <section className="w-full max-w-md rounded-2xl bg-white p-5 shadow-xl">
        <h2 className="text-lg font-bold">Confirmar cambio</h2>
        <p className="mt-3 text-sm text-slate-600">{text}</p>
        <div className="mt-5 flex justify-end gap-3">
          <button
            onClick={close}
            disabled={busy}
            className="rounded-lg border px-4 py-2"
          >
            Cancelar
          </button>
          <button
            onClick={accept}
            disabled={busy}
            className="rounded-lg bg-blue-800 px-4 py-2 text-white disabled:opacity-50"
          >
            {busy ? "Procesando…" : "Confirmar"}
          </button>
        </div>
      </section>
    </div>
  );
}

// Primitivas compartidas de la gestión de menús.
const tonos = {
  emerald: "border-emerald-200 bg-emerald-50 text-emerald-700",
  amber: "border-amber-200 bg-amber-50 text-amber-700",
  slate: "border-slate-200 bg-slate-100 text-slate-700",
  red: "border-red-200 bg-red-50 text-red-700",
  blue: "border-blue-200 bg-blue-50 text-blue-700",
};
function Badge({ texto, tono = "slate" }) {
  return (
    <span
      className={`rounded-full border px-2.5 py-1 text-xs font-bold ${tonos[tono]}`}
    >
      {texto}
    </span>
  );
}
function Cabecera({ titulo, volver }) {
  return (
    <header className="flex items-center justify-between border-b border-slate-100 pb-5">
      <h1 className="text-xl font-bold text-slate-800">{titulo}</h1>
      <button
        onClick={volver}
        className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold"
      >
        Volver
      </button>
    </header>
  );
}
function Filtros({
  modalidades,
  modalidad,
  setModalidad,
  q,
  setQ,
  crear,
  disabled,
  texto,
}) {
  return (
    <section className="mt-5 flex gap-3 rounded-2xl border bg-slate-50 p-4">
      <select
        value={modalidad}
        onChange={(e) => setModalidad(e.target.value)}
        className="h-11 rounded-xl border px-3"
      >
        <option value="">Selecciona una modalidad</option>
        {modalidades.map((x) => (
          <option key={x.id} value={x.id}>
            {x.nombre}
          </option>
        ))}
      </select>
      <input
        value={q}
        onChange={(e) => setQ(e.target.value)}
        className="h-11 flex-1 rounded-xl border px-3"
        placeholder="Buscar"
      />
      <button
        disabled={disabled}
        onClick={crear}
        className="rounded-xl bg-blue-800 px-4 text-white"
      >
        {texto}
      </button>
    </section>
  );
}
function Icono({ titulo, onClick, danger, disabled, children }) {
  return (
    <Action
      title={titulo}
      onClick={onClick}
      danger={danger}
      disabled={disabled}
    >
      {children}
    </Action>
  );
}
function Input({ etiqueta, value, setValue }) {
  return <Field label={etiqueta} value={value} set={setValue} />;
}
function Pie({ close, busy, guardar, texto }) {
  return (
    <div className="mt-4 flex justify-end gap-3">
      <button
        onClick={close}
        disabled={busy}
        className="rounded-lg border px-4 py-2"
      >
        Cancelar
      </button>
      <button
        onClick={guardar}
        disabled={busy}
        className="rounded-lg bg-blue-800 px-4 py-2 text-white"
      >
        {texto}
      </button>
    </div>
  );
}
function Vacio({ texto }) {
  return <Empty text={texto} />;
}
function Error({ texto }) {
  return (
    <p className="mt-4 rounded-xl bg-red-50 p-3 text-sm text-red-700">
      {texto}
    </p>
  );
}
function Confirmar({ fila, close, guardar, busy }) {
  return (
    <ConfirmDialog
      text={`¿Confirmar cambio de ${fila.nombre}?`}
      close={close}
      accept={guardar}
      busy={busy}
    />
  );
}
export {
  Badge,
  Cabecera,
  Confirmar,
  Error,
  Filtros,
  Icono,
  Input,
  Modal,
  Pie,
  Vacio,
};
