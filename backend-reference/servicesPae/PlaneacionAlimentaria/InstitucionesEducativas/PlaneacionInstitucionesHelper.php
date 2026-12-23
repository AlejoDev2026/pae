<?php
declare(strict_types=1);
require_once __DIR__ . '/../Programas/PlaneacionProgramasHelper.php';

function institucionesId(string $nombre): int
{
    $valor = programasTexto(programasParametro($nombre, ''));
    if (!preg_match('/^[1-9][0-9]*$/', $valor)) programasFallar('El parametro ' . $nombre . ' es obligatorio y debe ser valido', 422, 'parametro_invalido');
    return (int)$valor;
}

function institucionesValidarDatos(array $entrada): array
{
    $nombre = programasTexto($entrada['nombre'] ?? '');
    $codigoDane = preg_replace('/\s+/', '', programasTexto($entrada['codigoDane'] ?? ''));
    $departamentoId = institucionesIdEntrada($entrada['departamentoId'] ?? '', 'departamento');
    $municipioId = institucionesIdEntrada($entrada['municipioId'] ?? '', 'municipio');
    $tipoZona = strtoupper(programasTexto($entrada['tipoZona'] ?? ''));
    $direccion = programasTexto($entrada['direccion'] ?? '');
    $telefono = programasTexto($entrada['telefono'] ?? '');
    $correoInstitucional = strtolower(programasTexto($entrada['correoInstitucional'] ?? ''));
    $observaciones = programasTexto($entrada['observaciones'] ?? '');
    $estado = isset($entrada['estado']) ? (int)$entrada['estado'] : 1;

    if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 200) programasFallar('El nombre es obligatorio y debe tener maximo 200 caracteres', 422, 'nombre_invalido');
    if (mb_strlen($codigoDane, 'UTF-8') > 50) programasFallar('El código DANE supera el límite permitido', 422, 'codigo_dane_invalido');
    if (!in_array($tipoZona, ['RURAL', 'URBANO'], true)) programasFallar('El tipo de zona debe ser RURAL o URBANO', 422, 'tipo_zona_invalido');
    if (mb_strlen($direccion, 'UTF-8') > 250) programasFallar('La direccion supera el limite permitido', 422, 'direccion_invalida');
    if (mb_strlen($telefono, 'UTF-8') > 40) programasFallar('El telefono supera el limite permitido', 422, 'telefono_invalido');
    if ($correoInstitucional !== '' && (!filter_var($correoInstitucional, FILTER_VALIDATE_EMAIL) || mb_strlen($correoInstitucional, 'UTF-8') > 160)) programasFallar('El correo institucional no es valido', 422, 'correo_invalido');
    if (mb_strlen($observaciones, 'UTF-8') > 5000) programasFallar('Las observaciones superan el limite permitido', 422, 'observaciones_invalidas');
    if (!in_array($estado, [0, 1], true)) programasFallar('El estado no es valido', 422, 'estado_invalido');

    $municipio = programasFila('SELECT m.id FROM PlaneacionMunicipios m INNER JOIN PlaneacionDepartamentos d ON d.id = m.departamentoId WHERE m.id = ? AND d.id = ? LIMIT 1', 'ii', [$municipioId, $departamentoId]);
    if (!$municipio) programasFallar('El municipio no pertenece al departamento seleccionado', 422, 'municipio_departamento_invalido');

    return compact('nombre', 'codigoDane', 'departamentoId', 'municipioId', 'tipoZona', 'direccion', 'telefono', 'correoInstitucional', 'observaciones', 'estado');
}

function institucionesIdEntrada($valor, string $campo): int
{
    $texto = programasTexto($valor);
    if (!preg_match('/^[1-9][0-9]*$/', $texto)) programasFallar('El ' . $campo . ' es obligatorio', 422, $campo . '_invalido');
    return (int)$texto;
}

function institucionesNormalizar(string $valor): string
{
    $valor = preg_replace('/\s+/u', ' ', trim($valor));
    return mb_strtoupper(strtr($valor, ['Á'=>'A','É'=>'E','Í'=>'I','Ó'=>'O','Ú'=>'U','Ü'=>'U','Ñ'=>'N','á'=>'a','é'=>'e','í'=>'i','ó'=>'o','ú'=>'u','ü'=>'u','ñ'=>'n']), 'UTF-8');
}

