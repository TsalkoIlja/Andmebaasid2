-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 02, 2026 at 05:00 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `transaktsioon`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `spTeeTellimus` (IN `p_ToodeId` INT, IN `p_TellitudKogus` INT, IN `p_TellimusId` INT, IN `p_Email` VARCHAR(50))   BEGIN
    -- Veakäsitleja: kui tekib viga (näiteks CHECK-piirang või duplikaat ID), 
    -- tehakse automaatselt ROLLBACK
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Viga! Tehing tühistati (Rolled Back)' AS Status;
    END;

    -- Alustame transaktsiooni
    START TRANSACTION;

        -- 1. Vähendame laoseisu laos
        UPDATE tblLadu 
        SET Laoseis = Laoseis - p_TellitudKogus 
        WHERE ToodeId = p_ToodeId;

        -- 2. Lisame uue tellimuse tabelisse
        INSERT INTO tblTellimus (TellimusId, ToodeId, Kogus, KliendiEmail)
        VALUES (p_TellimusId, p_ToodeId, p_TellitudKogus, p_Email);

    -- Kui kõik õnnestus, kinnitame transaktsiooni
    COMMIT;
    SELECT 'Tellimus edukalt vormistatud ja tehing kinnitatud (Committed)!' AS Status;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `spUlekanne` ()   BEGIN
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Viga! Tehing tühistati (Transaction Rolled Back)' AS Status;
    END;

    -- Alustame transaktsiooni
    START TRANSACTION;

        -- Esimene UPDATE õnnestub ajutiselt (1000 + 1000 = 2000)
        UPDATE tblHoiusarve 
        SET Saldo = Saldo + 1000 
        WHERE KontoId = 1 AND KliendiNr = 201;

        -- Teine UPDATE ebaõnnestub (500 - 1000 = -500 < 0 -> CHECK piirangu viga)
        UPDATE tblArveldusarve 
        SET Saldo = Saldo - 1000 
        WHERE KontoId = 1 AND KliendiNr = 201;

    -- Kui kõik õnnestuks (siia koodini vea tõttu ei jõuta)
    COMMIT;
    SELECT 'Ülekanne õnnestus (Transaction Committed)' AS Status;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `tblarveldusarve`
--

CREATE TABLE `tblarveldusarve` (
  `KontoId` int(11) NOT NULL,
  `KliendiNr` int(11) DEFAULT NULL,
  `Omanik` varchar(30) DEFAULT NULL,
  `Saldo` decimal(10,2) DEFAULT NULL CHECK (`Saldo` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tblarveldusarve`
--

INSERT INTO `tblarveldusarve` (`KontoId`, `KliendiNr`, `Omanik`, `Saldo`) VALUES
(1, 201, 'Mari Maasikas', 300.00);

-- --------------------------------------------------------

--
-- Table structure for table `tblhoiusarve`
--

CREATE TABLE `tblhoiusarve` (
  `KontoId` int(11) NOT NULL,
  `KliendiNr` int(11) DEFAULT NULL,
  `Omanik` varchar(30) DEFAULT NULL,
  `Saldo` decimal(10,2) DEFAULT NULL CHECK (`Saldo` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tblhoiusarve`
--

INSERT INTO `tblhoiusarve` (`KontoId`, `KliendiNr`, `Omanik`, `Saldo`) VALUES
(1, 201, 'Mari Maasikas', 4200.00);

-- --------------------------------------------------------

--
-- Table structure for table `tblladu`
--

CREATE TABLE `tblladu` (
  `ToodeId` int(11) NOT NULL,
  `TooteNimi` varchar(30) DEFAULT NULL,
  `Laoseis` int(11) DEFAULT NULL CHECK (`Laoseis` >= 0),
  `Hind` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tblladu`
--

INSERT INTO `tblladu` (`ToodeId`, `TooteNimi`, `Laoseis`, `Hind`) VALUES
(1, 'Nutitelefon', 8, 500.00),
(2, 'Sülearvuti', 5, 1200.00),
(3, 'Kõrvaklapid', 20, 80.00);

-- --------------------------------------------------------

--
-- Table structure for table `tbltellimus`
--

CREATE TABLE `tbltellimus` (
  `TellimusId` int(11) NOT NULL,
  `ToodeId` int(11) DEFAULT NULL,
  `Kogus` int(11) DEFAULT NULL,
  `KliendiEmail` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tbltellimus`
--

INSERT INTO `tbltellimus` (`TellimusId`, `ToodeId`, `Kogus`, `KliendiEmail`) VALUES
(1, 1, 1, 'mari@mail.ee'),
(2, 2, 1, 'tiit@mail.ee'),
(3, 3, 2, 'katrin@mail.ee'),
(4, 1, 2, 'juhan@mail.ee');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `tblarveldusarve`
--
ALTER TABLE `tblarveldusarve`
  ADD PRIMARY KEY (`KontoId`);

--
-- Indexes for table `tblhoiusarve`
--
ALTER TABLE `tblhoiusarve`
  ADD PRIMARY KEY (`KontoId`);

--
-- Indexes for table `tblladu`
--
ALTER TABLE `tblladu`
  ADD PRIMARY KEY (`ToodeId`);

--
-- Indexes for table `tbltellimus`
--
ALTER TABLE `tbltellimus`
  ADD PRIMARY KEY (`TellimusId`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
