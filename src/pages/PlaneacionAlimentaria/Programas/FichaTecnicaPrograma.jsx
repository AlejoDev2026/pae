import { useCallback, useEffect, useState } from "react";
import { FaArrowLeft, FaBuilding, FaCalendarDays, FaClipboardList, FaFileExcel, FaGear, FaSchool, FaTruckFast, FaUtensils } from "react-icons/fa6";
import { useNavigate, useParams } from "react-router";
import { listarInstitucionesPrograma } from "../services/programasService";
import { useProgramaContext } from "../context/ProgramaContext";

const fecha = (valor) => valor
  ? new Intl.DateTimeFormat("es-CO", { day: "2-digit", month: "short", year: "numeric" }).format(new Date(`${valor}T00:00:00`)).replace(".", "")
  : "-";

export default function FichaTecnicaPrograma() {
  const { idPrograma } = useParams();
  const navigate = useNavigate();
  const { programa: programaContexto, cargarPrograma } = useProgramaContext();
  const programa = Number(programaContexto?.id) === Number(idPrograma) ? programaContexto : null;
  const [instituciones, setInstituciones] = useState(null);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState("");

  const cargar = useCallback(async (signal) => {
    setCargando(true);
    setError("");
    try {
      const [, respuestaInstituciones] = await Promise.all([
        cargarPrograma(idPrograma),
        listarInstitucionesPrograma({ idPrograma }, signal),
      ]);
      if (!signal?.aborted) setInstituciones(respuestaInstituciones.data || []);
    } catch (e) {
      if (e.name !== "AbortError" && !signal?.aborted) setError(e.message || "No fue posible cargar la ficha técnica.");
    } finally {
      if (!signal?.aborted) setCargando(false);
    }
  }, [cargarPrograma, idPrograma]);

  useEffect(() => {
    const controller = new AbortController();
    cargar(controller.signal);
    return () => controller.abort();
  }, [cargar]);

  const volver = () => navigate("/planeacion/programas");
  if (cargando) return <FichaSkeleton onBack={volver} />;
  if (error || !programa) return <VistaMensaje texto={error || "El programa solicitado no existe."} error onBack={volver} />;

  const institucionesVinculadas = instituciones.filter((institucion) => institucion.vinculada);
  const sedesVinculadas = institucionesVinculadas.reduce((total, institucion) => total + Number(institucion.totalSedesVinculadas || 0), 0);

  return (
    <main className="min-h-0 w-full flex-1 overflow-y-auto overflow-x-hidden p-4 sm:p-6 lg:p-8">
      <article className="min-h-full w-full rounded-2xl bg-white p-5 shadow-lg sm:p-6">
        <header className="flex flex-col gap-3 border-b border-slate-100 pb-5 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wide text-blue-800">Planeación alimentaria</p>
            <h1 className="mt-1 text-xl font-bold text-slate-800">Ficha técnica del programa</h1>
            <p className="mt-1 text-sm text-slate-500">Resumen y accesos a la configuración del programa.</p>
          </div>
          <button type="button" onClick={volver} className="inline-flex items-center justify-center gap-2 self-start rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50">
            <FaArrowLeft />Volver al listado
          </button>
        </header>

        <section className="mt-5 rounded-2xl border border-blue-100 bg-blue-50 p-4 shadow-sm">
          <div className="flex flex-col justify-between gap-3 sm:flex-row">
            <div>
              <p className="font-mono text-xs font-bold text-blue-800">{programa.codigo}</p>
              <h2 className="mt-0.5 text-lg font-bold text-slate-800">{programa.nombre}</h2>
              <p className="mt-0.5 max-w-3xl text-sm text-slate-600">{programa.descripcion || "Sin descripción registrada."}</p>
            </div>
            <Estado configurado={Number(programa.estado) === 1} configuradoTexto="Activo" pendienteTexto="Inactivo" />
          </div>
          <dl className="mt-3 grid gap-3 border-t border-blue-100 pt-3 text-sm sm:grid-cols-2 lg:grid-cols-4">
            <Dato etiqueta="Año escolar" valor={programa.anioEscolar} />
            <Dato etiqueta="Fecha inicial" valor={fecha(programa.fechaInicio)} />
            <Dato etiqueta="Fecha final" valor={fecha(programa.fechaFin)} />
            <Dato etiqueta="Estado" valor={Number(programa.estado) === 1 ? "Activo" : "Inactivo"} />
          </dl>
        </section>

        <section className="mt-5 grid items-stretch gap-4 lg:grid-cols-[minmax(0,1.5fr)_minmax(0,1fr)_minmax(0,1fr)]">
          <Tarjeta tono="sky" icono={<FaSchool />} titulo="Instituciones y sedes" descripcion={`${institucionesVinculadas.length} instituciones vinculadas · ${sedesVinculadas} sedes vinculadas.`} estado={institucionesVinculadas.length > 0 && sedesVinculadas > 0} accion="Administrar" onClick={() => navigate(`/planeacion/programas/instituciones-sedes?idPrograma=${programa.id}&volver=ficha`)} accionIcono={<FaBuilding />} />
          <Tarjeta tono="indigo" icono={<FaCalendarDays />} titulo="Calendario alimentario" descripcion="Consulta mensual de menús programados y disponibilidad por modalidad." accion="Abrir calendario" onClick={() => navigate(`/planeacion/programas/${programa.id}/calendario`)} />
          <Tarjeta tono="amber" icono={<FaClipboardList />} titulo="Rutas de distribución" descripcion="Organización y asignación de sedes por ruta." accion="Administrar rutas" onClick={() => navigate(`/planeacion/programas/${programa.id}/rutas`)} />
        </section>

        <section className="mt-5 grid items-stretch gap-4 lg:grid-cols-2">
          <Tarjeta tono="indigo" icono={<FaUtensils />} titulo="Configuración alimentaria por sede" descripcion="Configura por sede las modalidades, los grupos de beneficiarios y las coberturas del programa." accion="Configurar por sede" onClick={() => navigate(`/planeacion/programas/${programa.id}/modalidades-grupos`)} />
          <Tarjeta tono="rose" icono={<FaUtensils />} titulo="Menús alimentarios" descripcion="Menús por modalidad con preparaciones e indicadores de configuración." accion="Administrar menús" onClick={() => navigate(`/planeacion/programas/${programa.id}/menus`)} />
          <Tarjeta tono="sky" icono={<FaFileExcel />} titulo="Carga de minutas" descripcion="Importación masiva de menús, preparaciones, ingredientes y gramajes mediante formato Excel." accion="Abrir carga" onClick={() => navigate(`/planeacion/programas/${programa.id}/minutas`)} />
          <Tarjeta tono="indigo" icono={<FaTruckFast />} titulo="Generar despacho" descripcion="Selecciona rutas, sedes y fechas de consumo para generar un despacho." accion="Generar despacho" onClick={() => navigate(`/planeacion/programas/${programa.id}/despachos/generar`)} />
        </section>
      </article>
    </main>
  );
}