function institucionesValidarFilasImportacion(array $filas): array
{
    $municipios = []; foreach (programasConsultar('SELECT id,codigoDane,nombre FROM PlaneacionMunicipios') as $m) $municipios[$m['codigoDane']] = $m;
    $porDane = []; $porMunicipio = []; foreach (programasConsultar('SELECT i.id,i.codigoDane,i.nombre,i.municipioId,m.codigoDane codigoMunicipioDane,m.nombre municipio FROM PlaneacionInstitucionesEducativas i INNER JOIN PlaneacionMunicipios m ON m.id=i.municipioId') as $i) { if ($i['codigoDane']) $porDane[$i['codigoDane']] = $i; $porMunicipio[(int)$i['municipioId']][] = $i; }
    $vistosDane = []; $vistosNombre = []; $respuesta = [];
    foreach ($filas as $indice => $origen) {
        $filaExcel = (int)($origen['filaExcel'] ?? $indice + 2); $nombre = programasTexto($origen['nombre'] ?? ''); $codigoMunicipioDane = preg_replace('/\s+/', '', programasTexto($origen['codigoMunicipioDane'] ?? '')); $codigoDane = preg_replace('/\s+/', '', programasTexto($origen['codigoDane'] ?? '')); $tipoZona = strtoupper(programasTexto($origen['tipoZona'] ?? '')); $direccion = programasTexto($origen['direccion'] ?? ''); $telefono = programasTexto($origen['telefono'] ?? ''); $correoInstitucional = strtolower(programasTexto($origen['correoInstitucional'] ?? '')); $observaciones = programasTexto($origen['observaciones'] ?? '');
        $errores = []; $estado = 'NUEVO'; $municipio = $municipios[$codigoMunicipioDane] ?? null;
        if ($nombre === '' || mb_strlen($nombre, 'UTF-8') > 200) { $errores[] = 'Nombre obligatorio o superior a 200 caracteres'; $estado = 'ERROR'; }
        if ($codigoMunicipioDane === '' || !preg_match('/^[0-9]{5}$/', $codigoMunicipioDane)) { $errores[] = 'Código DANE municipal inválido'; $estado = 'ERROR'; } elseif (!$municipio) { $errores[] = 'Municipio no identificado en el catálogo'; $estado = 'REVISAR'; }
        if (mb_strlen($codigoDane, 'UTF-8') > 50) { $errores[] = 'Código DANE institucional superior a 50 caracteres'; $estado = 'ERROR'; }
        if ($tipoZona !== '' && !in_array($tipoZona, ['RURAL','URBANO'], true)) { $errores[] = 'La zona debe ser URBANO o RURAL'; $estado = 'ERROR'; }
        if ($tipoZona === '') { $errores[] = 'Selecciona la zona antes de importar'; $estado = 'ERROR'; }
        if ($direccion !== '' && mb_strlen($direccion, 'UTF-8') > 250) { $errores[] = 'Dirección superior a 250 caracteres'; $estado = 'ERROR'; }
        if ($telefono !== '' && mb_strlen($telefono, 'UTF-8') > 40) { $errores[] = 'Teléfono superior a 40 caracteres'; $estado = 'ERROR'; }
        if ($correoInstitucional !== '' && (!filter_var($correoInstitucional, FILTER_VALIDATE_EMAIL) || mb_strlen($correoInstitucional, 'UTF-8') > 160)) { $errores[] = 'Correo institucional inválido'; $estado = 'ERROR'; }
        if ($observaciones !== '' && mb_strlen($observaciones, 'UTF-8') > 5000) { $errores[] = 'Observaciones superiores a 5000 caracteres'; $estado = 'ERROR'; }
        $llaveNombre = institucionesNormalizar($nombre).'|'.$codigoMunicipioDane;
        if ($codigoDane !== '') { if (isset($vistosDane[$codigoDane])) { $errores[] = 'Código DANE duplicado dentro del archivo (fila '.$vistosDane[$codigoDane].')'; $estado = 'REVISAR'; } else $vistosDane[$codigoDane] = $filaExcel; } elseif (isset($vistosNombre[$llaveNombre])) { $errores[] = 'Nombre y municipio duplicados dentro del archivo (fila '.$vistosNombre[$llaveNombre].')'; $estado = 'REVISAR'; } else $vistosNombre[$llaveNombre] = $filaExcel;
        $encontrada = null;
        if ($codigoDane !== '' && isset($porDane[$codigoDane])) { $encontrada = $porDane[$codigoDane]; if (!$municipio || (int)$encontrada['municipioId'] !== (int)$municipio['id'] || institucionesNormalizar($encontrada['nombre']) !== institucionesNormalizar($nombre)) { $errores[] = 'El código DANE corresponde a una institución con datos distintos'; $estado = 'REVISAR'; } elseif ($estado === 'NUEVO') $estado = 'EXISTENTE'; }
        elseif ($municipio && $nombre !== '') {
            $catalogoMunicipio = isset($porMunicipio[(int)$municipio['id']]) ? $porMunicipio[(int)$municipio['id']] : []; $normalizado = institucionesNormalizar($nombre); $coincidencias = []; $parcial = false;
            foreach ($catalogoMunicipio as $institucionCatalogo) {
                $nombreCatalogo = institucionesNormalizar($institucionCatalogo['nombre']);
                if ($nombreCatalogo === $normalizado) $coincidencias[] = $institucionCatalogo;
                if (mb_strlen($normalizado, 'UTF-8') >= 6 && (mb_strpos($nombreCatalogo, $normalizado, 0, 'UTF-8') !== false || mb_strpos($normalizado, $nombreCatalogo, 0, 'UTF-8') !== false)) $parcial = true;
            }
            if (count($coincidencias) === 1) { $encontrada = $coincidencias[0]; if ($codigoDane !== '' && (string)$encontrada['codigoDane'] !== $codigoDane) { $errores[] = 'Existe una institución con el mismo nombre y municipio, pero código DANE diferente'; $estado = 'REVISAR'; } elseif ($estado === 'NUEVO') $estado = 'EXISTENTE'; }
            elseif (count($coincidencias) > 1) { $errores[] = 'Hay coincidencias ambiguas de institución en el municipio'; $estado = 'REVISAR'; }
            elseif ($estado === 'NUEVO' && $parcial) { $errores[] = 'Hay una coincidencia parcial de nombre en el municipio'; $estado = 'REVISAR'; }
        }
        $respuesta[] = compact('filaExcel','nombre','codigoMunicipioDane','codigoDane','tipoZona','direccion','telefono','correoInstitucional','observaciones') + ['municipioId'=>$municipio ? (int)$municipio['id'] : null, 'municipio'=>$municipio['nombre'] ?? null, 'estadoValidacion'=>$estado, 'errores'=>$errores, 'institucionEncontrada'=>$encontrada ? ['id'=>(int)$encontrada['id'],'nombre'=>$encontrada['nombre'],'municipio'=>$encontrada['municipio'],'codigoDane'=>$encontrada['codigoDane']] : null];
    }
    return $respuesta;
}

