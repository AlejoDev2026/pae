/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `planeacionjornadasalimentarias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionjornadasalimentarias` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `codigo` varchar(40) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionJornadasAlimentarias_codigo` (`codigo`),
  KEY `idx_PlaneacionJornadasAlimentarias_estado_nombre` (`estado`,`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacionprogramasedes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramasedes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaInstitucionId` int(10) unsigned NOT NULL,
  `programaId` int(10) unsigned NOT NULL,
  `institucionId` int(10) unsigned NOT NULL,
  `sedeId` int(10) unsigned NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `vinculadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaSedes_id_programa_sede` (`id`,`programaId`,`sedeId`),
  UNIQUE KEY `uq_PlaneacionProgramaSedes_activa` (`programaId`,`sedeId`,`vigente`),
  KEY `idx_PlaneacionProgramaSedes_programaInstitucion` (`programaInstitucionId`),
  KEY `idx_PlaneacionProgramaSedes_programa_institucion_estado` (`programaId`,`institucionId`,`estado`),
  KEY `idx_PlaneacionProgramaSedes_institucion_sede` (`institucionId`,`sedeId`),
  KEY `fk_PlaneacionProgramaSedes_vinculo_padre` (`programaInstitucionId`,`programaId`,`institucionId`),
  KEY `fk_PlaneacionProgramaSedes_sede` (`sedeId`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_institucion` FOREIGN KEY (`institucionId`) REFERENCES `planeacioninstitucioneseducativas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_programa` FOREIGN KEY (`programaId`) REFERENCES `planeacionprogramas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_sede` FOREIGN KEY (`sedeId`) REFERENCES `planeacionsedeseducativas` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaSedes_vinculo_padre` FOREIGN KEY (`programaInstitucionId`, `programaId`, `institucionId`) REFERENCES `planeacionprogramainstituciones` (`id`, `programaId`, `institucionId`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacionprogramamodalidades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramamodalidades` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `vinculadoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `desvinculadoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidades_id_programa_modalidad` (`id`,`programaId`,`modalidadId`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidades_activa` (`programaId`,`modalidadId`,`vigente`),
  KEY `idx_PlaneacionProgramaModalidades_programa_estado` (`programaId`,`estado`),
  KEY `idx_PlaneacionProgramaModalidades_modalidad_estado` (`modalidadId`,`estado`),
  CONSTRAINT `fk_PlaneacionProgramaModalidades_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `planeacionmodalidadesalimentarias` (`id`),
  CONSTRAINT `fk_PlaneacionProgramaModalidades_programa` FOREIGN KEY (`programaId`) REFERENCES `planeacionprogramas` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacionprogramamodalidadgruposbeneficiarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramamodalidadgruposbeneficiarios` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaModalidadId` int(10) unsigned NOT NULL,
  `programaId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned NOT NULL,
  `grupoBeneficiarioId` int(10) unsigned NOT NULL,
  `grupoCodigo` varchar(40) NOT NULL,
  `grupoNombre` varchar(160) NOT NULL,
  `vigenciaDesde` date NOT NULL,
  `vigenciaHasta` date DEFAULT NULL,
  `fechaReferenciaEdad` date NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `cancelada` tinyint(1) NOT NULL DEFAULT 0,
  `vigente` tinyint(1) DEFAULT 1,
  `configuradoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `cerradoAt` datetime DEFAULT NULL,
  `canceladaAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupos_id_contexto` (`id`,`programaModalidadId`,`programaId`,`modalidadId`),
  UNIQUE KEY `uq_PPModalidadGrupo_id_contexto_completo` (`id`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_programa_modalidad_estado` (`programaId`,`modalidadId`,`estado`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_activacion` (`vigente`,`vigenciaDesde`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_grupo_estado` (`grupoBeneficiarioId`,`estado`),
  KEY `fk_PlaneacionProgramaModalidadGrupos_ciclo_modalidad` (`programaModalidadId`,`programaId`,`modalidadId`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_aplicacion` (`programaModalidadId`,`grupoBeneficiarioId`,`cancelada`,`vigenciaDesde`,`vigenciaHasta`),
  KEY `idx_PlaneacionProgramaModalidadGrupos_ciclo_fecha` (`programaModalidadId`,`cancelada`,`vigenciaDesde`,`vigenciaHasta`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadGrupos_ciclo_modalidad` FOREIGN KEY (`programaModalidadId`, `programaId`, `modalidadId`) REFERENCES `planeacionprogramamodalidades` (`id`, `programaId`, `modalidadId`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadGrupos_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `planeaciongruposbeneficiarios` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=63 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacionprogramamodalidadgruporangosedad`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramamodalidadgruporangosedad` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaModalidadGrupoId` int(10) unsigned NOT NULL,
  `edadMinima` smallint(5) unsigned NOT NULL,
  `edadMaxima` smallint(5) unsigned NOT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionProgramaModalidadGrupoRangos_intervalo` (`programaModalidadGrupoId`,`edadMinima`,`edadMaxima`),
  KEY `idx_PlaneacionProgramaModalidadGrupoRangos_grupo` (`programaModalidadGrupoId`),
  CONSTRAINT `fk_PlaneacionProgramaModalidadGrupoRangos_configuracion` FOREIGN KEY (`programaModalidadGrupoId`) REFERENCES `planeacionprogramamodalidadgruposbeneficiarios` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=70 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacionprogramasedesjornadasmodalidades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramasedesjornadasmodalidades` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaSedeId` int(10) unsigned NOT NULL,
  `programaId` int(10) unsigned NOT NULL,
  `sedeId` int(10) unsigned NOT NULL,
  `jornadaId` int(10) unsigned NOT NULL,
  `programaModalidadId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned NOT NULL,
  `vigenciaDesde` date NOT NULL,
  `vigenciaHasta` date DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `configuradoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `cerradoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PPSJM_id_contexto` (`id`,`programaSedeId`,`programaId`,`sedeId`,`jornadaId`,`programaModalidadId`,`modalidadId`),
  UNIQUE KEY `uq_PPSJM_jornada_activa` (`programaSedeId`,`jornadaId`,`vigente`),
  KEY `idx_PPSJM_programa_sede_estado` (`programaId`,`sedeId`,`estado`),
  KEY `idx_PPSJM_modalidad_estado` (`programaModalidadId`,`estado`),
  KEY `fk_PPSJM_programa_sede` (`programaSedeId`,`programaId`,`sedeId`),
  KEY `fk_PPSJM_jornada` (`jornadaId`),
  KEY `fk_PPSJM_modalidad` (`programaModalidadId`,`programaId`,`modalidadId`),
  CONSTRAINT `fk_PPSJM_jornada` FOREIGN KEY (`jornadaId`) REFERENCES `planeacionjornadasalimentarias` (`id`),
  CONSTRAINT `fk_PPSJM_modalidad` FOREIGN KEY (`programaModalidadId`, `programaId`, `modalidadId`) REFERENCES `planeacionprogramamodalidades` (`id`, `programaId`, `modalidadId`),
  CONSTRAINT `fk_PPSJM_programa_sede` FOREIGN KEY (`programaSedeId`, `programaId`, `sedeId`) REFERENCES `planeacionprogramasedes` (`id`, `programaId`, `sedeId`),
  CONSTRAINT `chk_PPSJM_vigencia` CHECK (`estado` = 1 and `vigente` is not null and `vigente` = 1 and `cerradoAt` is null and (`vigenciaHasta` is null or `vigenciaHasta` >= `vigenciaDesde`) or `estado` = 0 and `vigente` is null and `cerradoAt` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacionprogramasedejornadamodalidadgrupos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramasedejornadamodalidadgrupos` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaSedeJornadaModalidadId` int(10) unsigned NOT NULL,
  `programaSedeId` int(10) unsigned NOT NULL,
  `programaModalidadGrupoId` int(10) unsigned NOT NULL,
  `programaModalidadId` int(10) unsigned NOT NULL,
  `programaId` int(10) unsigned NOT NULL,
  `sedeId` int(10) unsigned NOT NULL,
  `jornadaId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned NOT NULL,
  `grupoBeneficiarioId` int(10) unsigned NOT NULL,
  `vigenciaDesde` date NOT NULL,
  `vigenciaHasta` date DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `vigente` tinyint(1) DEFAULT 1,
  `configuradoAt` datetime NOT NULL DEFAULT current_timestamp(),
  `cerradoAt` datetime DEFAULT NULL,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PPSJMG_id_contexto` (`id`,`programaSedeJornadaModalidadId`,`programaSedeId`,`programaModalidadGrupoId`,`programaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  UNIQUE KEY `uq_PPSJMG_cobertura_contexto` (`id`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  UNIQUE KEY `uq_PPSJMG_grupo_vigente` (`programaSedeJornadaModalidadId`,`grupoBeneficiarioId`,`vigente`),
  KEY `idx_PPSJMG_programa_sede_jornada` (`programaId`,`sedeId`,`jornadaId`,`estado`),
  KEY `fk_PPSJMG_contexto_sede` (`programaSedeJornadaModalidadId`,`programaSedeId`,`programaId`,`sedeId`,`jornadaId`,`programaModalidadId`,`modalidadId`),
  KEY `fk_PPSJMG_contexto_nutricional` (`programaModalidadGrupoId`,`programaModalidadId`,`programaId`,`modalidadId`,`grupoBeneficiarioId`),
  CONSTRAINT `fk_PPSJMG_contexto_nutricional` FOREIGN KEY (`programaModalidadGrupoId`, `programaModalidadId`, `programaId`, `modalidadId`, `grupoBeneficiarioId`) REFERENCES `planeacionprogramamodalidadgruposbeneficiarios` (`id`, `programaModalidadId`, `programaId`, `modalidadId`, `grupoBeneficiarioId`),
  CONSTRAINT `fk_PPSJMG_contexto_sede` FOREIGN KEY (`programaSedeJornadaModalidadId`, `programaSedeId`, `programaId`, `sedeId`, `jornadaId`, `programaModalidadId`, `modalidadId`) REFERENCES `planeacionprogramasedesjornadasmodalidades` (`id`, `programaSedeId`, `programaId`, `sedeId`, `jornadaId`, `programaModalidadId`, `modalidadId`),
  CONSTRAINT `chk_PPSJMG_vigencia` CHECK (`estado` = 1 and `vigente` is not null and `vigente` = 1 and `cerradoAt` is null and (`vigenciaHasta` is null or `vigenciaHasta` >= `vigenciaDesde`) or `estado` = 0 and `vigente` is null and `cerradoAt` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacioncoberturas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacioncoberturas` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaId` int(10) unsigned NOT NULL,
  `sedeId` int(10) unsigned NOT NULL,
  `programaSedeJornadaModalidadId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned NOT NULL,
  `jornadaId` int(10) unsigned NOT NULL,
  `grupoBeneficiarioId` int(10) unsigned NOT NULL,
  `programaSedeJornadaModalidadGrupoId` int(10) unsigned NOT NULL,
  `cantidad` int(10) unsigned NOT NULL,
  `version` int(10) unsigned NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PlaneacionCoberturas_contexto_sede_jornada_grupo` (`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  KEY `idx_PlaneacionCoberturas_programa_modalidad` (`programaId`,`modalidadId`),
  KEY `idx_PlaneacionCoberturas_sede` (`sedeId`),
  KEY `idx_PlaneacionCoberturas_grupo` (`grupoBeneficiarioId`),
  KEY `fk_PlaneacionCoberturas_modalidad` (`modalidadId`),
  KEY `idx_PlaneacionCoberturas_operacion` (`programaSedeJornadaModalidadGrupoId`),
  KEY `fk_PlaneacionCoberturas_operacion` (`programaSedeJornadaModalidadGrupoId`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  CONSTRAINT `fk_PlaneacionCoberturas_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `planeaciongruposbeneficiarios` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturas_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `planeacionmodalidadesalimentarias` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturas_operacion` FOREIGN KEY (`programaSedeJornadaModalidadGrupoId`, `programaSedeJornadaModalidadId`, `programaId`, `sedeId`, `jornadaId`, `modalidadId`, `grupoBeneficiarioId`) REFERENCES `planeacionprogramasedejornadamodalidadgrupos` (`id`, `programaSedeJornadaModalidadId`, `programaId`, `sedeId`, `jornadaId`, `modalidadId`, `grupoBeneficiarioId`),
  CONSTRAINT `fk_PlaneacionCoberturas_programa` FOREIGN KEY (`programaId`) REFERENCES `planeacionprogramas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturas_sede` FOREIGN KEY (`sedeId`) REFERENCES `planeacionsedeseducativas` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=114 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `planeacioncoberturashistorial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacioncoberturashistorial` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `coberturaId` int(10) unsigned NOT NULL,
  `programaId` int(10) unsigned NOT NULL,
  `sedeId` int(10) unsigned NOT NULL,
  `programaSedeJornadaModalidadId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned NOT NULL,
  `jornadaId` int(10) unsigned NOT NULL,
  `grupoBeneficiarioId` int(10) unsigned NOT NULL,
  `programaSedeJornadaModalidadGrupoId` int(10) unsigned NOT NULL,
  `cantidadAnterior` int(10) unsigned DEFAULT NULL,
  `cantidadNueva` int(10) unsigned NOT NULL,
  `versionAnterior` int(10) unsigned DEFAULT NULL,
  `versionNueva` int(10) unsigned NOT NULL,
  `accion` enum('CREACION','ACTUALIZACION') NOT NULL,
  `origen` enum('MANUAL','IMPORTACION') NOT NULL,
  `motivo` varchar(500) NOT NULL,
  `usuarioId` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_PlaneacionCoberturasHistorial_cobertura_fecha` (`coberturaId`,`createdAt`),
  KEY `idx_PlaneacionCoberturasHistorial_contexto_fecha` (`programaId`,`sedeId`,`modalidadId`,`grupoBeneficiarioId`,`createdAt`),
  KEY `idx_PlaneacionCoberturasHistorial_usuario_fecha` (`usuarioId`,`createdAt`),
  KEY `fk_PlaneacionCoberturasHistorial_sede` (`sedeId`),
  KEY `fk_PlaneacionCoberturasHistorial_modalidad` (`modalidadId`),
  KEY `fk_PlaneacionCoberturasHistorial_grupo` (`grupoBeneficiarioId`),
  KEY `idx_PlaneacionCoberturasHistorial_operacion_fecha` (`programaSedeJornadaModalidadGrupoId`,`createdAt`),
  KEY `fk_PlaneacionCoberturasHistorial_operacion` (`programaSedeJornadaModalidadGrupoId`,`programaSedeJornadaModalidadId`,`programaId`,`sedeId`,`jornadaId`,`modalidadId`,`grupoBeneficiarioId`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_cobertura` FOREIGN KEY (`coberturaId`) REFERENCES `planeacioncoberturas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_grupo` FOREIGN KEY (`grupoBeneficiarioId`) REFERENCES `planeaciongruposbeneficiarios` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_modalidad` FOREIGN KEY (`modalidadId`) REFERENCES `planeacionmodalidadesalimentarias` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_operacion` FOREIGN KEY (`programaSedeJornadaModalidadGrupoId`, `programaSedeJornadaModalidadId`, `programaId`, `sedeId`, `jornadaId`, `modalidadId`, `grupoBeneficiarioId`) REFERENCES `planeacionprogramasedejornadamodalidadgrupos` (`id`, `programaSedeJornadaModalidadId`, `programaId`, `sedeId`, `jornadaId`, `modalidadId`, `grupoBeneficiarioId`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_programa` FOREIGN KEY (`programaId`) REFERENCES `planeacionprogramas` (`id`),
  CONSTRAINT `fk_PlaneacionCoberturasHistorial_sede` FOREIGN KEY (`sedeId`) REFERENCES `planeacionsedeseducativas` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=159 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

