const pad = (valor) => String(valor).padStart(2, "0");
const fechaCivil = (anio, mes, dia) => new Date(anio, mes - 1, dia, 12);
const clave = (fecha) =>
  `${fecha.getFullYear()}-${pad(fecha.getMonth() + 1)}-${pad(fecha.getDate())}`;

function domingoPascua(anio) {
  const a = anio % 19;
  const b = Math.floor(anio / 100);
  const c = anio % 100;
  const d = Math.floor(b / 4);
  const e = b % 4;
  const f = Math.floor((b + 8) / 25);
  const g = Math.floor((b - f + 1) / 3);
  const h = (19 * a + b - d - g + 15) % 30;
  const i = Math.floor(c / 4);
  const k = c % 4;
  const l = (32 + 2 * e + 2 * i - h - k) % 7;
  const m = Math.floor((a + 11 * h + 22 * l) / 451);
  const mes = Math.floor((h + l - 7 * m + 114) / 31);
  const dia = ((h + l - 7 * m + 114) % 31) + 1;
  return fechaCivil(anio, mes, dia);
}

function sumarDias(fecha, dias) {
  return new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate() + dias, 12);
}

function lunesSiguiente(fecha) {
  const dias = (8 - fecha.getDay()) % 7;
  return sumarDias(fecha, dias);
}

function agregar(festivos, fecha, nombre) {
  festivos.set(clave(fecha), { fecha: clave(fecha), nombre });
}

const cache = new Map();

export function obtenerFestivosColombia(anio) {
  const year = Number(anio);
  if (!Number.isInteger(year) || year < 1583 || year > 9999) return [];
  if (cache.has(year)) return cache.get(year);

  const festivos = new Map();
  [
    [1, 1, "Año Nuevo"],
    [5, 1, "Día del Trabajo"],
    [7, 20, "Día de la Independencia"],
    [8, 7, "Batalla de Boyacá"],
    [12, 8, "Inmaculada Concepción"],
    [12, 25, "Navidad"],
  ].forEach(([mes, dia, nombre]) => agregar(festivos, fechaCivil(year, mes, dia), nombre));

  [
    [1, 6, "Día de los Reyes Magos"],
    [3, 19, "Día de San José"],
    [6, 29, "San Pedro y San Pablo"],
    [8, 15, "Asunción de la Virgen"],
    [10, 12, "Día de la Raza"],
    [11, 1, "Todos los Santos"],
    [11, 11, "Independencia de Cartagena"],
  ].forEach(([mes, dia, nombre]) =>
    agregar(festivos, lunesSiguiente(fechaCivil(year, mes, dia)), nombre),
  );

  const pascua = domingoPascua(year);
  agregar(festivos, sumarDias(pascua, -3), "Jueves Santo");
  agregar(festivos, sumarDias(pascua, -2), "Viernes Santo");
  agregar(festivos, lunesSiguiente(sumarDias(pascua, 39)), "Ascensión del Señor");
  agregar(festivos, lunesSiguiente(sumarDias(pascua, 60)), "Corpus Christi");
  agregar(festivos, lunesSiguiente(sumarDias(pascua, 68)), "Sagrado Corazón de Jesús");

  const resultado = [...festivos.values()].sort((a, b) => a.fecha.localeCompare(b.fecha));
  cache.set(year, resultado);
  return resultado;
}

export function obtenerFestivoColombia(fecha) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(String(fecha || ""))) return null;
  return obtenerFestivosColombia(Number(String(fecha).slice(0, 4))).find(
    (festivo) => festivo.fecha === fecha,
  ) || null;
}

export const esFestivoColombia = (fecha) => Boolean(obtenerFestivoColombia(fecha));
