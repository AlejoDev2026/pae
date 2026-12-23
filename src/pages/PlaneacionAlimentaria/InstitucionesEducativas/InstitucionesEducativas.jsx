import { useCallback, useEffect, useState } from "react";
import {
  FaCheck,
  FaChevronDown,
  FaEye,
  FaFilter,
  FaMagnifyingGlass,
  FaPencil,
  FaPlus,
  FaPowerOff,
  FaSchool,
  FaXmark,
} from "react-icons/fa6";
import { toast } from "react-toastify";
import ImportarInstitucionesExcel from "./ImportarInstitucionesExcel";
import {
  actualizarInstitucion,
  cambiarEstadoInstitucion,
  crearInstitucion,
  detalleInstitucion,
  listarDepartamentosInstituciones,
  listarInstituciones,
  listarMunicipiosInstituciones,
} from "../services/institucionesEducativasService";

const inicial = {
  nombre: "",
  codigoDane: "",
  departamentoId: "",
  municipioId: "",
  tipoZona: "",
  direccion: "",
  telefono: "",
  correoInstitucional: "",
  observaciones: "",
  estado: 1,
};
const Campo = ({ children }) => (
  <label className="block text-sm font-bold text-slate-700">{children}</label>
);
const input =
  "mt-1 h-11 w-full rounded-xl border border-slate-300 px-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100";
const estadoEtiqueta = (estado) =>
  Number(estado) === 1 ? "Activo" : "Inactivo";

function SelectorCatalogo({
  value,
  opciones,
  onChange,
  placeholder,
  disabled = false,
}) {
  const [abierto, setAbierto] = useState(false);
  const [busqueda, setBusqueda] = useState("");
  const seleccionado = opciones.find(
    (opcion) => String(opcion.id) === String(value),
  );
  const visibles = opciones.filter((opcion) =>
    `${opcion.codigoDane || ""} ${opcion.nombre}`
      .toLocaleLowerCase()
      .includes(busqueda.toLocaleLowerCase()),
  );
  const etiqueta = (opcion) => `${opcion.codigoDane} - ${opcion.nombre}`;
  const seleccionar = (id) => {
    onChange(String(id));
    setBusqueda("");
    setAbierto(false);
  };

  return (
    <div className="relative mt-1">
      <button
        type="button"
        disabled={disabled}
        onClick={() => setAbierto((actual) => !actual)}
        className="flex h-11 w-full items-center justify-between rounded-xl border border-slate-300 bg-white px-3 text-left text-sm font-normal text-slate-700 outline-none transition focus:border-blue-800 focus:ring-2 focus:ring-blue-100 disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-400"
      >
        <span className={seleccionado ? "truncate" : "truncate text-slate-400"}>
          {seleccionado ? etiqueta(seleccionado) : placeholder}
        </span>
        <FaChevronDown
          className={`ml-3 shrink-0 text-xs text-slate-500 transition-transform ${abierto ? "rotate-180" : ""}`}
        />
      </button>
      {abierto && (
        <div className="absolute z-30 mt-2 w-full overflow-hidden rounded-xl border border-slate-200 bg-white shadow-xl">
          <div className="border-b border-slate-100 p-2">
            <input
              autoFocus
              value={busqueda}
              onChange={(e) => setBusqueda(e.target.value)}
              placeholder="Escribe para buscar..."
              className="h-9 w-full rounded-lg border border-slate-300 px-3 text-sm font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
            />
          </div>
          <div className="max-h-72 overflow-y-auto p-1.5">
            {visibles.length ? (
              visibles.map((opcion) => (
                <button
                  key={opcion.id}
                  type="button"
                  onClick={() => seleccionar(opcion.id)}
                  className={`flex w-full items-center gap-2 rounded-lg px-3 py-2.5 text-left transition-colors ${String(opcion.id) === String(value) ? "bg-blue-50 text-blue-800" : "text-slate-700 hover:bg-slate-100"}`}
                >
                  <span className={`shrink-0 rounded-md px-2 py-1 text-[11px] font-bold ${String(opcion.id) === String(value) ? "bg-blue-100 text-blue-800" : "bg-slate-100 text-slate-500"}`}>{opcion.codigoDane || "Sin código"}</span>
                  <span className="min-w-0 truncate text-sm font-semibold">{opcion.nombre}</span>
                </button>
              ))
            ) : (
              <p className="px-3 py-4 text-sm text-slate-500">
                No hay resultados.
              </p>
            )}
          </div>
        </div>
      )}
    </div>
  );
}

