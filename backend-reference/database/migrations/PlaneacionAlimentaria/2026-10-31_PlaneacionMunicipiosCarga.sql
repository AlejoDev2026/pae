-- Generado desde DIVIPOLA_Departamentos_Municipios_PAE_2026.xlsx.
-- Carga idempotente: no elimina configuraciones ni asociaciones por programa.
-- Ejecutar despues de 2026-10-31_PlaneacionDepartamentosCarga.sql.
START TRANSACTION;
INSERT INTO `PlaneacionMunicipios` (`departamentoId`, `codigoDane`, `nombre`, `estado`)
SELECT d.id, origen.codigoDane, origen.nombre, origen.estado
FROM (
  SELECT '05' AS codigoDepartamento, '05001' AS codigoDane, 'MEDELLÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05002' AS codigoDane, 'ABEJORRAL' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05004' AS codigoDane, 'ABRIAQUÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05021' AS codigoDane, 'ALEJANDRÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05030' AS codigoDane, 'AMAGÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05031' AS codigoDane, 'AMALFI' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05034' AS codigoDane, 'ANDES' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05036' AS codigoDane, 'ANGELÓPOLIS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05038' AS codigoDane, 'ANGOSTURA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05040' AS codigoDane, 'ANORÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05042' AS codigoDane, 'SANTA FÉ DE ANTIOQUIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05044' AS codigoDane, 'ANZÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05045' AS codigoDane, 'APARTADÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05051' AS codigoDane, 'ARBOLETES' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05055' AS codigoDane, 'ARGELIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05059' AS codigoDane, 'ARMENIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05079' AS codigoDane, 'BARBOSA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05086' AS codigoDane, 'BELMIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05088' AS codigoDane, 'BELLO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05091' AS codigoDane, 'BETANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05093' AS codigoDane, 'BETULIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05101' AS codigoDane, 'CIUDAD BOLÍVAR' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05107' AS codigoDane, 'BRICEÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05113' AS codigoDane, 'BURITICÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05120' AS codigoDane, 'CÁCERES' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05125' AS codigoDane, 'CAICEDO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05129' AS codigoDane, 'CALDAS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05134' AS codigoDane, 'CAMPAMENTO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05138' AS codigoDane, 'CAÑASGORDAS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05142' AS codigoDane, 'CARACOLÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05145' AS codigoDane, 'CARAMANTA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05147' AS codigoDane, 'CAREPA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05148' AS codigoDane, 'EL CARMEN DE VIBORAL' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05150' AS codigoDane, 'CAROLINA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05154' AS codigoDane, 'CAUCASIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05172' AS codigoDane, 'CHIGORODÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05190' AS codigoDane, 'CISNEROS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05197' AS codigoDane, 'COCORNÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05206' AS codigoDane, 'CONCEPCIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05209' AS codigoDane, 'CONCORDIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05212' AS codigoDane, 'COPACABANA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05234' AS codigoDane, 'DABEIBA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05237' AS codigoDane, 'DONMATÍAS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05240' AS codigoDane, 'EBÉJICO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05250' AS codigoDane, 'EL BAGRE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05264' AS codigoDane, 'ENTRERRÍOS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05266' AS codigoDane, 'ENVIGADO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05282' AS codigoDane, 'FREDONIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05284' AS codigoDane, 'FRONTINO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05306' AS codigoDane, 'GIRALDO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05308' AS codigoDane, 'GIRARDOTA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05310' AS codigoDane, 'GÓMEZ PLATA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05313' AS codigoDane, 'GRANADA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05315' AS codigoDane, 'GUADALUPE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05318' AS codigoDane, 'GUARNE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05321' AS codigoDane, 'GUATAPÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05347' AS codigoDane, 'HELICONIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05353' AS codigoDane, 'HISPANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05360' AS codigoDane, 'ITAGÜÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05361' AS codigoDane, 'ITUANGO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05364' AS codigoDane, 'JARDÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05368' AS codigoDane, 'JERICÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05376' AS codigoDane, 'LA CEJA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05380' AS codigoDane, 'LA ESTRELLA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05390' AS codigoDane, 'LA PINTADA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05400' AS codigoDane, 'LA UNIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05411' AS codigoDane, 'LIBORINA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05425' AS codigoDane, 'MACEO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05440' AS codigoDane, 'MARINILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05467' AS codigoDane, 'MONTEBELLO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05475' AS codigoDane, 'MURINDÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05480' AS codigoDane, 'MUTATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05483' AS codigoDane, 'NARIÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05490' AS codigoDane, 'NECOCLÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05495' AS codigoDane, 'NECHÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05501' AS codigoDane, 'OLAYA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05541' AS codigoDane, 'PEÑOL' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05543' AS codigoDane, 'PEQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05576' AS codigoDane, 'PUEBLORRICO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05579' AS codigoDane, 'PUERTO BERRÍO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05585' AS codigoDane, 'PUERTO NARE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05591' AS codigoDane, 'PUERTO TRIUNFO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05604' AS codigoDane, 'REMEDIOS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05607' AS codigoDane, 'RETIRO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05615' AS codigoDane, 'RIONEGRO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05628' AS codigoDane, 'SABANALARGA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05631' AS codigoDane, 'SABANETA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05642' AS codigoDane, 'SALGAR' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05647' AS codigoDane, 'SAN ANDRÉS DE CUERQUÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05649' AS codigoDane, 'SAN CARLOS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05652' AS codigoDane, 'SAN FRANCISCO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05656' AS codigoDane, 'SAN JERÓNIMO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05658' AS codigoDane, 'SAN JOSÉ DE LA MONTAÑA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05659' AS codigoDane, 'SAN JUAN DE URABÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05660' AS codigoDane, 'SAN LUIS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05664' AS codigoDane, 'SAN PEDRO DE LOS MILAGROS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05665' AS codigoDane, 'SAN PEDRO DE URABÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05667' AS codigoDane, 'SAN RAFAEL' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05670' AS codigoDane, 'SAN ROQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05674' AS codigoDane, 'SAN VICENTE FERRER' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05679' AS codigoDane, 'SANTA BÁRBARA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05686' AS codigoDane, 'SANTA ROSA DE OSOS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05690' AS codigoDane, 'SANTO DOMINGO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05697' AS codigoDane, 'EL SANTUARIO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05736' AS codigoDane, 'SEGOVIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05756' AS codigoDane, 'SONSÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05761' AS codigoDane, 'SOPETRÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05789' AS codigoDane, 'TÁMESIS' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05790' AS codigoDane, 'TARAZÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05792' AS codigoDane, 'TARSO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05809' AS codigoDane, 'TITIRIBÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05819' AS codigoDane, 'TOLEDO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05837' AS codigoDane, 'TURBO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05842' AS codigoDane, 'URAMITA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05847' AS codigoDane, 'URRAO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05854' AS codigoDane, 'VALDIVIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05856' AS codigoDane, 'VALPARAÍSO' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05858' AS codigoDane, 'VEGACHÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05861' AS codigoDane, 'VENECIA' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05873' AS codigoDane, 'VIGÍA DEL FUERTE' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05885' AS codigoDane, 'YALÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05887' AS codigoDane, 'YARUMAL' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05890' AS codigoDane, 'YOLOMBÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05893' AS codigoDane, 'YONDÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '05' AS codigoDepartamento, '05895' AS codigoDane, 'ZARAGOZA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08001' AS codigoDane, 'BARRANQUILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08078' AS codigoDane, 'BARANOA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08137' AS codigoDane, 'CAMPO DE LA CRUZ' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08141' AS codigoDane, 'CANDELARIA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08296' AS codigoDane, 'GALAPA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08372' AS codigoDane, 'JUAN DE ACOSTA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08421' AS codigoDane, 'LURUACO' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08433' AS codigoDane, 'MALAMBO' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08436' AS codigoDane, 'MANATÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08520' AS codigoDane, 'PALMAR DE VARELA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08549' AS codigoDane, 'PIOJÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08558' AS codigoDane, 'POLONUEVO' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08560' AS codigoDane, 'PONEDERA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08573' AS codigoDane, 'PUERTO COLOMBIA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08606' AS codigoDane, 'REPELÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08634' AS codigoDane, 'SABANAGRANDE' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08638' AS codigoDane, 'SABANALARGA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08675' AS codigoDane, 'SANTA LUCÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08685' AS codigoDane, 'SANTO TOMÁS' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08758' AS codigoDane, 'SOLEDAD' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08770' AS codigoDane, 'SUAN' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08832' AS codigoDane, 'TUBARÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '08' AS codigoDepartamento, '08849' AS codigoDane, 'USIACURÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '11' AS codigoDepartamento, '11001' AS codigoDane, 'BOGOTÁ, D.C.' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13001' AS codigoDane, 'CARTAGENA DE INDIAS' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13006' AS codigoDane, 'ACHÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13030' AS codigoDane, 'ALTOS DEL ROSARIO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13042' AS codigoDane, 'ARENAL' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13052' AS codigoDane, 'ARJONA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13062' AS codigoDane, 'ARROYOHONDO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13074' AS codigoDane, 'BARRANCO DE LOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13140' AS codigoDane, 'CALAMAR' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13160' AS codigoDane, 'CANTAGALLO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13188' AS codigoDane, 'CICUCO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13212' AS codigoDane, 'CÓRDOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13222' AS codigoDane, 'CLEMENCIA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13244' AS codigoDane, 'EL CARMEN DE BOLÍVAR' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13248' AS codigoDane, 'EL GUAMO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13268' AS codigoDane, 'EL PEÑÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13300' AS codigoDane, 'HATILLO DE LOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13430' AS codigoDane, 'MAGANGUÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13433' AS codigoDane, 'MAHATES' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13440' AS codigoDane, 'MARGARITA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13442' AS codigoDane, 'MARÍA LA BAJA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13458' AS codigoDane, 'MONTECRISTO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13468' AS codigoDane, 'SANTA CRUZ DE MOMPOX' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13473' AS codigoDane, 'MORALES' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13490' AS codigoDane, 'NOROSÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13549' AS codigoDane, 'PINILLOS' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13580' AS codigoDane, 'REGIDOR' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13600' AS codigoDane, 'RÍO VIEJO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13620' AS codigoDane, 'SAN CRISTÓBAL' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13647' AS codigoDane, 'SAN ESTANISLAO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13650' AS codigoDane, 'SAN FERNANDO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13654' AS codigoDane, 'SAN JACINTO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13655' AS codigoDane, 'SAN JACINTO DEL CAUCA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13657' AS codigoDane, 'SAN JUAN NEPOMUCENO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13667' AS codigoDane, 'SAN MARTÍN DE LOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13670' AS codigoDane, 'SAN PABLO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13673' AS codigoDane, 'SANTA CATALINA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13683' AS codigoDane, 'SANTA ROSA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13688' AS codigoDane, 'SANTA ROSA DEL SUR' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13744' AS codigoDane, 'SIMITÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13760' AS codigoDane, 'SOPLAVIENTO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13780' AS codigoDane, 'TALAIGUA NUEVO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13810' AS codigoDane, 'TIQUISIO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13836' AS codigoDane, 'TURBACO' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13838' AS codigoDane, 'TURBANA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13873' AS codigoDane, 'VILLANUEVA' AS nombre, 1 AS estado
  UNION ALL SELECT '13' AS codigoDepartamento, '13894' AS codigoDane, 'ZAMBRANO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15001' AS codigoDane, 'TUNJA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15022' AS codigoDane, 'ALMEIDA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15047' AS codigoDane, 'AQUITANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15051' AS codigoDane, 'ARCABUCO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15087' AS codigoDane, 'BELÉN' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15090' AS codigoDane, 'BERBEO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15092' AS codigoDane, 'BETÉITIVA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15097' AS codigoDane, 'BOAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15104' AS codigoDane, 'BOYACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15106' AS codigoDane, 'BRICEÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15109' AS codigoDane, 'BUENAVISTA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15114' AS codigoDane, 'BUSBANZÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15131' AS codigoDane, 'CALDAS' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15135' AS codigoDane, 'CAMPOHERMOSO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15162' AS codigoDane, 'CERINZA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15172' AS codigoDane, 'CHINAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15176' AS codigoDane, 'CHIQUINQUIRÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15180' AS codigoDane, 'CHISCAS' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15183' AS codigoDane, 'CHITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15185' AS codigoDane, 'CHITARAQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15187' AS codigoDane, 'CHIVATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15189' AS codigoDane, 'CIÉNEGA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15204' AS codigoDane, 'CÓMBITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15212' AS codigoDane, 'COPER' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15215' AS codigoDane, 'CORRALES' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15218' AS codigoDane, 'COVARACHÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15223' AS codigoDane, 'CUBARÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15224' AS codigoDane, 'CUCAITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15226' AS codigoDane, 'CUÍTIVA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15232' AS codigoDane, 'CHÍQUIZA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15236' AS codigoDane, 'CHIVOR' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15238' AS codigoDane, 'DUITAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15244' AS codigoDane, 'EL COCUY' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15248' AS codigoDane, 'EL ESPINO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15272' AS codigoDane, 'FIRAVITOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15276' AS codigoDane, 'FLORESTA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15293' AS codigoDane, 'GACHANTIVÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15296' AS codigoDane, 'GÁMEZA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15299' AS codigoDane, 'GARAGOA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15317' AS codigoDane, 'GUACAMAYAS' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15322' AS codigoDane, 'GUATEQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15325' AS codigoDane, 'GUAYATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15332' AS codigoDane, 'GÜICÁN DE LA SIERRA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15362' AS codigoDane, 'IZA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15367' AS codigoDane, 'JENESANO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15368' AS codigoDane, 'JERICÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15377' AS codigoDane, 'LABRANZAGRANDE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15380' AS codigoDane, 'LA CAPILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15401' AS codigoDane, 'LA VICTORIA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15403' AS codigoDane, 'LA UVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15407' AS codigoDane, 'VILLA DE LEYVA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15425' AS codigoDane, 'MACANAL' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15442' AS codigoDane, 'MARIPÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15455' AS codigoDane, 'MIRAFLORES' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15464' AS codigoDane, 'MONGUA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15466' AS codigoDane, 'MONGUÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15469' AS codigoDane, 'MONIQUIRÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15476' AS codigoDane, 'MOTAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15480' AS codigoDane, 'MUZO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15491' AS codigoDane, 'NOBSA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15494' AS codigoDane, 'NUEVO COLÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15500' AS codigoDane, 'OICATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15507' AS codigoDane, 'OTANCHE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15511' AS codigoDane, 'PACHAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15514' AS codigoDane, 'PÁEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15516' AS codigoDane, 'PAIPA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15518' AS codigoDane, 'PAJARITO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15522' AS codigoDane, 'PANQUEBA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15531' AS codigoDane, 'PAUNA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15533' AS codigoDane, 'PAYA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15537' AS codigoDane, 'PAZ DE RÍO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15542' AS codigoDane, 'PESCA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15550' AS codigoDane, 'PISBA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15572' AS codigoDane, 'PUERTO BOYACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15580' AS codigoDane, 'QUÍPAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15599' AS codigoDane, 'RAMIRIQUÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15600' AS codigoDane, 'RÁQUIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15621' AS codigoDane, 'RONDÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15632' AS codigoDane, 'SABOYÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15638' AS codigoDane, 'SÁCHICA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15646' AS codigoDane, 'SAMACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15660' AS codigoDane, 'SAN EDUARDO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15664' AS codigoDane, 'SAN JOSÉ DE PARE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15667' AS codigoDane, 'SAN LUIS DE GACENO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15673' AS codigoDane, 'SAN MATEO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15676' AS codigoDane, 'SAN MIGUEL DE SEMA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15681' AS codigoDane, 'SAN PABLO DE BORBUR' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15686' AS codigoDane, 'SANTANA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15690' AS codigoDane, 'SANTA MARÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15693' AS codigoDane, 'SANTA ROSA DE VITERBO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15696' AS codigoDane, 'SANTA SOFÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15720' AS codigoDane, 'SATIVANORTE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15723' AS codigoDane, 'SATIVASUR' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15740' AS codigoDane, 'SIACHOQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15753' AS codigoDane, 'SOATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15755' AS codigoDane, 'SOCOTÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15757' AS codigoDane, 'SOCHA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15759' AS codigoDane, 'SOGAMOSO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15761' AS codigoDane, 'SOMONDOCO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15762' AS codigoDane, 'SORA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15763' AS codigoDane, 'SOTAQUIRÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15764' AS codigoDane, 'SORACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15774' AS codigoDane, 'SUSACÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15776' AS codigoDane, 'SUTAMARCHÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15778' AS codigoDane, 'SUTATENZA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15790' AS codigoDane, 'TASCO' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15798' AS codigoDane, 'TENZA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15804' AS codigoDane, 'TIBANÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15806' AS codigoDane, 'TIBASOSA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15808' AS codigoDane, 'TINJACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15810' AS codigoDane, 'TIPACOQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15814' AS codigoDane, 'TOCA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15816' AS codigoDane, 'TOGÜÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15820' AS codigoDane, 'TÓPAGA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15822' AS codigoDane, 'TOTA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15832' AS codigoDane, 'TUNUNGUÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15835' AS codigoDane, 'TURMEQUÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15837' AS codigoDane, 'TUTA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15839' AS codigoDane, 'TUTAZÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15842' AS codigoDane, 'ÚMBITA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15861' AS codigoDane, 'VENTAQUEMADA' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15879' AS codigoDane, 'VIRACACHÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '15' AS codigoDepartamento, '15897' AS codigoDane, 'ZETAQUIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17001' AS codigoDane, 'MANIZALES' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17013' AS codigoDane, 'AGUADAS' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17042' AS codigoDane, 'ANSERMA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17050' AS codigoDane, 'ARANZAZU' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17088' AS codigoDane, 'BELALCÁZAR' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17174' AS codigoDane, 'CHINCHINÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17272' AS codigoDane, 'FILADELFIA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17380' AS codigoDane, 'LA DORADA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17388' AS codigoDane, 'LA MERCED' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17433' AS codigoDane, 'MANZANARES' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17442' AS codigoDane, 'MARMATO' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17444' AS codigoDane, 'MARQUETALIA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17446' AS codigoDane, 'MARULANDA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17486' AS codigoDane, 'NEIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17495' AS codigoDane, 'NORCASIA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17513' AS codigoDane, 'PÁCORA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17524' AS codigoDane, 'PALESTINA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17541' AS codigoDane, 'PENSILVANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17614' AS codigoDane, 'RIOSUCIO' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17616' AS codigoDane, 'RISARALDA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17653' AS codigoDane, 'SALAMINA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17662' AS codigoDane, 'SAMANÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17665' AS codigoDane, 'SAN JOSÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17777' AS codigoDane, 'SUPÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17867' AS codigoDane, 'VICTORIA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17873' AS codigoDane, 'VILLAMARÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '17' AS codigoDepartamento, '17877' AS codigoDane, 'VITERBO' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18001' AS codigoDane, 'FLORENCIA' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18029' AS codigoDane, 'ALBANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18094' AS codigoDane, 'BELÉN DE LOS ANDAQUÍES' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18150' AS codigoDane, 'CARTAGENA DEL CHAIRÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18205' AS codigoDane, 'CURILLO' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18247' AS codigoDane, 'EL DONCELLO' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18256' AS codigoDane, 'EL PAUJÍL' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18410' AS codigoDane, 'LA MONTAÑITA' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18460' AS codigoDane, 'MILÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18479' AS codigoDane, 'MORELIA' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18592' AS codigoDane, 'PUERTO RICO' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18610' AS codigoDane, 'SAN JOSÉ DEL FRAGUA' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18753' AS codigoDane, 'SAN VICENTE DEL CAGUÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18756' AS codigoDane, 'SOLANO' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18785' AS codigoDane, 'SOLITA' AS nombre, 1 AS estado
  UNION ALL SELECT '18' AS codigoDepartamento, '18860' AS codigoDane, 'VALPARAÍSO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19001' AS codigoDane, 'POPAYÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19022' AS codigoDane, 'ALMAGUER' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19050' AS codigoDane, 'ARGELIA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19075' AS codigoDane, 'BALBOA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19100' AS codigoDane, 'BOLÍVAR' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19110' AS codigoDane, 'BUENOS AIRES' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19130' AS codigoDane, 'CAJIBÍO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19137' AS codigoDane, 'CALDONO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19142' AS codigoDane, 'CALOTO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19212' AS codigoDane, 'CORINTO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19256' AS codigoDane, 'EL TAMBO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19290' AS codigoDane, 'FLORENCIA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19300' AS codigoDane, 'GUACHENÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19318' AS codigoDane, 'GUAPI' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19355' AS codigoDane, 'INZÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19364' AS codigoDane, 'JAMBALÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19392' AS codigoDane, 'LA SIERRA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19397' AS codigoDane, 'LA VEGA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19418' AS codigoDane, 'LÓPEZ DE MICAY' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19450' AS codigoDane, 'MERCADERES' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19455' AS codigoDane, 'MIRANDA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19473' AS codigoDane, 'MORALES' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19513' AS codigoDane, 'PADILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19517' AS codigoDane, 'PÁEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19532' AS codigoDane, 'PATÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19533' AS codigoDane, 'PIAMONTE' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19548' AS codigoDane, 'PIENDAMÓ - TUNÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19573' AS codigoDane, 'PUERTO TEJADA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19585' AS codigoDane, 'PURACÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19622' AS codigoDane, 'ROSAS' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19693' AS codigoDane, 'SAN SEBASTIÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19698' AS codigoDane, 'SANTANDER DE QUILICHAO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19701' AS codigoDane, 'SANTA ROSA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19743' AS codigoDane, 'SILVIA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19760' AS codigoDane, 'SOTARÁ PAISPAMBA' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19780' AS codigoDane, 'SUÁREZ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19785' AS codigoDane, 'SUCRE' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19807' AS codigoDane, 'TIMBÍO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19809' AS codigoDane, 'TIMBIQUÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19821' AS codigoDane, 'TORIBÍO' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19824' AS codigoDane, 'TOTORÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '19' AS codigoDepartamento, '19845' AS codigoDane, 'VILLA RICA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20001' AS codigoDane, 'VALLEDUPAR' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20011' AS codigoDane, 'AGUACHICA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20013' AS codigoDane, 'AGUSTÍN CODAZZI' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20032' AS codigoDane, 'ASTREA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20045' AS codigoDane, 'BECERRIL' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20060' AS codigoDane, 'BOSCONIA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20175' AS codigoDane, 'CHIMICHAGUA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20178' AS codigoDane, 'CHIRIGUANÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20228' AS codigoDane, 'CURUMANÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20238' AS codigoDane, 'EL COPEY' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20250' AS codigoDane, 'EL PASO' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20295' AS codigoDane, 'GAMARRA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20310' AS codigoDane, 'GONZÁLEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20383' AS codigoDane, 'LA GLORIA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20400' AS codigoDane, 'LA JAGUA DE IBIRICO' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20443' AS codigoDane, 'MANAURE BALCÓN DEL CESAR' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20517' AS codigoDane, 'PAILITAS' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20550' AS codigoDane, 'PELAYA' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20570' AS codigoDane, 'PUEBLO BELLO' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20614' AS codigoDane, 'RÍO DE ORO' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20621' AS codigoDane, 'LA PAZ' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20710' AS codigoDane, 'SAN ALBERTO' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20750' AS codigoDane, 'SAN DIEGO' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20770' AS codigoDane, 'SAN MARTÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '20' AS codigoDepartamento, '20787' AS codigoDane, 'TAMALAMEQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23001' AS codigoDane, 'MONTERÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23068' AS codigoDane, 'AYAPEL' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23079' AS codigoDane, 'BUENAVISTA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23090' AS codigoDane, 'CANALETE' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23162' AS codigoDane, 'CERETÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23168' AS codigoDane, 'CHIMÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23182' AS codigoDane, 'CHINÚ' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23189' AS codigoDane, 'CIÉNAGA DE ORO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23300' AS codigoDane, 'COTORRA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23350' AS codigoDane, 'LA APARTADA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23417' AS codigoDane, 'LORICA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23419' AS codigoDane, 'LOS CÓRDOBAS' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23464' AS codigoDane, 'MOMIL' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23466' AS codigoDane, 'MONTELÍBANO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23500' AS codigoDane, 'MOÑITOS' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23555' AS codigoDane, 'PLANETA RICA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23570' AS codigoDane, 'PUEBLO NUEVO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23574' AS codigoDane, 'PUERTO ESCONDIDO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23580' AS codigoDane, 'PUERTO LIBERTADOR' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23586' AS codigoDane, 'PURÍSIMA DE LA CONCEPCIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23660' AS codigoDane, 'SAHAGÚN' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23670' AS codigoDane, 'SAN ANDRÉS DE SOTAVENTO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23672' AS codigoDane, 'SAN ANTERO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23675' AS codigoDane, 'SAN BERNARDO DEL VIENTO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23678' AS codigoDane, 'SAN CARLOS' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23682' AS codigoDane, 'SAN JOSÉ DE URÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23686' AS codigoDane, 'SAN PELAYO' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23807' AS codigoDane, 'TIERRALTA' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23815' AS codigoDane, 'TUCHÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '23' AS codigoDepartamento, '23855' AS codigoDane, 'VALENCIA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25001' AS codigoDane, 'AGUA DE DIOS' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25019' AS codigoDane, 'ALBÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25035' AS codigoDane, 'ANAPOIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25040' AS codigoDane, 'ANOLAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25053' AS codigoDane, 'ARBELÁEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25086' AS codigoDane, 'BELTRÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25095' AS codigoDane, 'BITUIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25099' AS codigoDane, 'BOJACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25120' AS codigoDane, 'CABRERA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25123' AS codigoDane, 'CACHIPAY' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25126' AS codigoDane, 'CAJICÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25148' AS codigoDane, 'CAPARRAPÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25151' AS codigoDane, 'CÁQUEZA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25154' AS codigoDane, 'CARMEN DE CARUPA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25168' AS codigoDane, 'CHAGUANÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25175' AS codigoDane, 'CHÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25178' AS codigoDane, 'CHIPAQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25181' AS codigoDane, 'CHOACHÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25183' AS codigoDane, 'CHOCONTÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25200' AS codigoDane, 'COGUA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25214' AS codigoDane, 'COTA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25224' AS codigoDane, 'CUCUNUBÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25245' AS codigoDane, 'EL COLEGIO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25258' AS codigoDane, 'EL PEÑÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25260' AS codigoDane, 'EL ROSAL' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25269' AS codigoDane, 'FACATATIVÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25279' AS codigoDane, 'FÓMEQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25281' AS codigoDane, 'FOSCA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25286' AS codigoDane, 'FUNZA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25288' AS codigoDane, 'FÚQUENE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25290' AS codigoDane, 'FUSAGASUGÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25293' AS codigoDane, 'GACHALÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25295' AS codigoDane, 'GACHANCIPÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25297' AS codigoDane, 'GACHETÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25299' AS codigoDane, 'GAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25307' AS codigoDane, 'GIRARDOT' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25312' AS codigoDane, 'GRANADA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25317' AS codigoDane, 'GUACHETÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25320' AS codigoDane, 'GUADUAS' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25322' AS codigoDane, 'GUASCA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25324' AS codigoDane, 'GUATAQUÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25326' AS codigoDane, 'GUATAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25328' AS codigoDane, 'GUAYABAL DE SÍQUIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25335' AS codigoDane, 'GUAYABETAL' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25339' AS codigoDane, 'GUTIÉRREZ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25368' AS codigoDane, 'JERUSALÉN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25372' AS codigoDane, 'JUNÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25377' AS codigoDane, 'LA CALERA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25386' AS codigoDane, 'LA MESA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25394' AS codigoDane, 'LA PALMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25398' AS codigoDane, 'LA PEÑA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25402' AS codigoDane, 'LA VEGA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25407' AS codigoDane, 'LENGUAZAQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25426' AS codigoDane, 'MACHETÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25430' AS codigoDane, 'MADRID' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25436' AS codigoDane, 'MANTA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25438' AS codigoDane, 'MEDINA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25473' AS codigoDane, 'MOSQUERA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25483' AS codigoDane, 'NARIÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25486' AS codigoDane, 'NEMOCÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25488' AS codigoDane, 'NILO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25489' AS codigoDane, 'NIMAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25491' AS codigoDane, 'NOCAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25506' AS codigoDane, 'VENECIA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25513' AS codigoDane, 'PACHO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25518' AS codigoDane, 'PAIME' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25524' AS codigoDane, 'PANDI' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25530' AS codigoDane, 'PARATEBUENO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25535' AS codigoDane, 'PASCA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25572' AS codigoDane, 'PUERTO SALGAR' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25580' AS codigoDane, 'PULÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25592' AS codigoDane, 'QUEBRADANEGRA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25594' AS codigoDane, 'QUETAME' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25596' AS codigoDane, 'QUIPILE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25599' AS codigoDane, 'APULO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25612' AS codigoDane, 'RICAURTE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25645' AS codigoDane, 'SAN ANTONIO DEL TEQUENDAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25649' AS codigoDane, 'SAN BERNARDO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25653' AS codigoDane, 'SAN CAYETANO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25658' AS codigoDane, 'SAN FRANCISCO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25662' AS codigoDane, 'SAN JUAN DE RIOSECO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25718' AS codigoDane, 'SASAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25736' AS codigoDane, 'SESQUILÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25740' AS codigoDane, 'SIBATÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25743' AS codigoDane, 'SILVANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25745' AS codigoDane, 'SIMIJACA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25754' AS codigoDane, 'SOACHA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25758' AS codigoDane, 'SOPÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25769' AS codigoDane, 'SUBACHOQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25772' AS codigoDane, 'SUESCA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25777' AS codigoDane, 'SUPATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25779' AS codigoDane, 'SUSA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25781' AS codigoDane, 'SUTATAUSA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25785' AS codigoDane, 'TABIO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25793' AS codigoDane, 'TAUSA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25797' AS codigoDane, 'TENA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25799' AS codigoDane, 'TENJO' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25805' AS codigoDane, 'TIBACUY' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25807' AS codigoDane, 'TIBIRITA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25815' AS codigoDane, 'TOCAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25817' AS codigoDane, 'TOCANCIPÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25823' AS codigoDane, 'TOPAIPÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25839' AS codigoDane, 'UBALÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25841' AS codigoDane, 'UBAQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25843' AS codigoDane, 'VILLA DE SAN DIEGO DE UBATÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25845' AS codigoDane, 'UNE' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25851' AS codigoDane, 'ÚTICA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25862' AS codigoDane, 'VERGARA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25867' AS codigoDane, 'VIANÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25871' AS codigoDane, 'VILLAGÓMEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25873' AS codigoDane, 'VILLAPINZÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25875' AS codigoDane, 'VILLETA' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25878' AS codigoDane, 'VIOTÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25885' AS codigoDane, 'YACOPÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25898' AS codigoDane, 'ZIPACÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '25' AS codigoDepartamento, '25899' AS codigoDane, 'ZIPAQUIRÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27001' AS codigoDane, 'QUIBDÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27006' AS codigoDane, 'ACANDÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27025' AS codigoDane, 'ALTO BAUDÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27050' AS codigoDane, 'ATRATO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27073' AS codigoDane, 'BAGADÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27075' AS codigoDane, 'BAHÍA SOLANO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27077' AS codigoDane, 'BAJO BAUDÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27099' AS codigoDane, 'BOJAYÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27135' AS codigoDane, 'EL CANTÓN DEL SAN PABLO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27150' AS codigoDane, 'CARMEN DEL DARIÉN' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27160' AS codigoDane, 'CÉRTEGUI' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27205' AS codigoDane, 'CONDOTO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27245' AS codigoDane, 'EL CARMEN DE ATRATO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27250' AS codigoDane, 'EL LITORAL DEL SAN JUAN' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27361' AS codigoDane, 'ISTMINA' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27372' AS codigoDane, 'JURADÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27413' AS codigoDane, 'LLORÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27425' AS codigoDane, 'MEDIO ATRATO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27430' AS codigoDane, 'MEDIO BAUDÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27450' AS codigoDane, 'MEDIO SAN JUAN' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27491' AS codigoDane, 'NÓVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27493' AS codigoDane, 'NUEVO BELÉN DE BAJIRÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27495' AS codigoDane, 'NUQUÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27580' AS codigoDane, 'RÍO IRÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27600' AS codigoDane, 'RÍO QUITO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27615' AS codigoDane, 'RIOSUCIO' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27660' AS codigoDane, 'SAN JOSÉ DEL PALMAR' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27745' AS codigoDane, 'SIPÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27787' AS codigoDane, 'TADÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27800' AS codigoDane, 'UNGUÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '27' AS codigoDepartamento, '27810' AS codigoDane, 'UNIÓN PANAMERICANA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41001' AS codigoDane, 'NEIVA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41006' AS codigoDane, 'ACEVEDO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41013' AS codigoDane, 'AGRADO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41016' AS codigoDane, 'AIPE' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41020' AS codigoDane, 'ALGECIRAS' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41026' AS codigoDane, 'ALTAMIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41078' AS codigoDane, 'BARAYA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41132' AS codigoDane, 'CAMPOALEGRE' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41206' AS codigoDane, 'COLOMBIA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41244' AS codigoDane, 'ELÍAS' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41298' AS codigoDane, 'GARZÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41306' AS codigoDane, 'GIGANTE' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41319' AS codigoDane, 'GUADALUPE' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41349' AS codigoDane, 'HOBO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41357' AS codigoDane, 'ÍQUIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41359' AS codigoDane, 'ISNOS' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41378' AS codigoDane, 'LA ARGENTINA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41396' AS codigoDane, 'LA PLATA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41483' AS codigoDane, 'NÁTAGA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41503' AS codigoDane, 'OPORAPA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41518' AS codigoDane, 'PAICOL' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41524' AS codigoDane, 'PALERMO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41530' AS codigoDane, 'PALESTINA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41548' AS codigoDane, 'PITAL' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41551' AS codigoDane, 'PITALITO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41615' AS codigoDane, 'RIVERA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41660' AS codigoDane, 'SALADOBLANCO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41668' AS codigoDane, 'SAN AGUSTÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41676' AS codigoDane, 'SANTA MARÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41770' AS codigoDane, 'SUAZA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41791' AS codigoDane, 'TARQUI' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41797' AS codigoDane, 'TESALIA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41799' AS codigoDane, 'TELLO' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41801' AS codigoDane, 'TERUEL' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41807' AS codigoDane, 'TIMANÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41872' AS codigoDane, 'VILLAVIEJA' AS nombre, 1 AS estado
  UNION ALL SELECT '41' AS codigoDepartamento, '41885' AS codigoDane, 'YAGUARÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44001' AS codigoDane, 'RIOHACHA' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44035' AS codigoDane, 'ALBANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44078' AS codigoDane, 'BARRANCAS' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44090' AS codigoDane, 'DIBULLA' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44098' AS codigoDane, 'DISTRACCIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44110' AS codigoDane, 'EL MOLINO' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44279' AS codigoDane, 'FONSECA' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44378' AS codigoDane, 'HATONUEVO' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44420' AS codigoDane, 'LA JAGUA DEL PILAR' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44430' AS codigoDane, 'MAICAO' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44560' AS codigoDane, 'MANAURE' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44650' AS codigoDane, 'SAN JUAN DEL CESAR' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44847' AS codigoDane, 'URIBIA' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44855' AS codigoDane, 'URUMITA' AS nombre, 1 AS estado
  UNION ALL SELECT '44' AS codigoDepartamento, '44874' AS codigoDane, 'VILLANUEVA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47001' AS codigoDane, 'SANTA MARTA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47030' AS codigoDane, 'ALGARROBO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47053' AS codigoDane, 'ARACATACA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47058' AS codigoDane, 'ARIGUANÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47161' AS codigoDane, 'CERRO DE SAN ANTONIO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47170' AS codigoDane, 'CHIVOLO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47189' AS codigoDane, 'CIÉNAGA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47205' AS codigoDane, 'CONCORDIA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47245' AS codigoDane, 'EL BANCO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47258' AS codigoDane, 'EL PIÑÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47268' AS codigoDane, 'EL RETÉN' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47288' AS codigoDane, 'FUNDACIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47318' AS codigoDane, 'GUAMAL' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47460' AS codigoDane, 'NUEVA GRANADA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47541' AS codigoDane, 'PEDRAZA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47545' AS codigoDane, 'PIJIÑO DEL CARMEN' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47551' AS codigoDane, 'PIVIJAY' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47555' AS codigoDane, 'PLATO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47570' AS codigoDane, 'PUEBLOVIEJO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47605' AS codigoDane, 'REMOLINO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47660' AS codigoDane, 'SABANAS DE SAN ÁNGEL' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47675' AS codigoDane, 'SALAMINA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47692' AS codigoDane, 'SAN SEBASTIÁN DE BUENAVISTA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47703' AS codigoDane, 'SAN ZENÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47707' AS codigoDane, 'SANTA ANA' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47720' AS codigoDane, 'SANTA BÁRBARA DE PINTO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47745' AS codigoDane, 'SITIONUEVO' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47798' AS codigoDane, 'TENERIFE' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47960' AS codigoDane, 'ZAPAYÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '47' AS codigoDepartamento, '47980' AS codigoDane, 'ZONA BANANERA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50001' AS codigoDane, 'VILLAVICENCIO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50006' AS codigoDane, 'ACACÍAS' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50110' AS codigoDane, 'BARRANCA DE UPÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50124' AS codigoDane, 'CABUYARO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50150' AS codigoDane, 'CASTILLA LA NUEVA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50223' AS codigoDane, 'CUBARRAL' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50226' AS codigoDane, 'CUMARAL' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50245' AS codigoDane, 'EL CALVARIO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50251' AS codigoDane, 'EL CASTILLO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50270' AS codigoDane, 'EL DORADO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50287' AS codigoDane, 'FUENTE DE ORO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50313' AS codigoDane, 'GRANADA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50318' AS codigoDane, 'GUAMAL' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50325' AS codigoDane, 'MAPIRIPÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50330' AS codigoDane, 'MESETAS' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50350' AS codigoDane, 'LA MACARENA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50370' AS codigoDane, 'URIBE' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50400' AS codigoDane, 'LEJANÍAS' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50450' AS codigoDane, 'PUERTO CONCORDIA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50568' AS codigoDane, 'PUERTO GAITÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50573' AS codigoDane, 'PUERTO LÓPEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50577' AS codigoDane, 'PUERTO LLERAS' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50590' AS codigoDane, 'PUERTO RICO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50606' AS codigoDane, 'RESTREPO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50680' AS codigoDane, 'SAN CARLOS DE GUAROA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50683' AS codigoDane, 'SAN JUAN DE ARAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50686' AS codigoDane, 'SAN JUANITO' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50689' AS codigoDane, 'SAN MARTÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '50' AS codigoDepartamento, '50711' AS codigoDane, 'VISTAHERMOSA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52001' AS codigoDane, 'PASTO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52019' AS codigoDane, 'ALBÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52022' AS codigoDane, 'ALDANA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52036' AS codigoDane, 'ANCUYA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52051' AS codigoDane, 'ARBOLEDA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52079' AS codigoDane, 'BARBACOAS' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52083' AS codigoDane, 'BELÉN' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52110' AS codigoDane, 'BUESACO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52203' AS codigoDane, 'COLÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52207' AS codigoDane, 'CONSACÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52210' AS codigoDane, 'CONTADERO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52215' AS codigoDane, 'CÓRDOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52224' AS codigoDane, 'CUASPUD CARLOSAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52227' AS codigoDane, 'CUMBAL' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52233' AS codigoDane, 'CUMBITARA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52240' AS codigoDane, 'CHACHAGÜÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52250' AS codigoDane, 'EL CHARCO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52254' AS codigoDane, 'EL PEÑOL' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52256' AS codigoDane, 'EL ROSARIO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52258' AS codigoDane, 'EL TABLÓN DE GÓMEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52260' AS codigoDane, 'EL TAMBO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52287' AS codigoDane, 'FUNES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52317' AS codigoDane, 'GUACHUCAL' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52320' AS codigoDane, 'GUAITARILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52323' AS codigoDane, 'GUALMATÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52352' AS codigoDane, 'ILES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52354' AS codigoDane, 'IMUÉS' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52356' AS codigoDane, 'IPIALES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52378' AS codigoDane, 'LA CRUZ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52381' AS codigoDane, 'LA FLORIDA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52385' AS codigoDane, 'LA LLANADA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52390' AS codigoDane, 'LA TOLA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52399' AS codigoDane, 'LA UNIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52405' AS codigoDane, 'LEIVA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52411' AS codigoDane, 'LINARES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52418' AS codigoDane, 'LOS ANDES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52427' AS codigoDane, 'MAGÜÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52435' AS codigoDane, 'MALLAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52473' AS codigoDane, 'MOSQUERA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52480' AS codigoDane, 'NARIÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52490' AS codigoDane, 'OLAYA HERRERA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52506' AS codigoDane, 'OSPINA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52520' AS codigoDane, 'FRANCISCO PIZARRO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52540' AS codigoDane, 'POLICARPA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52560' AS codigoDane, 'POTOSÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52565' AS codigoDane, 'PROVIDENCIA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52573' AS codigoDane, 'PUERRES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52585' AS codigoDane, 'PUPIALES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52612' AS codigoDane, 'RICAURTE' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52621' AS codigoDane, 'ROBERTO PAYÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52678' AS codigoDane, 'SAMANIEGO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52683' AS codigoDane, 'SANDONÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52685' AS codigoDane, 'SAN BERNARDO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52687' AS codigoDane, 'SAN LORENZO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52693' AS codigoDane, 'SAN PABLO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52694' AS codigoDane, 'SAN PEDRO DE CARTAGO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52696' AS codigoDane, 'SANTA BÁRBARA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52699' AS codigoDane, 'SANTACRUZ' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52720' AS codigoDane, 'SAPUYES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52786' AS codigoDane, 'TAMINANGO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52788' AS codigoDane, 'TANGUA' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52835' AS codigoDane, 'SAN ANDRÉS DE TUMACO' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52838' AS codigoDane, 'TÚQUERRES' AS nombre, 1 AS estado
  UNION ALL SELECT '52' AS codigoDepartamento, '52885' AS codigoDane, 'YACUANQUER' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54001' AS codigoDane, 'SAN JOSÉ DE CÚCUTA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54003' AS codigoDane, 'ÁBREGO' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54051' AS codigoDane, 'ARBOLEDAS' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54099' AS codigoDane, 'BOCHALEMA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54109' AS codigoDane, 'BUCARASICA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54125' AS codigoDane, 'CÁCOTA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54128' AS codigoDane, 'CÁCHIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54172' AS codigoDane, 'CHINÁCOTA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54174' AS codigoDane, 'CHITAGÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54206' AS codigoDane, 'CONVENCIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54223' AS codigoDane, 'CUCUTILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54239' AS codigoDane, 'DURANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54245' AS codigoDane, 'EL CARMEN' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54250' AS codigoDane, 'EL TARRA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54261' AS codigoDane, 'EL ZULIA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54313' AS codigoDane, 'GRAMALOTE' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54344' AS codigoDane, 'HACARÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54347' AS codigoDane, 'HERRÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54377' AS codigoDane, 'LABATECA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54385' AS codigoDane, 'LA ESPERANZA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54398' AS codigoDane, 'LA PLAYA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54405' AS codigoDane, 'LOS PATIOS' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54418' AS codigoDane, 'LOURDES' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54480' AS codigoDane, 'MUTISCUA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54498' AS codigoDane, 'OCAÑA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54518' AS codigoDane, 'PAMPLONA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54520' AS codigoDane, 'PAMPLONITA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54553' AS codigoDane, 'PUERTO SANTANDER' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54599' AS codigoDane, 'RAGONVALIA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54660' AS codigoDane, 'SALAZAR' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54670' AS codigoDane, 'SAN CALIXTO' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54673' AS codigoDane, 'SAN CAYETANO' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54680' AS codigoDane, 'SANTIAGO' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54720' AS codigoDane, 'SARDINATA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54743' AS codigoDane, 'SILOS' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54800' AS codigoDane, 'TEORAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54810' AS codigoDane, 'TIBÚ' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54820' AS codigoDane, 'TOLEDO' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54871' AS codigoDane, 'VILLA CARO' AS nombre, 1 AS estado
  UNION ALL SELECT '54' AS codigoDepartamento, '54874' AS codigoDane, 'VILLA DEL ROSARIO' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63001' AS codigoDane, 'ARMENIA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63111' AS codigoDane, 'BUENAVISTA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63130' AS codigoDane, 'CALARCÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63190' AS codigoDane, 'CIRCASIA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63212' AS codigoDane, 'CÓRDOBA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63272' AS codigoDane, 'FILANDIA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63302' AS codigoDane, 'GÉNOVA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63401' AS codigoDane, 'LA TEBAIDA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63470' AS codigoDane, 'MONTENEGRO' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63548' AS codigoDane, 'PIJAO' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63594' AS codigoDane, 'QUIMBAYA' AS nombre, 1 AS estado
  UNION ALL SELECT '63' AS codigoDepartamento, '63690' AS codigoDane, 'SALENTO' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66001' AS codigoDane, 'PEREIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66045' AS codigoDane, 'APÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66075' AS codigoDane, 'BALBOA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66088' AS codigoDane, 'BELÉN DE UMBRÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66170' AS codigoDane, 'DOSQUEBRADAS' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66318' AS codigoDane, 'GUÁTICA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66383' AS codigoDane, 'LA CELIA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66400' AS codigoDane, 'LA VIRGINIA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66440' AS codigoDane, 'MARSELLA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66456' AS codigoDane, 'MISTRATÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66572' AS codigoDane, 'PUEBLO RICO' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66594' AS codigoDane, 'QUINCHÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66682' AS codigoDane, 'SANTA ROSA DE CABAL' AS nombre, 1 AS estado
  UNION ALL SELECT '66' AS codigoDepartamento, '66687' AS codigoDane, 'SANTUARIO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68001' AS codigoDane, 'BUCARAMANGA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68013' AS codigoDane, 'AGUADA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68020' AS codigoDane, 'ALBANIA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68051' AS codigoDane, 'ARATOCA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68077' AS codigoDane, 'BARBOSA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68079' AS codigoDane, 'BARICHARA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68081' AS codigoDane, 'BARRANCABERMEJA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68092' AS codigoDane, 'BETULIA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68101' AS codigoDane, 'BOLÍVAR' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68121' AS codigoDane, 'CABRERA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68132' AS codigoDane, 'CALIFORNIA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68147' AS codigoDane, 'CAPITANEJO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68152' AS codigoDane, 'CARCASÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68160' AS codigoDane, 'CEPITÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68162' AS codigoDane, 'CERRITO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68167' AS codigoDane, 'CHARALÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68169' AS codigoDane, 'CHARTA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68176' AS codigoDane, 'CHIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68179' AS codigoDane, 'CHIPATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68190' AS codigoDane, 'CIMITARRA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68207' AS codigoDane, 'CONCEPCIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68209' AS codigoDane, 'CONFINES' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68211' AS codigoDane, 'CONTRATACIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68217' AS codigoDane, 'COROMORO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68229' AS codigoDane, 'CURITÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68235' AS codigoDane, 'EL CARMEN DE CHUCURÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68245' AS codigoDane, 'EL GUACAMAYO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68250' AS codigoDane, 'EL PEÑÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68255' AS codigoDane, 'EL PLAYÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68264' AS codigoDane, 'ENCINO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68266' AS codigoDane, 'ENCISO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68271' AS codigoDane, 'FLORIÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68276' AS codigoDane, 'FLORIDABLANCA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68296' AS codigoDane, 'GALÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68298' AS codigoDane, 'GÁMBITA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68307' AS codigoDane, 'GIRÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68318' AS codigoDane, 'GUACA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68320' AS codigoDane, 'GUADALUPE' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68322' AS codigoDane, 'GUAPOTÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68324' AS codigoDane, 'GUAVATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68327' AS codigoDane, 'GÜEPSA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68344' AS codigoDane, 'HATO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68368' AS codigoDane, 'JESÚS MARÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68370' AS codigoDane, 'JORDÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68377' AS codigoDane, 'LA BELLEZA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68385' AS codigoDane, 'LANDÁZURI' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68397' AS codigoDane, 'LA PAZ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68406' AS codigoDane, 'LEBRIJA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68418' AS codigoDane, 'LOS SANTOS' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68425' AS codigoDane, 'MACARAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68432' AS codigoDane, 'MÁLAGA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68444' AS codigoDane, 'MATANZA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68464' AS codigoDane, 'MOGOTES' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68468' AS codigoDane, 'MOLAGAVITA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68498' AS codigoDane, 'OCAMONTE' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68500' AS codigoDane, 'OIBA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68502' AS codigoDane, 'ONZAGA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68522' AS codigoDane, 'PALMAR' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68524' AS codigoDane, 'PALMAS DEL SOCORRO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68533' AS codigoDane, 'PÁRAMO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68547' AS codigoDane, 'PIEDECUESTA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68549' AS codigoDane, 'PINCHOTE' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68572' AS codigoDane, 'PUENTE NACIONAL' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68573' AS codigoDane, 'PUERTO PARRA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68575' AS codigoDane, 'PUERTO WILCHES' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68615' AS codigoDane, 'RIONEGRO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68655' AS codigoDane, 'SABANA DE TORRES' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68669' AS codigoDane, 'SAN ANDRÉS' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68673' AS codigoDane, 'SAN BENITO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68679' AS codigoDane, 'SAN GIL' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68682' AS codigoDane, 'SAN JOAQUÍN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68684' AS codigoDane, 'SAN JOSÉ DE MIRANDA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68686' AS codigoDane, 'SAN MIGUEL' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68689' AS codigoDane, 'SAN VICENTE DE CHUCURÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68705' AS codigoDane, 'SANTA BÁRBARA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68720' AS codigoDane, 'SANTA HELENA DEL OPÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68745' AS codigoDane, 'SIMACOTA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68755' AS codigoDane, 'SOCORRO' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68770' AS codigoDane, 'SUAITA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68773' AS codigoDane, 'SUCRE' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68780' AS codigoDane, 'SURATÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68820' AS codigoDane, 'TONA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68855' AS codigoDane, 'VALLE DE SAN JOSÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68861' AS codigoDane, 'VÉLEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68867' AS codigoDane, 'VETAS' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68872' AS codigoDane, 'VILLANUEVA' AS nombre, 1 AS estado
  UNION ALL SELECT '68' AS codigoDepartamento, '68895' AS codigoDane, 'ZAPATOCA' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70001' AS codigoDane, 'SINCELEJO' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70110' AS codigoDane, 'BUENAVISTA' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70124' AS codigoDane, 'CAIMITO' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70204' AS codigoDane, 'COLOSÓ' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70215' AS codigoDane, 'COROZAL' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70221' AS codigoDane, 'COVEÑAS' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70230' AS codigoDane, 'CHALÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70233' AS codigoDane, 'EL ROBLE' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70235' AS codigoDane, 'GALERAS' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70265' AS codigoDane, 'GUARANDA' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70400' AS codigoDane, 'LA UNIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70418' AS codigoDane, 'LOS PALMITOS' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70429' AS codigoDane, 'MAJAGUAL' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70473' AS codigoDane, 'MORROA' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70508' AS codigoDane, 'OVEJAS' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70523' AS codigoDane, 'PALMITO' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70670' AS codigoDane, 'SAMPUÉS' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70678' AS codigoDane, 'SAN BENITO ABAD' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70702' AS codigoDane, 'SAN JUAN DE BETULIA' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70708' AS codigoDane, 'SAN MARCOS' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70713' AS codigoDane, 'SAN ONOFRE' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70717' AS codigoDane, 'SAN PEDRO' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70742' AS codigoDane, 'SAN LUIS DE SINCÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70771' AS codigoDane, 'SUCRE' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70820' AS codigoDane, 'SANTIAGO DE TOLÚ' AS nombre, 1 AS estado
  UNION ALL SELECT '70' AS codigoDepartamento, '70823' AS codigoDane, 'SAN JOSÉ DE TOLUVIEJO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73001' AS codigoDane, 'IBAGUÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73024' AS codigoDane, 'ALPUJARRA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73026' AS codigoDane, 'ALVARADO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73030' AS codigoDane, 'AMBALEMA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73043' AS codigoDane, 'ANZOÁTEGUI' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73055' AS codigoDane, 'ARMERO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73067' AS codigoDane, 'ATACO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73124' AS codigoDane, 'CAJAMARCA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73148' AS codigoDane, 'CARMEN DE APICALÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73152' AS codigoDane, 'CASABIANCA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73168' AS codigoDane, 'CHAPARRAL' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73200' AS codigoDane, 'COELLO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73217' AS codigoDane, 'COYAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73226' AS codigoDane, 'CUNDAY' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73236' AS codigoDane, 'DOLORES' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73268' AS codigoDane, 'ESPINAL' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73270' AS codigoDane, 'FALAN' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73275' AS codigoDane, 'FLANDES' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73283' AS codigoDane, 'FRESNO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73319' AS codigoDane, 'GUAMO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73347' AS codigoDane, 'HERVEO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73349' AS codigoDane, 'HONDA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73352' AS codigoDane, 'ICONONZO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73408' AS codigoDane, 'LÉRIDA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73411' AS codigoDane, 'LÍBANO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73443' AS codigoDane, 'SAN SEBASTIÁN DE MARIQUITA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73449' AS codigoDane, 'MELGAR' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73461' AS codigoDane, 'MURILLO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73483' AS codigoDane, 'NATAGAIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73504' AS codigoDane, 'ORTEGA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73520' AS codigoDane, 'PALOCABILDO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73547' AS codigoDane, 'PIEDRAS' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73555' AS codigoDane, 'PLANADAS' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73563' AS codigoDane, 'PRADO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73585' AS codigoDane, 'PURIFICACIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73616' AS codigoDane, 'RIOBLANCO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73622' AS codigoDane, 'RONCESVALLES' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73624' AS codigoDane, 'ROVIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73671' AS codigoDane, 'SALDAÑA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73675' AS codigoDane, 'SAN ANTONIO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73678' AS codigoDane, 'SAN LUIS' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73686' AS codigoDane, 'SANTA ISABEL' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73770' AS codigoDane, 'SUÁREZ' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73854' AS codigoDane, 'VALLE DE SAN JUAN' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73861' AS codigoDane, 'VENADILLO' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73870' AS codigoDane, 'VILLAHERMOSA' AS nombre, 1 AS estado
  UNION ALL SELECT '73' AS codigoDepartamento, '73873' AS codigoDane, 'VILLARRICA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76001' AS codigoDane, 'SANTIAGO DE CALI' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76020' AS codigoDane, 'ALCALÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76036' AS codigoDane, 'ANDALUCÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76041' AS codigoDane, 'ANSERMANUEVO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76054' AS codigoDane, 'ARGELIA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76100' AS codigoDane, 'BOLÍVAR' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76109' AS codigoDane, 'BUENAVENTURA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76111' AS codigoDane, 'GUADALAJARA DE BUGA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76113' AS codigoDane, 'BUGALAGRANDE' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76122' AS codigoDane, 'CAICEDONIA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76126' AS codigoDane, 'CALIMA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76130' AS codigoDane, 'CANDELARIA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76147' AS codigoDane, 'CARTAGO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76233' AS codigoDane, 'DAGUA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76243' AS codigoDane, 'EL ÁGUILA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76246' AS codigoDane, 'EL CAIRO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76248' AS codigoDane, 'EL CERRITO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76250' AS codigoDane, 'EL DOVIO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76275' AS codigoDane, 'FLORIDA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76306' AS codigoDane, 'GINEBRA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76318' AS codigoDane, 'GUACARÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76364' AS codigoDane, 'JAMUNDÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76377' AS codigoDane, 'LA CUMBRE' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76400' AS codigoDane, 'LA UNIÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76403' AS codigoDane, 'LA VICTORIA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76497' AS codigoDane, 'OBANDO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76520' AS codigoDane, 'PALMIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76563' AS codigoDane, 'PRADERA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76606' AS codigoDane, 'RESTREPO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76616' AS codigoDane, 'RIOFRÍO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76622' AS codigoDane, 'ROLDANILLO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76670' AS codigoDane, 'SAN PEDRO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76736' AS codigoDane, 'SEVILLA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76823' AS codigoDane, 'TORO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76828' AS codigoDane, 'TRUJILLO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76834' AS codigoDane, 'TULUÁ' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76845' AS codigoDane, 'ULLOA' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76863' AS codigoDane, 'VERSALLES' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76869' AS codigoDane, 'VIJES' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76890' AS codigoDane, 'YOTOCO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76892' AS codigoDane, 'YUMBO' AS nombre, 1 AS estado
  UNION ALL SELECT '76' AS codigoDepartamento, '76895' AS codigoDane, 'ZARZAL' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81001' AS codigoDane, 'ARAUCA' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81065' AS codigoDane, 'ARAUQUITA' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81220' AS codigoDane, 'CRAVO NORTE' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81300' AS codigoDane, 'FORTUL' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81591' AS codigoDane, 'PUERTO RONDÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81736' AS codigoDane, 'SARAVENA' AS nombre, 1 AS estado
  UNION ALL SELECT '81' AS codigoDepartamento, '81794' AS codigoDane, 'TAME' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85001' AS codigoDane, 'YOPAL' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85010' AS codigoDane, 'AGUAZUL' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85015' AS codigoDane, 'CHÁMEZA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85125' AS codigoDane, 'HATO COROZAL' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85136' AS codigoDane, 'LA SALINA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85139' AS codigoDane, 'MANÍ' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85162' AS codigoDane, 'MONTERREY' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85225' AS codigoDane, 'NUNCHÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85230' AS codigoDane, 'OROCUÉ' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85250' AS codigoDane, 'PAZ DE ARIPORO' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85263' AS codigoDane, 'PORE' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85279' AS codigoDane, 'RECETOR' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85300' AS codigoDane, 'SABANALARGA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85315' AS codigoDane, 'SÁCAMA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85325' AS codigoDane, 'SAN LUIS DE PALENQUE' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85400' AS codigoDane, 'TÁMARA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85410' AS codigoDane, 'TAURAMENA' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85430' AS codigoDane, 'TRINIDAD' AS nombre, 1 AS estado
  UNION ALL SELECT '85' AS codigoDepartamento, '85440' AS codigoDane, 'VILLANUEVA' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86001' AS codigoDane, 'MOCOA' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86219' AS codigoDane, 'COLÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86320' AS codigoDane, 'ORITO' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86568' AS codigoDane, 'PUERTO ASÍS' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86569' AS codigoDane, 'PUERTO CAICEDO' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86571' AS codigoDane, 'PUERTO GUZMÁN' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86573' AS codigoDane, 'PUERTO LEGUÍZAMO' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86749' AS codigoDane, 'SIBUNDOY' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86755' AS codigoDane, 'SAN FRANCISCO' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86757' AS codigoDane, 'SAN MIGUEL' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86760' AS codigoDane, 'SANTIAGO' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86865' AS codigoDane, 'VALLE DEL GUAMUEZ' AS nombre, 1 AS estado
  UNION ALL SELECT '86' AS codigoDepartamento, '86885' AS codigoDane, 'VILLAGARZÓN' AS nombre, 1 AS estado
  UNION ALL SELECT '88' AS codigoDepartamento, '88564' AS codigoDane, 'PROVIDENCIA' AS nombre, 1 AS estado
  UNION ALL SELECT '91' AS codigoDepartamento, '91001' AS codigoDane, 'LETICIA' AS nombre, 1 AS estado
  UNION ALL SELECT '91' AS codigoDepartamento, '91540' AS codigoDane, 'PUERTO NARIÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '94' AS codigoDepartamento, '94001' AS codigoDane, 'INÍRIDA' AS nombre, 1 AS estado
  UNION ALL SELECT '94' AS codigoDepartamento, '94343' AS codigoDane, 'BARRANCOMINAS' AS nombre, 1 AS estado
  UNION ALL SELECT '95' AS codigoDepartamento, '95001' AS codigoDane, 'SAN JOSÉ DEL GUAVIARE' AS nombre, 1 AS estado
  UNION ALL SELECT '95' AS codigoDepartamento, '95015' AS codigoDane, 'CALAMAR' AS nombre, 1 AS estado
  UNION ALL SELECT '95' AS codigoDepartamento, '95025' AS codigoDane, 'EL RETORNO' AS nombre, 1 AS estado
  UNION ALL SELECT '95' AS codigoDepartamento, '95200' AS codigoDane, 'MIRAFLORES' AS nombre, 1 AS estado
  UNION ALL SELECT '97' AS codigoDepartamento, '97001' AS codigoDane, 'MITÚ' AS nombre, 1 AS estado
  UNION ALL SELECT '97' AS codigoDepartamento, '97161' AS codigoDane, 'CARURÚ' AS nombre, 1 AS estado
  UNION ALL SELECT '97' AS codigoDepartamento, '97666' AS codigoDane, 'TARAIRA' AS nombre, 1 AS estado
  UNION ALL SELECT '99' AS codigoDepartamento, '99001' AS codigoDane, 'PUERTO CARREÑO' AS nombre, 1 AS estado
  UNION ALL SELECT '99' AS codigoDepartamento, '99524' AS codigoDane, 'LA PRIMAVERA' AS nombre, 1 AS estado
  UNION ALL SELECT '99' AS codigoDepartamento, '99624' AS codigoDane, 'SANTA ROSALÍA' AS nombre, 1 AS estado
  UNION ALL SELECT '99' AS codigoDepartamento, '99773' AS codigoDane, 'CUMARIBO' AS nombre, 1 AS estado
) AS origen
INNER JOIN `PlaneacionDepartamentos` d ON d.codigoDane = origen.codigoDepartamento
ON DUPLICATE KEY UPDATE `departamentoId` = VALUES(`departamentoId`), `nombre` = VALUES(`nombre`), `estado` = VALUES(`estado`), `updatedAt` = NOW();
COMMIT;