function institucionesFormatear(array $fila): array
{
    return [
        'id' => (int)$fila['id'], 'codigoDane' => $fila['codigoDane'], 'nombre' => $fila['nombre'],
        'departamentoId' => (int)$fila['departamentoId'], 'departamento' => $fila['departamento'],
        'municipioId' => (int)$fila['municipioId'], 'municipio' => $fila['municipio'],
        'tipoZona' => $fila['tipoZona'], 'direccion' => $fila['direccion'], 'telefono' => $fila['telefono'],
        'correoInstitucional' => $fila['correoInstitucional'], 'observaciones' => $fila['observaciones'],
        'estado' => (int)$fila['estado'], 'createdAt' => $fila['createdAt'], 'updatedAt' => $fila['updatedAt'],
        'creadoPor' => $fila['creadoPor'] ?? null, 'actualizadoPor' => $fila['actualizadoPor'] ?? null
    ];
}

function institucionesPorId(int $idInstitucion): ?array
{
    if ($idInstitucion <= 0) programasFallar('La institucion es obligatoria', 422, 'institucion_invalida');
    $fila = programasFila('SELECT i.id, i.codigoDane, i.nombre, d.id AS departamentoId, d.nombre AS departamento, m.id AS municipioId, m.nombre AS municipio, i.tipoZona, i.direccion, i.telefono, i.correoInstitucional, i.observaciones, i.estado, i.createdAt, i.updatedAt, uc.nombre AS creadoPor, uu.nombre AS actualizadoPor FROM PlaneacionInstitucionesEducativas i INNER JOIN PlaneacionMunicipios m ON m.id = i.municipioId INNER JOIN PlaneacionDepartamentos d ON d.id = m.departamentoId LEFT JOIN usuarios uc ON uc.id = i.createdBy LEFT JOIN usuarios uu ON uu.id = i.updatedBy WHERE i.id = ? LIMIT 1', 'i', [$idInstitucion]);
    return $fila ? institucionesFormatear($fila) : null;
}

function institucionesResponderError(Throwable $error, string $mensaje): void { programasManejarError($error, $mensaje); }
?>
