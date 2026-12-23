import { createContext, useCallback, useContext, useMemo, useRef, useState } from "react";
import { listarModalidadesPrograma } from "../services/modalidadesService";
import { detallePrograma } from "../services/programasService";
import { establecerProgramaReferencia } from "../services/menusCiclosService";

const ProgramaContext = createContext(null);

export function ProgramaProvider({ children }) {
  const [registro, setRegistro] = useState(null);
  const solicitudes = useRef(new Map());
  const registroRef = useRef(null);
  const actualizar = useCallback((valor) => { registroRef.current = valor; establecerProgramaReferencia(valor); setRegistro(valor); }, []);

  const cargarPrograma = useCallback((idPrograma, { forzar = false } = {}) => {
    const id = Number(idPrograma);
    if (!id) return Promise.reject(new Error("El programa es requerido."));
    if (!forzar && registroRef.current?.id === id) return Promise.resolve(registroRef.current);
    if (!forzar && solicitudes.current.has(id)) return solicitudes.current.get(id);
    const solicitud = Promise.all([
      detallePrograma(id),
      listarModalidadesPrograma({ idPrograma: id }),
    ]).then(([detalle, modalidades]) => {
      const valor = { ...detalle.data, id, modalidades: modalidades.data || [] };
      actualizar(valor);
      return valor;
    }).finally(() => solicitudes.current.delete(id));
    solicitudes.current.set(id, solicitud);
    return solicitud;
  }, [actualizar]);

  const invalidarPrograma = useCallback((idPrograma) => {
    if (!idPrograma || Number(idPrograma) === registroRef.current?.id) actualizar(null);
  }, [actualizar]);
  const limpiarPrograma = useCallback(() => { solicitudes.current.clear(); actualizar(null); }, [actualizar]);
  const valor = useMemo(() => ({ programa: registro, cargarPrograma, invalidarPrograma, limpiarPrograma }), [registro, cargarPrograma, invalidarPrograma, limpiarPrograma]);
  return <ProgramaContext.Provider value={valor}>{children}</ProgramaContext.Provider>;
}

export function useProgramaContext() {
  const contexto = useContext(ProgramaContext);
  if (!contexto) throw new Error("useProgramaContext debe utilizarse dentro de ProgramaProvider.");
  return contexto;
}

export const fechaReferenciaPrograma = (programa, fecha = new Intl.DateTimeFormat("en-CA", { timeZone: "America/Bogota", year: "numeric", month: "2-digit", day: "2-digit" }).format(new Date())) => {
  if (programa?.fechaInicio && fecha < programa.fechaInicio) return programa.fechaInicio;
  if (programa?.fechaFin && fecha > programa.fechaFin) return programa.fechaFin;
  return fecha;
};
