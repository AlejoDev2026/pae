<?php
declare(strict_types=1);
require_once __DIR__ . '/../GruposBeneficiarios/PlaneacionProgramaModalidadGruposHelper.php';
require_once __DIR__ . '/../Programas/PlaneacionProgramaModalidadPreparacionesHelper.php';

function gramajesId($valor, string $nombre = 'identificador', int $maximo = 4294967295): int
{
    $texto = is_scalar($valor) ? programasTexto($valor) : '';
    if (!preg_match('/^[1-9][0-9]*$/', $texto) || strlen($texto) > strlen((string)$maximo) || (strlen($texto) === strlen((string)$maximo) && strcmp($texto, (string)$maximo) > 0)) programasFallar('El ' . $nombre . ' es inválido', 422, $nombre . '_invalido');
    return (int)$texto;
}
function gramajesCantidad($valor): ?string
{
    if ($valor === null) return null;
    if (!is_string($valor) && !is_int($valor)) programasFallar('La cantidad debe ser decimal o nula', 422, 'cantidad_invalida');
    $texto = programasTexto($valor);
    if (!preg_match('/^(?:0|[1-9][0-9]{0,10})(?:\.[0-9]{1,9})?$/', $texto)) programasFallar('La cantidad debe ser decimal no negativa, sin separadores ni notación científica', 422, 'cantidad_invalida');
    return gramajesDecimalNormalizado($texto);
}
function gramajesDecimalNormalizado(string $valor): string
{
    if (strpos($valor, '.') === false) return $valor;
    [$entero, $decimal] = explode('.', $valor, 2);
    $decimal = rtrim($decimal, '0');
    return $decimal === '' ? $entero : $entero . '.' . $decimal;
}
function gramajesValorRespuesta($valor): ?string { return $valor === null ? null : gramajesDecimalNormalizado((string)$valor); }
function gramajesProducto(int $id, bool $bloquear = false): array
{
    $fila = programasFila('SELECT p.id,p.codigo,p.descripcion,p.estado,g.estado grupoEstado,c.id categoriaId,e.codigo estadoCategoria,e.estado estadoCategoriaActivo FROM ProductosCatalogo p LEFT JOIN GruposProducto g ON g.id=p.idGrupo LEFT JOIN CategoriasProducto c ON c.id=g.idCategoria LEFT JOIN Estados e ON e.id=c.idEstado WHERE p.id=? LIMIT 1' . ($bloquear ? ' FOR UPDATE' : ''), 'i', [$id]);
    if (!$fila) programasFallar('El producto no existe', 404, 'producto_no_encontrado');
    $fila['operativo']=(int)$fila['estado']===1&&(int)$fila['grupoEstado']===1&&$fila['categoriaId']!==null&&(int)$fila['estadoCategoriaActivo']===1&&mb_strtoupper((string)$fila['estadoCategoria'],'UTF-8')==='ACTIVO'; return $fila;
}
function gramajesContexto(int $programaId, int $modalidadId, bool $bloquear = false): array
{
    $sql='SELECT ppm.id programaModalidadId,p.id programaId,p.codigo programaCodigo,p.nombre programaNombre,p.fechaInicio,p.fechaFin,m.id modalidadId,m.codigo modalidadCodigo,m.nombre modalidadNombre FROM PlaneacionProgramaModalidades ppm INNER JOIN PlaneacionProgramas p ON p.id=ppm.programaId AND p.estado=1 INNER JOIN PlaneacionModalidadesAlimentarias m ON m.id=ppm.modalidadId AND m.estado=1 WHERE ppm.programaId=? AND ppm.modalidadId=? AND ppm.estado=1 AND ppm.vigente=1 LIMIT 1'.($bloquear?' FOR UPDATE':'');
    $fila=programasFila($sql,'ii',[$programaId,$modalidadId]); if(!$fila)programasFallar('El programa y la modalidad no tienen un ciclo activo disponible',409,'ciclo_programa_modalidad_no_disponible');
    return ['programaModalidadId'=>(int)$fila['programaModalidadId'],'programaId'=>(int)$fila['programaId'],'programaCodigo'=>$fila['programaCodigo'],'programaNombre'=>$fila['programaNombre'],'modalidadId'=>(int)$fila['modalidadId'],'modalidadCodigo'=>$fila['modalidadCodigo'],'modalidadNombre'=>$fila['modalidadNombre'],'fechaInicio'=>$fila['fechaInicio'],'fechaFin'=>$fila['fechaFin']];
}
function gramajesGrupos(int $programaId, int $modalidadId, bool $bloquear = false): array
{
    $contexto=gramajesContexto($programaId,$modalidadId,$bloquear); $hoy=gruposConfiguracionHoy();
    $sql='SELECT c.id,c.grupoBeneficiarioId,c.grupoCodigo,c.grupoNombre,c.vigenciaDesde,c.vigenciaHasta FROM PlaneacionProgramaModalidadGruposBeneficiarios c INNER JOIN PlaneacionGruposBeneficiarios g ON g.id=c.grupoBeneficiarioId AND g.estado=1 WHERE c.programaModalidadId=? AND c.programaId=? AND c.modalidadId=? AND c.cancelada=0 AND c.estado=1 AND c.cerradoAt IS NULL AND (c.vigenciaHasta IS NULL OR c.vigenciaHasta>=?) ORDER BY c.grupoBeneficiarioId,c.vigenciaDesde,c.id'.($bloquear?' FOR UPDATE':'');
    $filas=programasConsultar($sql,'iiis',[$contexto['programaModalidadId'],$programaId,$modalidadId,$hoy]); $unicos=[];
    foreach($filas as $fila){$id=(int)$fila['grupoBeneficiarioId'];if(!isset($unicos[$id]))$unicos[$id]=['id'=>$id,'nombre'=>$fila['grupoNombre'],'codigo'=>$fila['grupoCodigo'],'configuracionId'=>(int)$fila['id'],'estadoConfiguracion'=>$hoy<$fila['vigenciaDesde']?'FUTURA':'ACTUAL'];}
    return array_values($unicos);
}
function gramajesPreparacion(int $id,bool $bloquear=false):array{$fila=programasFila('SELECT id,nombre,estado FROM PlaneacionPreparaciones WHERE id=? LIMIT 1'.($bloquear?' FOR UPDATE':''),'i',[$id]);if(!$fila)programasFallar('La preparación no existe',404,'preparacion_no_encontrada');return$fila;}
function gramajesUnidadProducto(int $id,bool $bloquear=false):?array{return programasFila('SELECT pug.productoId,pug.unidadMedidaId,u.codigo,u.nombre,u.simbolo,u.dimension,u.estado FROM PlaneacionProductosUnidadesGramaje pug INNER JOIN PlaneacionUnidadesMedida u ON u.id=pug.unidadMedidaId WHERE pug.productoId=? LIMIT 1'.($bloquear?' FOR UPDATE':''),'i',[$id]);}
function gramajesVinculoPreparacion(int $programaId,int $modalidadId,int $preparacionId,bool $bloquear=false):array{return pmpVinculo($programaId,$modalidadId,$preparacionId,$bloquear);}
function gramajesDimensionPresentacion(?string $texto): ?string {
    $texto = mb_strtoupper(trim((string)$texto), 'UTF-8');
    if ($texto === '') return null;
    $masa = preg_match('/(?:^|[^A-Z])(?:MG|GR|G|KG|KGS|LB|LBS|LIBRA|LIBRAS)(?:$|[^A-Z])/', $texto) === 1;
    $volumen = preg_match('/(?:^|[^A-Z])(?:ML|CC|L|LT|LTS|LITRO|LITROS)(?:$|[^A-Z])/', $texto) === 1;
    if ($masa === $volumen) return null;
    return $masa ? 'MASA' : 'VOLUMEN';
}
function gramajesDimensionInventario(?string $unidad): ?string {
    $unidad = mb_strtoupper(trim((string)$unidad), 'UTF-8');
    if (in_array($unidad, ['MG','G','GR','KG','LB'], true)) return 'MASA';
    if (in_array($unidad, ['ML','CC','L','LT'], true)) return 'VOLUMEN';
    if (in_array($unidad, ['UND','UNIDAD'], true)) return 'CANTIDAD';
    return null;
}
function gramajesSugerenciaUnidad(?string $presentacion, ?string $embalaje, ?string $unidadInventario): array {
    $dimensionComercial = gramajesDimensionPresentacion($presentacion . ' ' . $embalaje);
    $dimensionInventario = gramajesDimensionInventario($unidadInventario);
    $conflicto = $dimensionComercial !== null && $dimensionInventario !== null && $dimensionComercial !== $dimensionInventario && $dimensionInventario !== 'CANTIDAD';
    if ($conflicto) return ['dimensionComercial'=>$dimensionComercial,'dimensionInventario'=>$dimensionInventario,'sugerida'=>null,'origen'=>null,'conflicto'=>true];
    if ($dimensionComercial === 'MASA') return ['dimensionComercial'=>$dimensionComercial,'dimensionInventario'=>$dimensionInventario,'sugerida'=>'G','origen'=>'PRESENTACION_COMERCIAL','conflicto'=>false];
    if ($dimensionComercial === 'VOLUMEN') return ['dimensionComercial'=>$dimensionComercial,'dimensionInventario'=>$dimensionInventario,'sugerida'=>'ML','origen'=>'PRESENTACION_COMERCIAL','conflicto'=>false];
    if ($dimensionInventario === 'MASA') return ['dimensionComercial'=>null,'dimensionInventario'=>$dimensionInventario,'sugerida'=>'G','origen'=>'UNIDAD_INVENTARIO','conflicto'=>false];
    if ($dimensionInventario === 'VOLUMEN') return ['dimensionComercial'=>null,'dimensionInventario'=>$dimensionInventario,'sugerida'=>'ML','origen'=>'UNIDAD_INVENTARIO','conflicto'=>false];
    return ['dimensionComercial'=>$dimensionComercial,'dimensionInventario'=>$dimensionInventario,'sugerida'=>null,'origen'=>null,'conflicto'=>false];
}
function gramajesAsignarSugeridaSiDisponible(int $productoId, int $usuarioId): ?array {
    $fila = programasFila('SELECT eb.presentacion,eb.embalaje,pic.unidadBaseInventario FROM ProductosCatalogo p LEFT JOIN EmbalajeCatalogo eb ON eb.id=p.idEmbalaje LEFT JOIN ProductosInventarioConfig pic ON pic.idProducto=p.id AND pic.estado=1 WHERE p.id=? FOR UPDATE', 'i', [$productoId]);
    $sugerencia = gramajesSugerenciaUnidad($fila['presentacion'] ?? null, $fila['embalaje'] ?? null, $fila['unidadBaseInventario'] ?? null);
    if ($sugerencia['sugerida'] === null) return null;
    $unidad = programasFila('SELECT id,codigo,nombre,simbolo,dimension,estado FROM PlaneacionUnidadesMedida WHERE codigo=? FOR UPDATE', 's', [$sugerencia['sugerida']]);
    if (!$unidad || (int)$unidad['estado'] !== 1) return null;
    $existente = programasFila('SELECT unidadMedidaId FROM PlaneacionProductosUnidadesGramaje WHERE productoId=? FOR UPDATE', 'i', [$productoId]);
    if ($existente) {
        if ((int)$existente['unidadMedidaId'] !== (int)$unidad['id']) programasFallar('La unidad global fue configurada por otra solicitud', 409, 'unidad_global_conflicto');
    } else programasEjecutar('INSERT INTO PlaneacionProductosUnidadesGramaje(productoId,unidadMedidaId,createdBy,updatedBy,createdAt,updatedAt) VALUES(?,?,?,?,NOW(),NOW())', 'iiii', [$productoId, (int)$unidad['id'], $usuarioId, $usuarioId]);
    return $unidad;
}
?>
