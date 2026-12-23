import ExcelJS from "exceljs";
import { saveAs } from "file-saver";
import plantillaPesajeEntrada from "../../assets/formatos/F-LOG-03_Formato_Pesaje_Entrada_Materias_Primas.xlsx";

const FILA_INICIO_DETALLE = 11;
const CANTIDAD_FILAS_DETALLE_BASE = 11;
const FILA_TOTAL_BASE = 22;

const texto = (valor) => (valor === null || valor === undefined ? "" : String(valor));

const numero = (valor) => {
    const valorNumerico = Number(valor);
    return Number.isFinite(valorNumerico) ? valorNumerico : 0;
};

const formatearFecha = (valor) => {
    if (!valor) return "";

    const partes = texto(valor).slice(0, 10).split("-");
    if (partes.length === 3 && partes.every(Boolean)) {
        return `${partes[2]}/${partes[1]}/${partes[0]}`;
    }

    const fecha = new Date(valor);
    if (Number.isNaN(fecha.getTime())) return texto(valor);

    return `${String(fecha.getDate()).padStart(2, "0")}/${String(
        fecha.getMonth() + 1
    ).padStart(2, "0")}/${fecha.getFullYear()}`;
};

const agregarValorEtiqueta = (hoja, celda, etiqueta, valor) => {
    hoja.getCell(celda).value = valor ? `${etiqueta} ${valor}` : etiqueta;
};

const letraColumna = (columna) => {
    let resultado = "";
    let valor = columna;

    while (valor > 0) {
        const residuo = (valor - 1) % 26;
        resultado = String.fromCharCode(65 + residuo) + resultado;
        valor = Math.floor((valor - 1) / 26);
    }

    return resultado;
};

const copiarEstilo = (estilo) => JSON.parse(JSON.stringify(estilo || {}));

const BORDE_FIN0 = { style: "thin" };

const aplicarBordesDetalle = (hoja, fila) => {
    hoja.getCell(`A${fila}`).border = {
        left: BORDE_FIN0,
        right: BORDE_FIN0,
        top: BORDE_FIN0,
        bottom: BORDE_FIN0,
    };
    hoja.getCell(`B${fila}`).border = {
        left: BORDE_FIN0,
        top: BORDE_FIN0,
        bottom: BORDE_FIN0,
    };
    hoja.getCell(`C${fila}`).border = {
        right: BORDE_FIN0,
        top: BORDE_FIN0,
        bottom: BORDE_FIN0,
    };

    ["D", "E", "F", "G", "H"].forEach((columna) => {
        hoja.getCell(`${columna}${fila}`).border = {
            left: BORDE_FIN0,
            right: BORDE_FIN0,
            top: BORDE_FIN0,
            bottom: BORDE_FIN0,
        };
    });
};

const descombinarDesdeFila = (hoja, filaInicio) => {
    Object.keys(hoja._merges || {}).forEach((celdaInicial) => {
        const modelo = hoja._merges[celdaInicial]?.model;

        if (modelo && modelo.top >= filaInicio) {
            hoja.unMergeCells(
                `${letraColumna(modelo.left)}${modelo.top}:${letraColumna(
                    modelo.right
                )}${modelo.bottom}`
            );
        }
    });
};

const ocultarFilas = (hoja, filaInicio, cantidad) => {
    for (let indice = 0; indice < cantidad; indice += 1) {
        hoja.getRow(filaInicio + indice).hidden = true;
    }
};

