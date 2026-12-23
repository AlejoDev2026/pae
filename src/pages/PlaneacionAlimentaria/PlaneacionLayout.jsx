import { createElement, useEffect, useState } from "react";
import { useLocation, useNavigate, useParams } from "react-router";
import { FaArrowLeft, FaBars, FaBuilding, FaChevronDown, FaClipboardList, FaFolderOpen, FaHouse, FaLeaf, FaRightFromBracket, FaRulerCombined, FaSchool, FaUsers, FaUtensils } from "react-icons/fa6";
import { IoClose } from "react-icons/io5";
import logo from "../../assets/logoPae.png";
import InicioPlaneacion from "./InicioPlaneacion";
import Programas from "./Programas/Programas";
import Territorios from "./Territorios/Territorios";
import InstitucionesEducativas from "./InstitucionesEducativas/InstitucionesEducativas";
import SedesEducativas from "./SedesEducativas/SedesEducativas";
import ProgramaInstitucionesSedes from "./Programas/ProgramaInstitucionesSedes";
import FichaTecnicaPrograma from "./Programas/FichaTecnicaPrograma";
import ProgramaCalendarioAlimentario from "./Programas/ProgramaCalendarioAlimentario";
import ProgramaPreparaciones from "./Programas/ProgramaPreparaciones";
import ProgramaPreparacionGramajes from "./Programas/ProgramaPreparacionGramajes";
import ProgramaMenus from "./Programas/ProgramaMenus";
import ProgramaSedesModalidadesGrupos from "./Programas/ProgramaSedesModalidadesGrupos";
import MenuPreparacionesConfiguracion from "./Programas/MenuPreparacionesConfiguracion";
import ModalidadesAlimentarias from "./Modalidades/ModalidadesAlimentarias";
import GruposBeneficiarios from "./GruposBeneficiarios/GruposBeneficiarios";
import UnidadesMedida from "./UnidadesMedida/UnidadesMedida";
import Preparaciones from "./Preparaciones/Preparaciones";
import CoberturasListado from "./Coberturas/CoberturasListado";
import CoberturasSedeDetalle from "./Coberturas/CoberturasSedeDetalle";
import ProgramaRutasDistribucion from "./Programas/ProgramaRutasDistribucion";
import ProgramaCargaMinutas from "./Programas/ProgramaCargaMinutas";
import ProgramaGenerarDespacho from "./Programas/ProgramaGenerarDespacho";
import { useModalesArrastrables } from "./hooks/useModalesArrastrables";
import { ProgramaProvider, useProgramaContext } from "./context/ProgramaContext";

const categorias = [
  { id: "territorial", etiqueta: "Gestión territorial", icono: FaFolderOpen, opciones: [{ etiqueta: "Departamentos", ruta: "/planeacion/departamentos", icono: FaFolderOpen }, { etiqueta: "Municipios", ruta: "/planeacion/municipios", icono: FaBuilding }] },
  { id: "educativa", etiqueta: "Gestión educativa", icono: FaSchool, opciones: [{ etiqueta: "Instituciones educativas", ruta: "/planeacion/instituciones-educativas", icono: FaSchool }, { etiqueta: "Sedes educativas", ruta: "/planeacion/sedes-educativas", icono: FaBuilding }] },
  { id: "alimentaria", etiqueta: "Configuración alimentaria", icono: FaUtensils, opciones: [{ etiqueta: "Modalidades alimentarias", ruta: "/planeacion/modalidades-alimentarias", icono: FaUtensils }, { etiqueta: "Grupos de beneficiarios", ruta: "/planeacion/grupos-beneficiarios", icono: FaUsers }, { etiqueta: "Unidades de medida", ruta: "/planeacion/unidades-medida", icono: FaRulerCombined }, { etiqueta: "Preparaciones alimentarias", ruta: "/planeacion/preparaciones", icono: FaLeaf }] },
];
const categoriaDeRuta = (ruta) => categorias.find((categoria) => categoria.opciones.some((opcion) => opcion.ruta === ruta))?.id || null;

