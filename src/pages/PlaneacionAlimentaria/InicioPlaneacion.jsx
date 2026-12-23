import { FaArrowRight, FaCalendarDays } from "react-icons/fa6";
import { useLocation } from "react-router";
import ProgramaCalendarioAlimentario from "./Programas/ProgramaCalendarioAlimentario";

export default function InicioPlaneacion({ onAbrirProgramas }) {
  const location = useLocation();
  if (/^\/planeacion\/programas\/[^/]+\/calendario$/.test(location.pathname)) return <ProgramaCalendarioAlimentario />;
  return (
    <div className="w-full p-4 sm:p-6 lg:p-8">
      <header className="border-b border-slate-200 pb-6">
        <p className="text-sm font-bold text-blue-800">{"PAE / Planeaci\u00f3n Alimentaria"}</p>
        <h1 className="mt-2 text-2xl font-black tracking-tight text-slate-900 sm:text-3xl">Inicio</h1>
        <p className="mt-2 text-sm leading-6 text-slate-600 sm:text-base">Gestiona tus programas y la configuración alimentaria desde un solo lugar.</p>
      </header>

      <section className="pt-6">
        <div className="mb-4">
          <h2 className="text-lg font-black text-slate-900">{"Administraci\u00f3n del m\u00f3dulo"}</h2>
          <p className="mt-1 text-sm text-slate-500">Configura los elementos disponibles para la planeación alimentaria.</p>
        </div>

        <div className="grid grid-cols-1 gap-4 md:grid-cols-2 xl:grid-cols-3">
          <article className="flex min-h-[220px] flex-col rounded-2xl border border-slate-200 bg-white p-5 shadow-sm transition-colors hover:border-blue-200 hover:bg-blue-50/30">
            <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-blue-50 text-blue-800">
              <FaCalendarDays className="text-lg" />
            </div>
            <h3 className="mt-5 text-lg font-black text-slate-900">Programas</h3>
            <p className="mt-2 text-sm leading-6 text-slate-600">Crea y administra programas anuales, fechas de vigencia y estados.</p>
            <button type="button" onClick={onAbrirProgramas} className="mt-auto inline-flex w-fit items-center gap-2 pt-5 text-sm font-bold text-blue-800 transition-colors hover:text-blue-950 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300 focus-visible:ring-offset-2">
              <span>Administrar programas</span>
              <FaArrowRight />
            </button>
          </article>
        </div>
      </section>
    </div>
  );
}