export class ExcelFormatoPesajeEntradaExporter {
    static async exportar({ documento, detalles }) {
        const lineas = Array.isArray(detalles) ? detalles : [];

        if (!lineas.length) {
            throw new Error("No hay productos registrados para generar el formato de entrada.");
        }

        const respuestaPlantilla = await fetch(plantillaPesajeEntrada, {
            method: "GET",
            cache: "force-cache",
        });

        if (!respuestaPlantilla.ok) {
            throw new Error("No fue posible cargar la plantilla F-LOG-03.");
        }

        const libro = new ExcelJS.Workbook();
        await libro.xlsx.load(await respuestaPlantilla.arrayBuffer());

        const hoja = libro.worksheets[0];
        if (!hoja) {
            throw new Error("La plantilla F-LOG-03 no contiene una hoja para diligenciar.");
        }

        const estilosDetalle = {
            numero: copiarEstilo(hoja.getCell("A11").style),
            producto: copiarEstilo(hoja.getCell("B11").style),
            alergeno: copiarEstilo(hoja.getCell("D11").style),
            cantidad: copiarEstilo(hoja.getCell("E11").style),
            lote: copiarEstilo(hoja.getCell("F11").style),
            vencimiento: copiarEstilo(hoja.getCell("G11").style),
            contramuestra: copiarEstilo(hoja.getCell("H11").style),
        };
        const altoFilaDetalle = hoja.getRow(FILA_INICIO_DETALLE).height;

        // Lote y vencimiento pertenecen ahora a la misma línea del producto.
        descombinarDesdeFila(hoja, FILA_INICIO_DETALLE);

        const filasAdicionales = Math.max(
            0,
            lineas.length - CANTIDAD_FILAS_DETALLE_BASE
        );

        if (filasAdicionales > 0) {
            hoja.insertRows(
                FILA_TOTAL_BASE,
                Array.from({ length: filasAdicionales }, () => []),
                "i+"
            );
        } else if (lineas.length < CANTIDAD_FILAS_DETALLE_BASE) {
            ocultarFilas(
                hoja,
                FILA_INICIO_DETALLE + lineas.length,
                CANTIDAD_FILAS_DETALLE_BASE - lineas.length
            );
        }

        const filasDetalle = Array.from(
            { length: lineas.length },
            (_, indice) => FILA_INICIO_DETALLE + indice
        );
        const filaTotal = FILA_TOTAL_BASE + filasAdicionales;
        const filaObservaciones = filaTotal + 1;
        const filaLineaFirmas = filaTotal + 3;
        const filaRecibidoPor = filaTotal + 4;

        agregarValorEtiqueta(
            hoja,
            "A6",
            "Fecha:",
            formatearFecha(documento?.fechaDocumento)
        );
        agregarValorEtiqueta(
            hoja,
            "A8",
            "Proveedor:",
            texto(documento?.ordenCompra?.proveedor)
        );
        agregarValorEtiqueta(
            hoja,
            "G8",
            "OC:",
            texto(documento?.ordenCompra?.numero)
        );

        filasDetalle.forEach((fila, indice) => {
            const detalle = lineas[indice];
            const nombreProducto = texto(
                detalle?.producto || detalle?.descripcion || ""
            );
            const unidad = texto(detalle?.unidad || "");

            hoja.getRow(fila).height = altoFilaDetalle;
            hoja.mergeCells(`B${fila}:C${fila}`);
            hoja.getCell(`A${fila}`).style = copiarEstilo(estilosDetalle.numero);
            hoja.getCell(`B${fila}`).style = copiarEstilo(estilosDetalle.producto);
            hoja.getCell(`C${fila}`).style = copiarEstilo(estilosDetalle.producto);
            hoja.getCell(`D${fila}`).style = copiarEstilo(estilosDetalle.alergeno);
            hoja.getCell(`E${fila}`).style = copiarEstilo(estilosDetalle.cantidad);
            hoja.getCell(`F${fila}`).style = copiarEstilo(estilosDetalle.lote);
            hoja.getCell(`G${fila}`).style = copiarEstilo(estilosDetalle.vencimiento);
            hoja.getCell(`H${fila}`).style = copiarEstilo(
                estilosDetalle.contramuestra
            );
            aplicarBordesDetalle(hoja, fila);

            hoja.getCell(`A${fila}`).value = indice + 1;
            hoja.getCell(`B${fila}`).value = [nombreProducto, unidad]
                .filter(Boolean)
                .join(" ");
            hoja.getCell(`D${fila}`).value = "";
            hoja.getCell(`E${fila}`).value = numero(detalle?.cantidad);
            hoja.getCell(`F${fila}`).value = texto(detalle?.lote);
            hoja.getCell(`G${fila}`).value = formatearFecha(
                detalle?.fechaVencimiento
            );
            hoja.getCell(`H${fila}`).value = "";
        });

        hoja.mergeCells(`A${filaTotal}:H${filaTotal}`);
        hoja.mergeCells(
            `A${filaObservaciones}:H${filaObservaciones + 1}`
        );
        hoja.mergeCells(`A${filaLineaFirmas}:C${filaLineaFirmas}`);
        hoja.mergeCells(`G${filaLineaFirmas}:H${filaLineaFirmas}`);
        hoja.mergeCells(`A${filaRecibidoPor}:C${filaRecibidoPor}`);
        hoja.mergeCells(`G${filaRecibidoPor}:H${filaRecibidoPor}`);

        const totalCantidad = lineas.reduce(
            (total, detalle) => total + numero(detalle?.cantidad),
            0
        );

        agregarValorEtiqueta(
            hoja,
            `A${filaTotal}`,
            "PESO TOTAL RECIBIDO:",
            totalCantidad.toLocaleString("es-CO", {
                maximumFractionDigits: 3,
            })
        );
        agregarValorEtiqueta(
            hoja,
            `A${filaObservaciones}`,
            "Observaciones:",
            texto(documento?.observacion)
        );
        agregarValorEtiqueta(
            hoja,
            `A${filaRecibidoPor}`,
            "Recibido por:",
            texto(documento?.operador || documento?.usuarioRegistro)
        );

        hoja.pageSetup.printArea = `A1:H${filaRecibidoPor}`;

        const buffer = await libro.xlsx.writeBuffer();
        const consecutivo = texto(documento?.consecutivo || "Entrada")
            .replace(/[^a-zA-Z0-9_-]/g, "_")
            .replace(/_+/g, "_");

        saveAs(
            new Blob([buffer], {
                type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            }),
            `F-LOG-03_Pesaje_Entrada_${consecutivo}.xlsx`
        );
    }
}
