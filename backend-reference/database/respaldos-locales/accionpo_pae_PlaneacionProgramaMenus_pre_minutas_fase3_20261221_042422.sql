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
-- Table structure for table `planeacionprogramamenus`
--

DROP TABLE IF EXISTS `planeacionprogramamenus`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `planeacionprogramamenus` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `programaModalidadId` int(10) unsigned DEFAULT NULL,
  `programaId` int(10) unsigned NOT NULL,
  `modalidadId` int(10) unsigned DEFAULT NULL,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(160) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT 1,
  `createdBy` int(11) DEFAULT NULL,
  `updatedBy` int(11) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_PPMenu_codigo` (`codigo`),
  UNIQUE KEY `uq_PPMenu_nombre_programa` (`programaId`,`nombre`),
  UNIQUE KEY `uq_PPMenu_id_programa` (`id`,`programaId`),
  UNIQUE KEY `uq_PPMenu_nombre_contexto` (`programaModalidadId`,`nombre`),
  UNIQUE KEY `uq_PPMenu_id_contexto` (`id`,`programaModalidadId`),
  KEY `idx_PPMenu_contexto` (`programaId`,`modalidadId`,`estado`),
  KEY `fk_PPMenu_contexto` (`programaModalidadId`,`programaId`,`modalidadId`),
  KEY `idx_PPMenu_programa_estado` (`programaId`,`estado`),
  CONSTRAINT `fk_PPMenu_contexto` FOREIGN KEY (`programaModalidadId`, `programaId`, `modalidadId`) REFERENCES `planeacionprogramamodalidades` (`id`, `programaId`, `modalidadId`),
  CONSTRAINT `fk_PPMenu_programa_directo` FOREIGN KEY (`programaId`) REFERENCES `planeacionprogramas` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `planeacionprogramamenus`
--

LOCK TABLES `planeacionprogramamenus` WRITE;
/*!40000 ALTER TABLE `planeacionprogramamenus` DISABLE KEYS */;
/*!40000 ALTER TABLE `planeacionprogramamenus` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-21  4:24:22
