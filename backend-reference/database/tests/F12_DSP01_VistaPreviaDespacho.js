// Pegar completo en F12 con sesión iniciada. Solo consulta servicios (POST de lectura).
// Reemplaza IDs si el programa/modalidad de prueba difieren. No inventa calendario ni coberturas.
(async () => {
  const programaId = 1;
  const modalidadId = 1;
  const token = localStorage.getItem('st') || '';
  const base = `${location.origin}/servicesPae/PlaneacionAlimentaria/Despachos/`;
  try {
    const inicial = await fetch(`${base}PlaneacionProgramaDespachosDatos.php?${new URLSearchParams({ programaId, modalidadId })}`, { headers: { Authorization: `Bearer ${token}` } });
    const datos = await inicial.json();
    if (!inicial.ok || datos.rpta !== 'si') throw new Error(datos.mensaje || 'No fue posible cargar los datos iniciales');
    const data = datos.data || {};
    const hoy = new Date().toISOString().slice(0, 10);
    const fecha = (data.calendario || []).map(x => x.fecha).filter(x => x >= hoy).sort()[0];
    const sede = (data.sedes || [])[0];
    if (!fecha || !sede) {
      console.warn('No se ejecutó la vista previa: no hay fecha futura programada o sedes vigentes locales.', { fecha, sede, data });
      return;
    }
    const cuerpo = { programaId, modalidadId, fechasConsumo: [fecha], fechaDespacho: fecha, sedeIds: [sede.sedeId] };
    const respuesta = await fetch(`${base}PlaneacionProgramaDespachosVistaPrevia.php`, { method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }, body: JSON.stringify(cuerpo) });
    const json = await respuesta.json(); const vista = json.data || {};
    const generalSinSede = (vista.consolidadoGeneral || []).every(x => !Object.prototype.hasOwnProperty.call(x, 'sedeId'));
    const clavesConsumo = (vista.consumosPorSede || []).every(x => typeof x.claveConsumo === 'string' && x.claveConsumo.length > 0);
    const trazabilidad = (vista.detallesNutricionales || []).every(x => typeof x.claveConsumo === 'string' && typeof x.clavePreparacion === 'string' && typeof x.factorBase === 'string' && x.factorBase !== '0.000000000');
    const preparacionesDirectas = (vista.preparaciones || []).every(x => typeof x.claveConsumo === 'string' && typeof x.clavePreparacion === 'string' && Number.isInteger(x.menuId) && Number.isInteger(x.menuModalidadId) && Number.isInteger(x.programaSedeJornadaModalidadGrupoId));
    const factorConsolidado = [...(vista.consolidadoPorSede || []), ...(vista.consolidadoGeneral || [])].every(x => typeof x.factorBase === 'string' && x.factorBase !== '0.000000000');
    const sinDuplicados = new Set((vista.consumosPorSede || []).map(x => x.claveConsumo)).size === (vista.consumosPorSede || []).length;
    const replica = await fetch(`${base}PlaneacionProgramaDespachosVistaPrevia.php`, { method: 'POST', headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` }, body: JSON.stringify(cuerpo) });
    const replicaJson = await replica.json();
    const hashDeterminista = vista.hashGeneracion === (replicaJson.data || {}).hashGeneracion;
    const valido = respuesta.ok && json.rpta === 'si' && typeof vista.vistaPreviaValida === 'boolean' && typeof vista.hashGeneracion === 'string' && vista.hashGeneracion.length === 64 && Array.isArray(vista.errores) && Array.isArray(vista.consolidadoGeneral) && generalSinSede && clavesConsumo && trazabilidad && preparacionesDirectas && factorConsolidado && sinDuplicados && hashDeterminista;
    console.table([{ http: respuesta.status, rpta: json.rpta, contratoValido: valido, generalSinSede, clavesConsumo, trazabilidad, preparacionesDirectas, factorConsolidado, sinDuplicados, hashDeterminista, vistaPreviaValida: vista.vistaPreviaValida, sedes: vista.totales?.sedes || 0, consumos: vista.consumosPorSede?.length || 0, detalles: vista.detallesNutricionales?.length || 0, productos: vista.totales?.productos || 0, errores: vista.errores?.length || 0, coincidencias: vista.coincidenciasDespachos?.length || 0, hash: vista.hashGeneracion || '', mensaje: json.mensaje || '' }]);
    console.log('Solicitud enviada:', cuerpo); console.log('Respuesta DSP-01:', json);
  } catch (error) { console.error('DSP-01 Vista previa falló:', error); }
})();
