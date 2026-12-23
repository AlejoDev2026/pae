import { API_BASE } from "../../../constants";
const base=`${API_BASE}PlaneacionAlimentaria/Programas/`;
async function api(file,{method="GET",params,body,signal}={}){const u=new URL(base+file);Object.entries(params||{}).forEach(([k,v])=>{if(v!==""&&v!=null)u.searchParams.set(k,v);});const r=await fetch(u,{method,signal,headers:{Authorization:`Bearer ${localStorage.getItem("st")||""}`,...(body?{"Content-Type":"application/json"}:{})},body:body?JSON.stringify(body):undefined});let j;try{j=await r.json();}catch{throw new Error("El servicio devolvio una respuesta no valida");}if(!r.ok||j.rpta!=="si"){const e=new Error(j.mensaje||"No fue posible procesar la solicitud");e.data=j.data;e.tipoError=j.tipoError;throw e;}return j;}
export const listarRutas=(params,signal)=>api("PlaneacionRutasListar.php",{params,signal});
export const guardarRuta=(body)=>api("PlaneacionRutasGuardar.php",{method:"POST",body});
export const cambiarEstadoRuta=(body)=>api("PlaneacionRutasEstado.php",{method:"POST",body});
export const listarSedesRuta=(params,signal)=>api("PlaneacionRutasSedesListar.php",{params,signal});
export const asociarSedesRuta=(body)=>api("PlaneacionRutasSedesAsociar.php",{method:"POST",body});
export const trasladarSedesRuta=(body)=>api("PlaneacionRutasSedesTrasladar.php",{method:"POST",body});
export const retirarSedesRuta=(body)=>api("PlaneacionRutasSedesRetirar.php",{method:"POST",body});
