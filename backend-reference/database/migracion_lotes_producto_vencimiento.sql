/* Ejecutar una sola vez en producción antes de publicar los servicios. */
ALTER TABLE InventarioLotes
    DROP INDEX uq_lote_producto,
    ADD UNIQUE KEY uq_lote_producto_vencimiento (idProducto, lote, fechaVencimiento);