function Base({ titulo, onClose, children, ancho = "max-w-lg" }) {
  return (
    <div className="fixed inset-0 z-[100] flex items-center justify-center bg-slate-950/40 p-4">
      <div
        role="dialog"
        aria-modal="true"
        className={`max-h-[90vh] w-full ${ancho} overflow-y-auto rounded-2xl bg-white p-5 shadow-xl`}
      >
        <div className="flex items-center justify-between border-b border-slate-200 pb-4">
          <h2 className="text-lg font-black text-slate-900">{titulo}</h2>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-2 text-slate-500 hover:bg-slate-100"
          >
            <FaXmark />
          </button>
        </div>
        <div className="pt-5">{children}</div>
      </div>
    </div>
  );
}

export default function InstitucionesEducativas() {
  const [instituciones, setInstituciones] = useState([]),
    [total, setTotal] = useState(0),
    [totalPaginas, setTotalPaginas] = useState(1),
    [pagina, setPagina] = useState(1);
  const [filtros, setFiltros] = useState({
      q: "",
      departamentoId: "",
      municipioId: "",
      tipoZona: "",
      estado: "",
    }),
    [borrador, setBorrador] = useState({
      departamentoId: "",
      municipioId: "",
      tipoZona: "",
      estado: "",
    });
  const [departamentos, setDepartamentos] = useState([]),
    [municipiosFiltro, setMunicipiosFiltro] = useState([]),
    [municipiosForm, setMunicipiosForm] = useState([]),
    [cargando, setCargando] = useState(true),
    [modal, setModal] = useState(null),
    [formulario, setFormulario] = useState(inicial),
    [detalle, setDetalle] = useState(null),
    [guardando, setGuardando] = useState(false),
    [importando, setImportando] = useState(false);
  const cargar = useCallback(
    async (signal) => {
      setCargando(true);
      try {
        const r = await listarInstituciones(
          { ...filtros, pagina, limite: 100 },
          signal,
        );
        setInstituciones(r.data || []);
        setTotal(Number(r.total || 0));
        setTotalPaginas(Math.max(1, Number(r.totalPaginas || 1)));
      } catch (error) {
        if (error.name !== "AbortError") toast.error(error.message);
      } finally {
        if (!signal?.aborted) setCargando(false);
      }
    },
    [filtros, pagina],
  );
  useEffect(() => {
    const c = new AbortController();
    listarDepartamentosInstituciones(c.signal)
      .then((r) => setDepartamentos(r.data || []))
      .catch((e) => {
        if (e.name !== "AbortError") toast.error(e.message);
      });
    return () => c.abort();
  }, []);
  useEffect(() => {
    const c = new AbortController();
    cargar(c.signal);
    return () => c.abort();
  }, [cargar]);
  const cargarMunicipios = async (departamentoId, destino) => {
    if (!departamentoId) {
      destino([]);
      return;
    }
    try {
      const r = await listarMunicipiosInstituciones(departamentoId);
      destino(r.data || []);
    } catch (e) {
      toast.error(e.message);
      destino([]);
    }
  };
  const abrirFiltros = () => {
    setBorrador({
      departamentoId: filtros.departamentoId,
      municipioId: filtros.municipioId,
      tipoZona: filtros.tipoZona,
      estado: filtros.estado,
    });
    cargarMunicipios(filtros.departamentoId, setMunicipiosFiltro);
    setModal("filtros");
  };
  const abrirFormulario = (registro = null) => {
    const datos = registro
      ? {
          ...registro,
          codigoDane: registro.codigoDane || "",
          direccion: registro.direccion || "",
          telefono: registro.telefono || "",
          correoInstitucional: registro.correoInstitucional || "",
          observaciones: registro.observaciones || "",
        }
      : inicial;
    setFormulario(datos);
    cargarMunicipios(datos.departamentoId, setMunicipiosForm);
    setModal("formulario");
  };
  const guardar = async (e) => {
    e.preventDefault();
    if (guardando) return;
    if (
      !formulario.nombre.trim() ||
      !formulario.departamentoId ||
      !formulario.municipioId ||
      !formulario.tipoZona
    )
      return toast.warning("Completa los campos obligatorios");
    if (formulario.codigoDane && !/^\d{12}$/.test(formulario.codigoDane.trim()))
      return toast.warning(
        "El código DANE debe contener exactamente 12 dígitos",
      );
    setGuardando(true);
    try {
      const r = formulario.id
        ? await actualizarInstitucion({
            ...formulario,
            idInstitucion: formulario.id,
          })
        : await crearInstitucion(formulario);
      toast.success(r.mensaje);
      setModal(null);
      await cargar();
    } catch (error) {
      toast.error(error.message);
    } finally {
      setGuardando(false);
    }
  };
  const cambiarEstado = async () => {
    const item = modal?.institucion;
    if (!item || guardando) return;
    setGuardando(true);
    try {
      const r = await cambiarEstadoInstitucion(item.id, item.estado ? 0 : 1);
      toast.success(r.mensaje);
      setModal(null);
      await cargar();
    } catch (error) {
      toast.error(error.message);
    } finally {
      setGuardando(false);
    }
  };
  const ver = async (id) => {
    setDetalle(null);
    setModal("detalle");
    try {
      setDetalle((await detalleInstitucion(id)).data);
    } catch (error) {
      toast.error(error.message);
      setModal(null);
    }
  };
  return (
    <div className="w-full p-4 sm:p-6 lg:p-8">
      <article className="min-h-[calc(100vh-4rem)] rounded-2xl bg-white p-5 shadow-lg sm:p-6">
        <header className="flex flex-col gap-4 border-b border-slate-100 pb-5 lg:flex-row lg:items-center lg:justify-between">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800">
              <FaSchool className="text-lg" />
            </div>
            <div>
              <h1 className="text-xl font-bold text-slate-800">
                Instituciones educativas
              </h1>
              <p className="text-sm text-slate-500">
                Administra el catálogo maestro de instituciones oficiales.
              </p>
            </div>
          </div>
          <div className="flex flex-wrap gap-2"><button type="button" onClick={() => setImportando(true)} className="inline-flex items-center justify-center rounded-lg border border-blue-200 bg-blue-50 px-4 py-2 text-sm font-semibold text-blue-800 hover:bg-blue-100">Importar Excel</button><button
            type="button"
            onClick={() => abrirFormulario()}
            className="inline-flex items-center justify-center gap-2 rounded-lg bg-blue-800 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-900"
          >
            <FaPlus />
            Nueva institución
          </button></div>
        </header>
        <section className="mt-5 rounded-2xl border border-slate-200 bg-slate-50 p-4">
          <div className="flex flex-col gap-3 lg:flex-row">
            <label className="relative min-w-0 flex-1">
              <span className="mb-1 block text-sm font-semibold text-slate-700">
                Buscar
              </span>
              <FaMagnifyingGlass className="absolute bottom-[0.78rem] left-3 text-sm text-slate-400" />
              <input
                value={filtros.q}
                onChange={(e) => {
                  setPagina(1);
                  setFiltros({ ...filtros, q: e.target.value });
                }}
                placeholder="Nombre, código DANE, departamento o municipio..."
                className="h-11 w-full rounded-xl border border-slate-300 bg-white pl-10 pr-3 text-sm outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
              />
            </label>
            <div className="flex items-end">
              <button
                type="button"
                onClick={abrirFiltros}
                className="inline-flex h-11 items-center justify-center gap-2 rounded-xl border border-slate-300 bg-white px-4 text-sm font-semibold text-slate-700 hover:bg-slate-100"
              >
                <FaFilter />
                Filtros
              </button>
            </div>
          </div>
        </section>
        <section className="mt-6 overflow-hidden rounded-2xl border border-slate-200">
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm">
              <thead className="border-b border-slate-200 bg-slate-100 text-left text-slate-600">
                <tr>
                  <th className="px-5 py-4">Institución</th>
                  <th className="px-5 py-4">Ubicación</th>
                  <th className="px-5 py-4 text-center">Zona</th>
                  <th className="px-5 py-4 text-center">Estado</th>
                  <th className="w-[310px] whitespace-nowrap px-5 py-4 text-center">Acciones</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {cargando ? (
                  <tr>
                    <td
                      colSpan="5"
                      className="px-5 py-12 text-center text-slate-500"
                    >
                      Cargando instituciones...
                    </td>
                  </tr>
                ) : instituciones.length === 0 ? (
                  <tr>
                    <td
                      colSpan="5"
                      className="px-5 py-12 text-center text-slate-500"
                    >
                      No hay instituciones registradas.
                    </td>
                  </tr>
                ) : (
                  instituciones.map((item) => (
                    <tr key={item.id} className="hover:bg-blue-50/40">
                      <td className="whitespace-nowrap px-5 py-4">
                        <p className="font-bold text-slate-800">
                          {item.nombre}
                        </p>
                        <p className="mt-1 font-mono text-xs text-slate-500">
                          {item.codigoDane || "Sin código DANE"}
                        </p>
                      </td>
                      <td className="px-5 py-4 text-slate-600">
                        <p>{item.municipio}</p>
                        <p className="mt-1 text-xs text-slate-500">
                          {item.departamento}
                        </p>
                      </td>
                      <td className="px-5 py-4 text-center">
                        <span className="rounded-full border border-blue-100 bg-blue-50 px-3 py-1 text-xs font-bold text-blue-700">
                          {item.tipoZona}
                        </span>
                      </td>
                      <td className="px-5 py-4 text-center">
                        <span
                          className={`rounded-full border px-3 py-1 text-xs font-bold ${item.estado ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-red-200 bg-red-50 text-red-700"}`}
                        >
                          {estadoEtiqueta(item.estado)}
                        </span>
                      </td>
                      <td className="px-5 py-4">
                        <div className="flex justify-center gap-2">
                          <button
                            type="button"
                            onClick={() => ver(item.id)}
                            className="inline-flex items-center gap-2 rounded-lg bg-blue-50 px-3 py-2 text-xs font-semibold text-blue-700 hover:bg-blue-100"
                          >
                            <FaEye />
                            Ver
                          </button>
                          <button
                            type="button"
                            onClick={() => abrirFormulario(item)}
                            className="inline-flex items-center gap-2 rounded-lg bg-amber-50 px-3 py-2 text-xs font-semibold text-amber-700 hover:bg-amber-100"
                          >
                            <FaPencil />
                            Editar
                          </button>
                          <button
                            type="button"
                            onClick={() =>
                              setModal({ tipo: "estado", institucion: item })
                            }
                            className={`inline-flex items-center gap-2 rounded-lg px-3 py-2 text-xs font-semibold ${item.estado ? "bg-red-50 text-red-700 hover:bg-red-100" : "bg-emerald-50 text-emerald-700 hover:bg-emerald-100"}`}
                          >
                            <FaPowerOff />
                            {item.estado ? "Inactivar" : "Activar"}
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
          <footer className="flex flex-col gap-3 border-t border-slate-200 px-5 py-3 text-sm text-slate-600 sm:flex-row sm:items-center sm:justify-between">
            <span>{total} registro(s)</span>
            <div className="flex items-center gap-2">
              <button
                type="button"
                disabled={pagina <= 1}
                onClick={() => setPagina(pagina - 1)}
                className="rounded-lg border border-slate-300 px-3 py-1.5 disabled:opacity-50"
              >
                Anterior
              </button>
              <span>
                Página {pagina} de {totalPaginas}
              </span>
              <button
                type="button"
                disabled={pagina >= totalPaginas}
                onClick={() => setPagina(pagina + 1)}
                className="rounded-lg border border-slate-300 px-3 py-1.5 disabled:opacity-50"
              >
                Siguiente
              </button>
            </div>
          </footer>
        </section>
      </article>
      {modal === "filtros" && (
        <Filtros
          departamentos={departamentos}
          municipios={municipiosFiltro}
          setMunicipios={setMunicipiosFiltro}
          datos={borrador}
          setDatos={setBorrador}
          cargarMunicipios={cargarMunicipios}
          onClose={() => setModal(null)}
          onClear={() => {
            setFiltros({
              ...filtros,
              departamentoId: "",
              municipioId: "",
              tipoZona: "",
              estado: "",
            });
            setPagina(1);
            setModal(null);
          }}
          onApply={() => {
            setFiltros({ ...filtros, ...borrador });
            setPagina(1);
            setModal(null);
          }}
        />
      )}
      {modal === "formulario" && (
        <Formulario
          datos={formulario}
          setDatos={setFormulario}
          departamentos={departamentos}
          municipios={municipiosForm}
          setMunicipios={setMunicipiosForm}
          cargarMunicipios={cargarMunicipios}
          guardando={guardando}
          onClose={() => !guardando && setModal(null)}
          onSubmit={guardar}
        />
      )}
      {modal === "detalle" && (
        <Detalle datos={detalle} onClose={() => setModal(null)} />
      )}
      {modal?.tipo === "estado" && (
        <Base
          titulo={
            modal.institucion.estado
              ? "Inactivar institución"
              : "Activar institución"
          }
          onClose={() => !guardando && setModal(null)}
        >
          <p className="text-sm text-slate-600">
            Confirma el cambio de estado para <b>{modal.institucion.nombre}</b>.
          </p>
          <div className="mt-5 flex justify-end gap-3">
            <button
              type="button"
              onClick={() => setModal(null)}
              className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold"
            >
              Cancelar
            </button>
            <button
              type="button"
              disabled={guardando}
              onClick={cambiarEstado}
              className="rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white disabled:opacity-50"
            >
              {guardando ? "Guardando..." : "Confirmar"}
            </button>
          </div>
        </Base>
      )}
      {importando && <ImportarInstitucionesExcel onClose={() => setImportando(false)} onImported={cargar} />}
    </div>
  );
}
function Filtros({
  departamentos,
  municipios,
  setMunicipios,
  datos,
  setDatos,
  cargarMunicipios,
  onClose,
  onClear,
  onApply,
}) {
  const act = (k, v) => {
    const siguiente = { ...datos, [k]: v };
    if (k === "departamentoId") {
      siguiente.municipioId = "";
      cargarMunicipios(v, setMunicipios);
    }
    setDatos(siguiente);
  };
  return (
    <Base titulo="Filtros" onClose={onClose}>
      <div className="space-y-4">
        <Campo>
          Departamento
          <SelectorCatalogo
            value={datos.departamentoId}
            opciones={departamentos}
            onChange={(valor) => act("departamentoId", valor)}
            placeholder="Todos los departamentos"
          />
        </Campo>
        <Campo>
          Municipio
          <SelectorCatalogo
            disabled={!datos.departamentoId}
            value={datos.municipioId}
            opciones={municipios}
            onChange={(valor) => act("municipioId", valor)}
            placeholder={
              datos.departamentoId
                ? "Todos los municipios"
                : "Selecciona un departamento primero"
            }
          />
        </Campo>
        <Campo>
          Tipo de zona
          <select
            value={datos.tipoZona}
            onChange={(e) => act("tipoZona", e.target.value)}
            className={input}
          >
            <option value="">Todos los tipos</option>
            <option value="RURAL">Rural</option>
            <option value="URBANO">Urbano</option>
          </select>
        </Campo>
        <Campo>
          Estado
          <select
            value={datos.estado}
            onChange={(e) => act("estado", e.target.value)}
            className={input}
          >
            <option value="">Todos los estados</option>
            <option value="1">Activos</option>
            <option value="0">Inactivos</option>
          </select>
        </Campo>
        <Acciones
          onClose={onClose}
          onClear={onClear}
          onSubmit={onApply}
          texto="Aplicar filtros"
        />
      </div>
    </Base>
  );
}
function Formulario({
  datos,
  setDatos,
  departamentos,
  municipios,
  setMunicipios,
  cargarMunicipios,
  guardando,
  onClose,
  onSubmit,
}) {
  const editar = Boolean(datos.id);
  const act = (k, v) => {
    const siguiente = { ...datos, [k]: v };
    if (k === "departamentoId") {
      siguiente.municipioId = "";
      cargarMunicipios(v, setMunicipios);
    }
    setDatos(siguiente);
  };
  return (
    <Base
      titulo={editar ? "Editar institución" : "Nueva institución"}
      onClose={onClose}
      ancho="max-w-5xl"
    >
      <form onSubmit={onSubmit}>
        <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_280px]">
          <div className="space-y-4">
            <Campo>
              Nombre *
              <input
                required
                maxLength="200"
                value={datos.nombre}
                onChange={(e) => act("nombre", e.target.value)}
                className={input}
              />
            </Campo>
            <div className="grid gap-4 sm:grid-cols-2">
              <Campo>
                Código DANE
                <input
                  inputMode="numeric"
                  maxLength="12"
                  value={datos.codigoDane}
                  onChange={(e) =>
                    act("codigoDane", e.target.value.replace(/\D/g, ""))
                  }
                  className={input}
                />
              </Campo>
              <Campo>
                Tipo de zona *
                <select
                  required
                  value={datos.tipoZona}
                  onChange={(e) => act("tipoZona", e.target.value)}
                  className={input}
                >
                  <option value="">Selecciona una opción</option>
                  <option value="RURAL">Rural</option>
                  <option value="URBANO">Urbano</option>
                </select>
              </Campo>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Campo>
                Departamento *
                <SelectorCatalogo
                  value={datos.departamentoId}
                  opciones={departamentos}
                  onChange={(valor) => act("departamentoId", valor)}
                  placeholder="Selecciona un departamento"
                />
              </Campo>
              <Campo>
                Municipio *
                <SelectorCatalogo
                  disabled={!datos.departamentoId}
                  value={datos.municipioId}
                  opciones={municipios}
                  onChange={(valor) => act("municipioId", valor)}
                  placeholder={
                    datos.departamentoId
                      ? "Selecciona un municipio"
                      : "Selecciona un departamento primero"
                  }
                />
              </Campo>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Campo>
                Dirección
                <input
                  maxLength="250"
                  value={datos.direccion}
                  onChange={(e) => act("direccion", e.target.value)}
                  className={input}
                />
              </Campo>
              <Campo>
                Teléfono
                <input
                  maxLength="40"
                  value={datos.telefono}
                  onChange={(e) => act("telefono", e.target.value)}
                  className={input}
                />
              </Campo>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Campo>
                Correo institucional
                <input
                  type="email"
                  maxLength="160"
                  value={datos.correoInstitucional}
                  onChange={(e) => act("correoInstitucional", e.target.value)}
                  className={input}
                />
              </Campo>
              <Campo>
                Estado
                <select
                  value={datos.estado}
                  onChange={(e) => act("estado", Number(e.target.value))}
                  className={input}
                >
                  <option value="1">Activo</option>
                  <option value="0">Inactivo</option>
                </select>
              </Campo>
            </div>
            <Campo>
              Observaciones
              <textarea
                rows="4"
                maxLength="5000"
                value={datos.observaciones}
                onChange={(e) => act("observaciones", e.target.value)}
                className="mt-1 w-full rounded-xl border border-slate-300 p-3 font-normal outline-none focus:border-blue-800 focus:ring-2 focus:ring-blue-100"
              />
            </Campo>
          </div>
          <VistaPrevia
            datos={datos}
            departamentos={departamentos}
            municipios={municipios}
          />
        </div>
        <div className="mt-5 flex justify-end gap-3 border-t border-slate-200 pt-4">
          <button
            type="button"
            onClick={onClose}
            className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold"
          >
            Cancelar
          </button>
          <button
            disabled={guardando}
            className="inline-flex items-center gap-2 rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white disabled:opacity-50"
          >
            <FaCheck />
            {guardando
              ? "Guardando..."
              : editar
                ? "Guardar cambios"
                : "Crear institución"}
          </button>
        </div>
      </form>
    </Base>
  );
}
function VistaPrevia({ datos, departamentos, municipios }) {
  const departamento =
    departamentos.find((d) => String(d.id) === String(datos.departamentoId))
      ?.nombre || "Departamento pendiente";
  const municipio =
    municipios.find((m) => String(m.id) === String(datos.municipioId))
      ?.nombre || "Municipio pendiente";
  return (
    <aside className="rounded-2xl border border-blue-100 bg-blue-50/60 p-4">
      <p className="text-xs font-bold uppercase tracking-wide text-blue-800">
        Vista previa
      </p>
      <div className="mt-4 rounded-xl border border-slate-200 bg-white p-4 shadow-sm">
        <p className="text-sm font-bold text-slate-800">
          {datos.nombre.trim() || "Nombre de la institución"}
        </p>
        <p className="mt-1 text-xs text-slate-500">
          {datos.codigoDane || "Código DANE pendiente"}
        </p>
        <span className="mt-3 inline-flex rounded-full border border-blue-100 bg-blue-50 px-3 py-1 text-xs font-bold text-blue-700">
          {datos.tipoZona || "Zona pendiente"}
        </span>
        <dl className="mt-4 space-y-3 border-t border-slate-100 pt-4 text-xs">
          <div>
            <dt className="font-semibold text-slate-400">Ubicación</dt>
            <dd className="mt-1 text-slate-700">
              {municipio}
              <br />
              {departamento}
            </dd>
          </div>
          <div>
            <dt className="font-semibold text-slate-400">Carácter</dt>
            <dd className="mt-1 text-slate-700">Oficial</dd>
          </div>
        </dl>
      </div>
    </aside>
  );
}
function Detalle({ datos, onClose }) {
  return (
    <Base
      titulo="Detalle de la institución"
      onClose={onClose}
      ancho="max-w-2xl"
    >
      {!datos ? (
        <p className="text-slate-500">Cargando detalle...</p>
      ) : (
        <div className="grid gap-4 text-sm sm:grid-cols-2">
          {[
            ["Nombre", datos.nombre],
            ["Código DANE", datos.codigoDane || "Sin registrar"],
            ["Departamento", datos.departamento],
            ["Municipio", datos.municipio],
            ["Tipo de zona", datos.tipoZona],
            ["Estado", estadoEtiqueta(datos.estado)],
            ["Dirección", datos.direccion || "Sin registrar"],
            ["Teléfono", datos.telefono || "Sin registrar"],
            [
              "Correo institucional",
              datos.correoInstitucional || "Sin registrar",
            ],
            ["Creado por", datos.creadoPor || "No disponible"],
            ["Actualizado por", datos.actualizadoPor || "No disponible"],
            ["Observaciones", datos.observaciones || "Sin observaciones"],
          ].map(([l, v]) => (
            <div key={l}>
              <p className="text-xs font-bold uppercase text-slate-400">{l}</p>
              <p className="mt-1 break-words text-slate-700">{v}</p>
            </div>
          ))}
        </div>
      )}
    </Base>
  );
}
function Acciones({ onClose, onClear, onSubmit, texto }) {
  return (
    <div className="flex flex-wrap justify-end gap-3 border-t border-slate-200 pt-4">
      <button
        type="button"
        onClick={onClose}
        className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold"
      >
        Cancelar
      </button>
      <button
        type="button"
        onClick={onClear}
        className="rounded-xl border border-slate-300 px-4 py-2 text-sm font-bold"
      >
        Limpiar filtros
      </button>
      <button
        type="button"
        onClick={onSubmit}
        className="rounded-xl bg-blue-800 px-4 py-2 text-sm font-bold text-white"
      >
        {texto}
      </button>
    </div>
  );
}