function CategoriaSidebar({ categoria, abierta, rutaActual, alAlternar, alNavegar }) {
  const activa = categoria.opciones.some((opcion) => opcion.ruta === rutaActual);
  const IconoCategoria = categoria.icono;
  return <li className="mt-1"><button type="button" onClick={() => alAlternar(categoria.id)} className={`group flex w-full items-center justify-between rounded-xl border px-2.5 py-2 text-sm font-bold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300 ${activa ? "border-blue-100 bg-blue-50 text-blue-800" : abierta ? "border-slate-200 bg-white text-slate-800 shadow-sm" : "border-transparent bg-white/70 text-slate-600 hover:bg-[#DBEAFE]"}`}><span className="flex min-w-0 items-center gap-2"><span className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-lg text-[13px] ${activa ? "bg-blue-800 text-white" : abierta ? "bg-blue-50 text-blue-800" : "bg-white text-blue-800 shadow-sm"}`}>{createElement(IconoCategoria)}</span>{categoria.etiqueta}</span><FaChevronDown className={`shrink-0 text-[10px] transition-transform duration-300 ${abierta ? "rotate-180" : ""}`} /></button><div className={`overflow-hidden transition-all duration-300 ease-in-out ${abierta ? "mt-2 max-h-60 opacity-100" : "max-h-0 opacity-0"}`}><ul className="ml-1 flex flex-col gap-1 border-l border-slate-200 pl-2">{categoria.opciones.map(({ etiqueta, ruta, icono: Icono }) => <li key={ruta}><button type="button" onClick={() => alNavegar(ruta)} className={`flex w-full items-center gap-2 rounded-lg px-2 py-2 text-left text-[12px] font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300 ${rutaActual === ruta ? "bg-blue-800 text-white shadow-sm" : "text-slate-700 hover:bg-[#DBEAFE]"}`}><span className={`flex h-7 w-7 items-center justify-center rounded-lg ${rutaActual === ruta ? "bg-white/15" : "bg-white text-blue-800 shadow-sm"}`}>{createElement(Icono)}</span>{etiqueta}</button></li>)}</ul></div></li>;
}

function ConPrograma({ children }) {
  const { idPrograma } = useParams();
  const { programa, cargarPrograma } = useProgramaContext();
  const [error, setError] = useState("");
  useEffect(() => { cargarPrograma(idPrograma).catch((e) => setError(e.message || "No fue posible cargar el programa.")); }, [idPrograma, cargarPrograma]);
  if (error) return <main className="p-6 text-sm text-red-700">{error}</main>;
  if (Number(programa?.id) !== Number(idPrograma)) return <main className="p-6 text-sm text-slate-500">Cargando contexto del programa…</main>;
  return children;
}

export default function PlaneacionLayout({ onVolverGestion, onCerrarSesion }) {
  const navigate = useNavigate();
  const location = useLocation();
  const [menuAbierto, setMenuAbierto] = useState(false);
  const categoriaActual = categoriaDeRuta(location.pathname);
  const [categoriaAbierta, setCategoriaAbierta] = useState(categoriaActual);
  const [idProgramaTerritorial, setIdProgramaTerritorial] = useState("");
  useModalesArrastrables('[role="dialog"][aria-modal="true"], div.fixed.inset-0 > section');
  useEffect(() => {
    // Sincroniza la categoría visual al entrar por una ruta directa.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (categoriaActual) setCategoriaAbierta(categoriaActual);
  }, [categoriaActual]);

  const navegar = (ruta) => {
    const categoria = categoriaDeRuta(ruta);
    if (categoria) setCategoriaAbierta(categoria);
    navigate(ruta);
    setMenuAbierto(false);
  };

  return (
    <ProgramaProvider>
    <main className="flex h-screen min-h-0 w-full overflow-hidden bg-slate-100">
      {menuAbierto && <button type="button" aria-label={"Cerrar men\u00fa"} onClick={() => setMenuAbierto(false)} className="fixed inset-0 z-40 bg-slate-950/40 lg:hidden" />}

      <aside className={`fixed inset-y-0 left-0 z-50 flex w-[88vw] max-w-[260px] flex-col border-r border-slate-200 bg-[#EFF4FA] shadow-xl transition-transform lg:static lg:h-screen lg:w-[260px] lg:max-w-[260px] lg:translate-x-0 lg:shadow-none ${menuAbierto ? "translate-x-0" : "-translate-x-full"}`}>
        <div className="flex h-[88px] shrink-0 items-center justify-between gap-3 border-b border-slate-200 bg-white px-5">
          <div className="flex min-w-0 items-center gap-3">
            <div className="flex h-11 w-11 shrink-0 items-center justify-center overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">
              <img src={logo} alt="Logo PAE" className="h-9 w-9 object-contain" />
            </div>
            <div className="min-w-0">
              <p className="whitespace-nowrap text-[14px] font-black leading-tight tracking-tight text-slate-800">{"Planeaci\u00f3n Alimentaria"}</p>
              <p className="text-xs font-semibold text-slate-500">Espacio de trabajo PAE</p>
            </div>
          </div>
          <button type="button" onClick={() => setMenuAbierto(false)} className="flex h-9 w-9 items-center justify-center rounded-xl border border-slate-300 text-slate-700 lg:hidden"><IoClose className="text-xl" /></button>
        </div>

        <div className="flex-1 overflow-y-auto px-4 py-4">
          <button type="button" onClick={onVolverGestion} className="mb-4 flex h-11 w-full items-center gap-3 rounded-xl border border-blue-200 bg-[#DBEAFE] px-3 text-[13px] font-bold tracking-tight text-blue-800 transition-colors hover:bg-blue-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300">
            <FaArrowLeft /> <span className="whitespace-nowrap">{"Volver a Gestión PAE"}</span>
          </button>
          <nav aria-label={"Navegación de Planeación Alimentaria"}>
            <ul className="flex flex-col gap-2">
              <li><button type="button" onClick={() => navegar("/planeacion")} className={`flex h-11 w-full items-center gap-3 rounded-xl px-3 text-left text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300 ${location.pathname === "/planeacion" ? "bg-blue-800 text-white shadow-sm" : "text-slate-700 hover:bg-[#DBEAFE]"}`}><span className={`flex h-8 w-8 items-center justify-center rounded-lg ${location.pathname === "/planeacion" ? "bg-white/15" : "bg-white text-blue-800 shadow-sm"}`}><FaHouse /></span>Inicio</button></li>
              <li><button type="button" onClick={() => navegar("/planeacion/programas")} className={`flex h-11 w-full items-center gap-3 rounded-xl px-3 text-left text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-300 ${location.pathname.startsWith("/planeacion/programas") ? "bg-blue-800 text-white shadow-sm" : "text-slate-700 hover:bg-[#DBEAFE]"}`}><span className={`flex h-8 w-8 items-center justify-center rounded-lg ${location.pathname.startsWith("/planeacion/programas") ? "bg-white/15" : "bg-white text-blue-800 shadow-sm"}`}><FaClipboardList /></span>Programas</button></li>
              {categorias.map((categoria) => <CategoriaSidebar key={categoria.id} categoria={categoria} abierta={categoriaAbierta === categoria.id} rutaActual={location.pathname} alAlternar={(id) => setCategoriaAbierta((actual) => actual === id ? null : id)} alNavegar={navegar} />)}
            </ul>
          </nav>
        </div>

        <div className="border-t border-slate-200 p-4">
          <button type="button" onClick={onCerrarSesion} className="flex h-11 w-full items-center justify-center gap-2 rounded-xl border border-red-200 bg-red-50 font-bold text-red-700 transition-colors hover:bg-red-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-200"><FaRightFromBracket />{"Cerrar sesi\u00f3n"}</button>
        </div>
      </aside>

      <section className="planeacion-contenido flex min-h-0 min-w-0 flex-1 flex-col overflow-hidden">
        <header className="flex h-16 items-center justify-between border-b border-slate-200 bg-white px-4 sm:px-6 lg:hidden">
          <button type="button" onClick={() => setMenuAbierto(true)} className="flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 text-slate-700"><FaBars /></button>
          <p className="text-sm font-black text-slate-800">{"Planeaci\u00f3n Alimentaria"}</p>
          <span className="w-10" />
        </header>
        {location.pathname === "/planeacion/programas/instituciones-sedes" ? <ProgramaInstitucionesSedes /> : /^\/planeacion\/programas\/[^/]+\/minutas$/.test(location.pathname) ? <ConPrograma><ProgramaCargaMinutas /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/despachos\/generar$/.test(location.pathname) ? <ConPrograma><ProgramaGenerarDespacho /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/modalidades-grupos$/.test(location.pathname) ? <ConPrograma><ProgramaSedesModalidadesGrupos /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/rutas$/.test(location.pathname) ? <ConPrograma><ProgramaRutasDistribucion /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/calendario$/.test(location.pathname) ? <ConPrograma><ProgramaCalendarioAlimentario /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/menus\/[^/]+\/preparaciones$/.test(location.pathname) ? <ConPrograma><MenuPreparacionesConfiguracion /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/preparaciones\/[^/]+\/[^/]+$/.test(location.pathname) ? <ConPrograma><ProgramaPreparacionGramajes /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/preparaciones$/.test(location.pathname) ? <ConPrograma><ProgramaPreparaciones /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/menus$/.test(location.pathname) ? <ConPrograma><ProgramaMenus /></ConPrograma> : /^\/planeacion\/programas\/[^/]+\/coberturas\/sedes\/[^/]+$/.test(location.pathname) ? <CoberturasSedeDetalle /> : /^\/planeacion\/programas\/[^/]+\/coberturas$/.test(location.pathname) ? <CoberturasListado /> : location.pathname.startsWith("/planeacion/programas/ficha/") ? <ConPrograma><FichaTecnicaPrograma /></ConPrograma> : location.pathname === "/planeacion/programas" ? <Programas /> : location.pathname === "/planeacion/departamentos" ? <Territorios tipo="departamentos" idPrograma={idProgramaTerritorial} setIdPrograma={setIdProgramaTerritorial} /> : location.pathname === "/planeacion/municipios" ? <Territorios tipo="municipios" idPrograma={idProgramaTerritorial} setIdPrograma={setIdProgramaTerritorial} /> : location.pathname === "/planeacion/instituciones-educativas" ? <InstitucionesEducativas /> : location.pathname === "/planeacion/sedes-educativas" ? <SedesEducativas /> : location.pathname === "/planeacion/modalidades-alimentarias" ? <ModalidadesAlimentarias /> : location.pathname === "/planeacion/grupos-beneficiarios" ? <GruposBeneficiarios /> : location.pathname === "/planeacion/unidades-medida" ? <UnidadesMedida /> : location.pathname === "/planeacion/preparaciones" ? <Preparaciones /> : <InicioPlaneacion onAbrirProgramas={() => navegar("/planeacion/programas")} />}
      </section>
    </main>
    </ProgramaProvider>
  );
}