function Dato({ etiqueta, valor }) {
  return <div><dt className="text-xs font-bold uppercase tracking-wide text-slate-400">{etiqueta}</dt><dd className="mt-1 font-semibold text-slate-700">{valor || "-"}</dd></div>;
}

function Estado({ configurado, configuradoTexto = "Configurado", pendienteTexto = "Pendiente" }) {
  return <span className={`h-fit shrink-0 rounded-full border px-3 py-1 text-xs font-bold ${configurado ? "border-emerald-200 bg-emerald-50 text-emerald-700" : "border-amber-200 bg-amber-50 text-amber-700"}`}>{configurado ? configuradoTexto : pendienteTexto}</span>;
}

function Tarjeta({ tono, icono, titulo, descripcion, estado, accion, onClick, accionIcono }) {
  const tonos = {
    sky: ["border-sky-100 bg-sky-50", "bg-sky-100 text-sky-800"],
    indigo: ["border-indigo-100 bg-indigo-50", "bg-indigo-100 text-indigo-800"],
    amber: ["border-amber-100 bg-amber-50", "bg-amber-100 text-amber-800"],
    rose: ["border-rose-100 bg-rose-50", "bg-rose-100 text-rose-800"],
  };
  const [superficie, iconoTono] = tonos[tono];
  return (
    <div className={`flex min-h-[190px] flex-col rounded-2xl border p-5 shadow-sm transition-shadow hover:shadow-md ${superficie}`}>
      <div className="flex items-start justify-between gap-3">
        <div className="flex items-start gap-3">
          <div className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${iconoTono}`}>{icono}</div>
          <div><h2 className="font-bold text-slate-800">{titulo}</h2><p className="mt-1 text-sm text-slate-600">{descripcion}</p></div>
        </div>
        {estado !== undefined && <Estado configurado={estado} />}
      </div>
      <div className="mt-auto flex justify-end pt-4">
        <button type="button" onClick={onClick} className="inline-flex h-9 items-center justify-center gap-2 rounded-lg bg-blue-800 px-4 text-sm font-semibold text-white transition-colors hover:bg-blue-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300">
          {accionIcono || <FaGear />}{accion}
        </button>
      </div>
    </div>
  );
}

function FichaSkeleton({ onBack }) {
  return <main className="min-h-0 w-full flex-1 overflow-y-auto overflow-x-hidden p-4 sm:p-6 lg:p-8"><article className="min-h-full rounded-2xl bg-white p-5 shadow-lg sm:p-6"><header className="flex items-center justify-between border-b border-slate-100 pb-5"><div className="space-y-2"><Skeleton clase="h-3 w-28" /><Skeleton clase="h-6 w-64" /><Skeleton clase="h-4 w-80" /></div><button type="button" onClick={onBack} className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold text-slate-700">Volver al listado</button></header><Skeleton clase="mt-5 h-40 w-full" /><div className="mt-5 grid gap-4 lg:grid-cols-3"><Skeleton clase="h-48 w-full" /><Skeleton clase="h-48 w-full" /><Skeleton clase="h-48 w-full" /></div><div className="mt-5 grid gap-4 lg:grid-cols-2"><Skeleton clase="h-48 w-full" /><Skeleton clase="h-48 w-full" /></div></article></main>;
}

function Skeleton({ clase }) { return <span className={`block animate-pulse rounded-xl bg-slate-200/70 ${clase}`} />; }
function VistaMensaje({ texto, error, onBack }) { return <main className="min-h-0 w-full flex-1 overflow-y-auto p-4 sm:p-6 lg:p-8"><article className="min-h-full rounded-2xl bg-white p-10 text-center shadow-lg"><p className={error ? "text-red-700" : "text-slate-500"}>{texto}</p><button type="button" onClick={onBack} className="mt-4 rounded-lg border border-slate-300 px-4 py-2 text-sm font-semibold text-slate-700">Volver al listado</button></article></main>; }
