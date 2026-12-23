import { API_BASE } from "../../../constants";
const baseUrl = `${API_BASE}PlaneacionAlimentaria/Gramajes/`;
async function solicitar(archivo, { method = "GET", params, body, signal } = {}) { const url = new URL(`${baseUrl}${archivo}`); Object.entries(params || {}).forEach(([k,v])=>{if(v!==""&&v!==null&&v!==undefined)url.searchParams.set(k,String(v));}); const r=await fetch(url,{method,signal,headers:{Authorization:`Bearer ${localStorage.getItem("st")||""}`,...(body?{"Content-Type":"application/json"}:{})},body:body?JSON.stringify(body):undefined});let j;try{j=await r.json();}catch{throw new Error("El servicio devolvió una respuesta no válida.");}if(!r.ok||j.rpta!=="si"){const e=new Error(j.mensaje||"No fue posible procesar la solicitud.");e.status=r.status;e.tipoError=j.tipoError;throw e;}return j; }
export const matrizGramajes=(params,signal)=>solicitar("PlaneacionGramajesMatriz.php",{params,signal});
export const guardarGramajes=(datos)=>solicitar("PlaneacionGramajesGuardar.php",{method:"POST",body:datos});
export const verUnidadGlobal=(productoId,signal)=>solicitar("PlaneacionProductosUnidadesGramajeVer.php",{params:{productoId},signal});
export const guardarUnidadGlobal=(datos)=>solicitar("PlaneacionProductosUnidadesGramajeGuardar.php",{method:"POST",body:datos});
