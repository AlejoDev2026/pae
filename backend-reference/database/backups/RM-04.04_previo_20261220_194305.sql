/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.19-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: accionpo_pae
-- ------------------------------------------------------
-- Server version	10.11.19-MariaDB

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

--
-- Table structure for table `planeacionprogramasedesjornadasmodalidades`
--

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
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `planeacionprogramasedesjornadasmodalidades`
--

LOCK TABLES `planeacionprogramasedesjornadasmodalidades` WRITE;
/*!40000 ALTER TABLE `planeacionprogramasedesjornadasmodalidades` DISABLE KEYS */;
INSERT INTO `planeacionprogramasedesjornadasmodalidades` VALUES
(1,31,5,1,1,29,2,'2030-01-01',NULL,1,1,'2026-12-16 19:34:46',NULL,355,355,'2026-12-16 19:34:46','2026-12-16 19:34:46'),
(2,31,5,1,2,30,3,'2030-01-01',NULL,1,1,'2026-12-16 19:34:46',NULL,355,355,'2026-12-16 19:34:46','2026-12-16 19:34:46'),
(3,32,5,2,1,29,2,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(4,32,5,2,2,30,3,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(5,32,5,2,3,29,2,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(6,33,5,3,1,29,2,'2030-01-01','2030-06-30',0,NULL,'2026-12-16 19:44:38','2026-12-16 20:17:35',355,355,'2026-12-16 19:44:38','2026-12-16 20:17:35'),
(7,33,5,3,1,29,2,'2030-07-01',NULL,1,1,'2026-12-16 20:17:35',NULL,355,355,'2026-12-16 20:17:35','2026-12-16 20:17:35'),
(8,33,5,3,2,29,2,'2030-01-01',NULL,1,1,'2026-12-17 11:25:41',NULL,355,355,'2026-12-17 11:25:41','2026-12-17 11:25:41');
/*!40000 ALTER TABLE `planeacionprogramasedesjornadasmodalidades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `planeacionprogramasedejornadamodalidadgrupos`
--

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
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `planeacionprogramasedejornadamodalidadgrupos`
--

LOCK TABLES `planeacionprogramasedejornadamodalidadgrupos` WRITE;
/*!40000 ALTER TABLE `planeacionprogramasedejornadamodalidadgrupos` DISABLE KEYS */;
INSERT INTO `planeacionprogramasedejornadamodalidadgrupos` VALUES
(1,1,31,55,29,5,1,1,2,2,'2030-01-01',NULL,1,1,'2026-12-16 19:34:46',NULL,355,355,'2026-12-16 19:34:46','2026-12-16 19:34:46'),
(2,1,31,56,29,5,1,1,2,3,'2030-01-01','2030-06-30',0,NULL,'2026-12-16 19:34:46','2026-12-16 19:39:18',355,355,'2026-12-16 19:34:46','2026-12-16 19:39:18'),
(3,2,31,57,30,5,1,2,3,2,'2030-01-01',NULL,1,1,'2026-12-16 19:34:46',NULL,355,355,'2026-12-16 19:34:46','2026-12-16 19:34:46'),
(4,2,31,58,30,5,1,2,3,4,'2030-01-01',NULL,1,1,'2026-12-16 19:34:46',NULL,355,355,'2026-12-16 19:34:46','2026-12-16 19:34:46'),
(5,2,31,59,30,5,1,2,3,5,'2030-01-01',NULL,1,1,'2026-12-16 19:34:46',NULL,355,355,'2026-12-16 19:34:46','2026-12-16 19:34:46'),
(6,3,32,60,29,5,2,1,2,4,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(7,3,32,61,29,5,2,1,2,5,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(8,4,32,57,30,5,2,2,3,2,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(9,4,32,62,30,5,2,2,3,3,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(10,5,32,55,29,5,2,3,2,2,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(11,5,32,56,29,5,2,3,2,3,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(12,5,32,60,29,5,2,3,2,4,'2030-01-01',NULL,1,1,'2026-12-16 19:36:52',NULL,355,355,'2026-12-16 19:36:52','2026-12-16 19:36:52'),
(13,6,33,55,29,5,3,1,2,2,'2030-01-01','2030-06-30',0,NULL,'2026-12-16 19:44:38','2026-12-16 20:17:35',355,355,'2026-12-16 19:44:38','2026-12-16 20:17:35'),
(14,7,33,55,29,5,3,1,2,2,'2030-07-01',NULL,1,1,'2026-12-16 20:17:35',NULL,355,355,'2026-12-16 20:17:35','2026-12-16 20:17:35'),
(16,1,31,56,29,5,1,1,2,3,'2030-01-01',NULL,1,1,'2026-12-17 10:38:14',NULL,355,355,'2026-12-17 10:38:14','2026-12-17 10:38:14'),
(18,8,33,56,29,5,3,2,2,3,'2030-01-01',NULL,1,1,'2026-12-17 11:25:41',NULL,355,355,'2026-12-17 11:25:41','2026-12-17 11:25:41');
/*!40000 ALTER TABLE `planeacionprogramasedejornadamodalidadgrupos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `planeacioncoberturas`
--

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
) ENGINE=InnoDB AUTO_INCREMENT=125 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `planeacioncoberturas`
--

LOCK TABLES `planeacioncoberturas` WRITE;
/*!40000 ALTER TABLE `planeacioncoberturas` DISABLE KEYS */;
INSERT INTO `planeacioncoberturas` VALUES
(114,5,1,1,2,1,3,16,121,3,355,355,'2026-12-17 10:38:14','2026-12-17 11:01:37'),
(115,5,3,7,2,1,2,14,121,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(116,5,2,3,2,1,5,7,121,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(117,5,2,3,2,1,4,6,121,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(118,5,2,4,3,2,2,8,202,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(119,5,2,4,3,2,3,9,202,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(120,5,1,1,2,1,2,1,121,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(121,5,1,2,3,2,5,5,202,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(122,5,1,2,3,2,2,3,202,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(123,5,1,2,3,2,4,4,202,1,355,355,'2026-12-17 11:01:37','2026-12-17 11:01:37'),
(124,5,3,8,2,2,3,18,82,1,355,355,'2026-12-17 11:25:41','2026-12-17 11:25:41');
/*!40000 ALTER TABLE `planeacioncoberturas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `planeacioncoberturashistorial`
--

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
) ENGINE=InnoDB AUTO_INCREMENT=172 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `planeacioncoberturashistorial`
--

LOCK TABLES `planeacioncoberturashistorial` WRITE;
/*!40000 ALTER TABLE `planeacioncoberturashistorial` DISABLE KEYS */;
INSERT INTO `planeacioncoberturashistorial` VALUES
(159,114,5,1,1,2,1,3,16,NULL,101,NULL,1,'CREACION','','TEST_RM04_integrada',355,'2026-12-17 10:38:14'),
(160,114,5,1,1,2,1,3,16,101,111,1,2,'ACTUALIZACION','MANUAL','TEST_RM04_manual',355,'2026-12-17 10:57:23'),
(161,115,5,3,7,2,1,2,14,NULL,121,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(162,116,5,2,3,2,1,5,7,NULL,121,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(163,117,5,2,3,2,1,4,6,NULL,121,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(164,118,5,2,4,3,2,2,8,NULL,202,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(165,119,5,2,4,3,2,3,9,NULL,202,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(166,120,5,1,1,2,1,2,1,NULL,121,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(167,114,5,1,1,2,1,3,16,111,121,2,3,'ACTUALIZACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(168,121,5,1,2,3,2,5,5,NULL,202,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(169,122,5,1,2,3,2,2,3,NULL,202,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(170,123,5,1,2,3,2,4,4,NULL,202,NULL,1,'CREACION','IMPORTACION','TEST_RM04_importacion',355,'2026-12-17 11:01:37'),
(171,124,5,3,8,2,2,3,18,NULL,82,NULL,1,'CREACION','','TEST_RM04_AM_PM',355,'2026-12-17 11:25:41');
/*!40000 ALTER TABLE `planeacioncoberturashistorial` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-20 19:43:05
