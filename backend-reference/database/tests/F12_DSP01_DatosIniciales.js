// Pegar completo en la consola F12 con una sesión iniciada.
// Reemplazar los dos IDs por una relación activa real. Solo ejecuta GET.
(async () => {
  const programaId = 1;
  const modalidadId = 1;
  const token = localStorage.getItem('st') || '';
  const url = new URL(`${location.origin}/servicesPae/PlaneacionAlimentaria/Despachos/PlaneacionProgramaDespachosDatos.php`);
  url.search = new URLSearchParams({ programaId, modalidadId });
  try {
    const respuesta = await fetch(url, { headers: { Authorization: `Bearer ${token}` } });
    const json = await respuesta.json();
    const data = json.data || {};
    const configuracion = data.configuracionesSede?.[0] || null;
    const camposGrupo = !configuracion || ['programaModalidadGrupoId', 'programaModalidadId', 'gradoMinimo', 'gradoMaximo', 'jornadaCodigo'].every(campo => Object.prototype.hasOwnProperty.call(configuracion, campo));
    const valido = respuesta.ok && json.rpta === 'si' && Number.isInteger(data.programa?.anioEscolar) && Array.isArray(data.modalidades) && Array.isArray(data.rutas) && Array.isArray(data.sedes) && Array.isArray(data.configuracionesSede) && Array.isArray(data.calendario) && camposGrupo;
    console.table([{ http: respuesta.status, rpta: json.rpta, valido, anioEscolar: data.programa?.anioEscolar, modalidades: data.modalidades?.length || 0, rutas: data.rutas?.length || 0, sedes: data.sedes?.length || 0, sinRuta: data.sedesSinRutaIds?.length || 0, ambiguas: data.asociacionesRutaAmbiguas?.length || 0, configuraciones: data.configuracionesSede?.length || 0, camposGrupo, fechasMenu: data.calendario?.length || 0, mensaje: json.mensaje || '' }]);
    console.log(json);
  } catch (error) {
    console.error('DSP-01 Datos iniciales falló:', error);
  }
})();
