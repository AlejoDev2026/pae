import { useEffect } from "react";

const margenVisible = 12;
const posicionesPorDialogo = new WeakMap();
const esMovil = () => window.innerWidth < 640 || window.matchMedia("(pointer: coarse)").matches;
const esControlInteractivo = (elemento) => elemento.closest("button, input, select, textarea, a, label, [contenteditable='true']");

export function useModalesArrastrables(selector) {
  useEffect(() => {
    if (typeof window === "undefined" || esMovil()) return undefined;
    const registrados = new Map();

    const registrar = (dialogo) => {
      if (registrados.has(dialogo)) return;
      const encabezado = dialogo.querySelector(":scope > header, :scope > div:first-child");
      if (!encabezado) return;
      let posicion = posicionesPorDialogo.get(dialogo) || { x: 0, y: 0 };
      let arrastre = null;
      const cursorAnterior = encabezado.style.cursor;
      encabezado.style.cursor = "grab";
      if (posicion.x || posicion.y) dialogo.style.transform = `translate(${posicion.x}px, ${posicion.y}px)`;

      const limitar = (izquierda, arriba, ancho, alto) => ({
        izquierda: Math.min(Math.max(margenVisible, izquierda), Math.max(margenVisible, window.innerWidth - ancho - margenVisible)),
        arriba: Math.min(Math.max(margenVisible, arriba), Math.max(margenVisible, window.innerHeight - alto - margenVisible)),
      });
      const alPresionar = (evento) => {
        if (evento.button !== 0 || esMovil() || esControlInteractivo(evento.target)) return;
        const rectangulo = dialogo.getBoundingClientRect();
        arrastre = { punteroId: evento.pointerId, x: evento.clientX, y: evento.clientY, rectangulo, posicion: { ...posicion } };
        encabezado.setPointerCapture?.(evento.pointerId); encabezado.style.cursor = "grabbing"; evento.preventDefault();
      };
      const alMover = (evento) => {
        if (!arrastre || evento.pointerId !== arrastre.punteroId) return;
        const limitado = limitar(arrastre.rectangulo.left + evento.clientX - arrastre.x, arrastre.rectangulo.top + evento.clientY - arrastre.y, arrastre.rectangulo.width, arrastre.rectangulo.height);
        posicion = { x: arrastre.posicion.x + limitado.izquierda - arrastre.rectangulo.left, y: arrastre.posicion.y + limitado.arriba - arrastre.rectangulo.top };
        posicionesPorDialogo.set(dialogo, posicion); dialogo.style.transform = `translate(${posicion.x}px, ${posicion.y}px)`;
      };
      const alSoltar = (evento) => {
        if (!arrastre || evento.pointerId !== arrastre.punteroId) return;
        encabezado.releasePointerCapture?.(evento.pointerId); encabezado.style.cursor = "grab"; arrastre = null;
      };
      const alRedimensionar = () => {
        const rectangulo = dialogo.getBoundingClientRect(); const limitado = limitar(rectangulo.left, rectangulo.top, rectangulo.width, rectangulo.height);
        posicion = { x: posicion.x + limitado.izquierda - rectangulo.left, y: posicion.y + limitado.arriba - rectangulo.top };
        posicionesPorDialogo.set(dialogo, posicion); dialogo.style.transform = `translate(${posicion.x}px, ${posicion.y}px)`;
      };
      encabezado.addEventListener("pointerdown", alPresionar); encabezado.addEventListener("pointermove", alMover); encabezado.addEventListener("pointerup", alSoltar); encabezado.addEventListener("pointercancel", alSoltar); window.addEventListener("resize", alRedimensionar);
      registrados.set(dialogo, () => {
        encabezado.removeEventListener("pointerdown", alPresionar); encabezado.removeEventListener("pointermove", alMover); encabezado.removeEventListener("pointerup", alSoltar); encabezado.removeEventListener("pointercancel", alSoltar); window.removeEventListener("resize", alRedimensionar); encabezado.style.cursor = cursorAnterior;
      });
    };

    document.querySelectorAll(selector).forEach(registrar);
    const observador = new MutationObserver(() => document.querySelectorAll(selector).forEach(registrar));
    observador.observe(document.body, { childList: true, subtree: true });
    return () => { observador.disconnect(); registrados.forEach((limpiar) => limpiar()); };
  }, [selector]);
}
