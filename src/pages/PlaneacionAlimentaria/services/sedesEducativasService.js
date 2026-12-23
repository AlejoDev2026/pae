import { API_BASE } from "../../../constants";
const base=`${API_BASE}PlaneacionAlimentaria/SedesEducativas/`;
async function call(file,{method="GET",params,body,signal}={}){const u=new URL(base+file);Object.entries(params||{}).forEach(([k,v])=>v!==""&&v!=null&&u.searchParams.set(k,v));const r=await fetch(u,{method,signal,headers:{Authorization:`Bearer ${localStorage.getItem("st")||""}`,...(body?{"Content-Type":"application/json"}:{})},body:body?JSON.stringify(body):undefined});let j;try{j=await r.json()}catch{throw new Error("El servicio devolvio una respuesta no valida")}if(!r.ok||j.rpta!=="si")throw new Error(j.mensaje||"No fue posible procesar la solicitud");return j}
export const listarSedes=(p,s)=>call("PlaneacionSedesListar.php",{params:p,signal:s});
export const detalleSede=(id,s)=>call("PlaneacionSedesDetalle.php",{params:{idSede:id},signal:s});
export const historialSede=(id,s)=>call("PlaneacionSedesHistorial.php",{params:{idSede:id},signal:s});
export const catalogoSedes=(tipo,params={},s)=>call("PlaneacionSedesCatalogos.php",{params:{tipo,...params},signal:s});
export const crearSede=(d)=>call("PlaneacionSedesCrear.php",{method:"POST",body:d}); export const actualizarSede=(d)=>call("PlaneacionSedesActualizar.php",{method:"POST",body:d}); export const cambiarEstadoSede=(id,estado)=>call("PlaneacionSedesCambiarEstado.php",{method:"POST",body:{idSede:id,estado}}); export const cambiarInstitucionSede=(d)=>call("PlaneacionSedesCambiarInstitucion.php",{method:"POST",body:d});
export const validarImportacionSedes=(filas)=>call("PlaneacionSedesImportarValidar.php",{method:"POST",body:{filas}}); export const importarSedes=(filas)=>call("PlaneacionSedesImportar.php",{method:"POST",body:{filas}});
