-- AutoLoc : dump complet pour import automatique de la base.
-- Inclut les données métier de autoloc_db.sql ainsi que l'authentification
-- persistante (table utilisateur + comptes BCrypt).
--
-- Tables incluses :
-- agence, client, contrat, employe, equipement, maintenance,
-- paiement, reservation, utilisateur, vehicle_equipment, vehicule.
--
-- Ce fichier est autonome et peut remplacer autoloc_db_auth.sql
-- pour initialiser autoloc_db avec l'ensemble des données.

-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1:3306
-- Généré le : dim. 29 nov. 2026 à 21:50
-- Version du serveur : 9.1.0
-- Version de PHP : 8.3.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `autoloc_db`
--

-- --------------------------------------------------------

--
-- Structure de la table `agence`
--

DROP TABLE IF EXISTS `agence`;
CREATE TABLE IF NOT EXISTS `agence` (
  `id_agence` bigint NOT NULL AUTO_INCREMENT,
  `adresse` varchar(150) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `telephone` varchar(30) NOT NULL,
  `ville` varchar(80) NOT NULL,
  PRIMARY KEY (`id_agence`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `agence`
--

INSERT INTO `agence` (`id_agence`, `adresse`, `nom`, `telephone`, `ville`) VALUES
(1, '12 rue de Rivoli', 'AutoLoc Paris Centre', '01 40 00 11 22', 'Paris'),
(2, '5 cours Lafayette', 'AutoLoc Lyon Part-Dieu', '04 72 00 33 44', 'Lyon'),
(3, '28 boulevard d\'Athènes', 'AutoLoc Marseille Gare', '04 91 00 55 66', 'Marseille');

-- --------------------------------------------------------

--
-- Structure de la table `client`
--

DROP TABLE IF EXISTS `client`;
CREATE TABLE IF NOT EXISTS `client` (
  `id_client` bigint NOT NULL AUTO_INCREMENT,
  `date_inscription` date NOT NULL,
  `email` varchar(120) NOT NULL,
  `nom` varchar(80) NOT NULL,
  `num_permis` varchar(50) NOT NULL,
  `prenom` varchar(80) NOT NULL,
  `telephone` varchar(30) NOT NULL,
  PRIMARY KEY (`id_client`),
  UNIQUE KEY `UKbfgjs3fem0hmjhvih80158x29` (`email`),
  UNIQUE KEY `UKascd2ochs32doufnbtkuxkjlv` (`num_permis`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `client`
--

INSERT INTO `client` (`id_client`, `date_inscription`, `email`, `nom`, `num_permis`, `prenom`, `telephone`) VALUES
(1, '2026-08-29', 'claire.martin@example.com', 'Martin', 'P-100001', 'Claire', '06 11 22 33 44'),
(2, '2026-10-18', 'hugo.durand@example.com', 'Durand', 'P-100002', 'Hugo', '06 55 66 77 88'),
(3, '2026-11-17', 'ines.bernard@example.com', 'Bernard', 'P-100003', 'Inès', '06 99 00 11 22');

-- --------------------------------------------------------

--
-- Structure de la table `contrat`
--

DROP TABLE IF EXISTS `contrat`;
CREATE TABLE IF NOT EXISTS `contrat` (
  `id_contrat` bigint NOT NULL AUTO_INCREMENT,
  `date_signature` date NOT NULL,
  `montant_total` decimal(10,2) NOT NULL,
  `valide` bit(1) NOT NULL,
  `id_reservation` bigint DEFAULT NULL,
  PRIMARY KEY (`id_contrat`),
  UNIQUE KEY `UKmrx52fsq1wko0gof9tkabgjj1` (`id_reservation`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `contrat`
--

INSERT INTO `contrat` (`id_contrat`, `date_signature`, `montant_total`, `valide`, `id_reservation`) VALUES
(1, '2026-11-24', 395.00, b'1', 1),
(2, '2026-11-07', 195.00, b'1', 3);

-- --------------------------------------------------------

--
-- Structure de la table `employe`
--

DROP TABLE IF EXISTS `employe`;
CREATE TABLE IF NOT EXISTS `employe` (
  `id_employe` bigint NOT NULL AUTO_INCREMENT,
  `nom` varchar(80) NOT NULL,
  `prenom` varchar(80) NOT NULL,
  `role` enum('AGENT','MANAGER') NOT NULL,
  `agence_id_agence` bigint DEFAULT NULL,
  PRIMARY KEY (`id_employe`),
  KEY `FKfydt4bdn1l66w8q1ra8owp953` (`agence_id_agence`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `equipement`
--

DROP TABLE IF EXISTS `equipement`;
CREATE TABLE IF NOT EXISTS `equipement` (
  `id_equipement` bigint NOT NULL AUTO_INCREMENT,
  `libelle` varchar(100) NOT NULL,
  PRIMARY KEY (`id_equipement`),
  UNIQUE KEY `UKc747mqqamhk4ivqjvcj32xeip` (`libelle`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `equipement`
--

INSERT INTO `equipement` (`id_equipement`, `libelle`) VALUES
(6, 'Attelage'),
(3, 'Bluetooth'),
(4, 'Caméra de recul'),
(1, 'Climatisation'),
(2, 'GPS'),
(5, 'Siège bébé');

-- --------------------------------------------------------

--
-- Structure de la table `maintenance`
--

DROP TABLE IF EXISTS `maintenance`;
CREATE TABLE IF NOT EXISTS `maintenance` (
  `id_maintenance` bigint NOT NULL AUTO_INCREMENT,
  `date_debut` date NOT NULL,
  `date_fin` date NOT NULL,
  `description` varchar(255) NOT NULL,
  `vehicule_id_vehicule` bigint DEFAULT NULL,
  PRIMARY KEY (`id_maintenance`),
  KEY `FK8dnubj93blb22dqhm9irlowe2` (`vehicule_id_vehicule`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `maintenance`
--

INSERT INTO `maintenance` (`id_maintenance`, `date_debut`, `date_fin`, `description`, `vehicule_id_vehicule`) VALUES
(1, '2026-11-25', '2026-12-01', 'Remplacement des plaquettes de frein et révision complète', 6),
(2, '2026-09-28', '2026-09-30', 'Changement des pneus avant', 4);

-- --------------------------------------------------------

--
-- Structure de la table `paiement`
--

DROP TABLE IF EXISTS `paiement`;
CREATE TABLE IF NOT EXISTS `paiement` (
  `id_paiement` bigint NOT NULL AUTO_INCREMENT,
  `date_paiement` date NOT NULL,
  `mode_paiement` enum('CARTE','ESPECES','VIREMENT') NOT NULL,
  `montant` decimal(10,2) NOT NULL,
  `contract_id_contrat` bigint DEFAULT NULL,
  `contrat_id_contrat` bigint DEFAULT NULL,
  PRIMARY KEY (`id_paiement`),
  KEY `FK786mib9jtb1oddagkbkham2ch` (`contract_id_contrat`),
  KEY `FKmkvgy277gmjwe92vx1r707nq7` (`contrat_id_contrat`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `paiement`
--

INSERT INTO `paiement` (`id_paiement`, `date_paiement`, `mode_paiement`, `montant`, `contract_id_contrat`, `contrat_id_contrat`) VALUES
(1, '2026-11-24', 'CARTE', 150.00, NULL, 1),
(2, '2026-11-07', 'VIREMENT', 195.00, NULL, 2);

-- --------------------------------------------------------

--
-- Structure de la table `reservation`
--

DROP TABLE IF EXISTS `reservation`;
CREATE TABLE IF NOT EXISTS `reservation` (
  `id_reservation` bigint NOT NULL AUTO_INCREMENT,
  `date_debut` date NOT NULL,
  `date_fin` date NOT NULL,
  `statut` enum('ANNULEE','CONFIRMEE','En_ATTENTE','TERMINEE') NOT NULL,
  `client_id_client` bigint DEFAULT NULL,
  `vehicule_id_vehicule` bigint DEFAULT NULL,
  `contrat_id_contrat` bigint DEFAULT NULL,
  `id_utilisateur` bigint DEFAULT NULL,
  PRIMARY KEY (`id_reservation`),
  UNIQUE KEY `UKpvfq9awmp5eyjmtu0jeeg29ax` (`contrat_id_contrat`),
  KEY `FK3n2p75a8yexgnchlxy23v1h1g` (`client_id_client`),
  KEY `FK8j6c6w5yeu8g1fcn6b9q5ctke` (`vehicule_id_vehicule`),
  KEY `FK3kt9mawec4sqdm8j6830e8yp9` (`id_utilisateur`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `reservation`
--

INSERT INTO `reservation` (`id_reservation`, `date_debut`, `date_fin`, `statut`, `client_id_client`, `vehicule_id_vehicule`, `contrat_id_contrat`, `id_utilisateur`) VALUES
(1, '2026-11-24', '2026-11-29', 'CONFIRMEE', 1, 4, NULL, NULL),
(2, '2026-12-02', '2026-12-06', 'En_ATTENTE', 2, 3, NULL, NULL),
(3, '2026-11-07', '2026-11-12', 'TERMINEE', 3, 1, NULL, NULL),
(4, '2026-12-09', '2026-12-11', 'ANNULEE', 1, 2, NULL, NULL),
(5, '2026-12-07', '2026-12-09', 'ANNULEE', NULL, 1, NULL, 4),
(6, '2026-11-28', '2026-11-29', 'ANNULEE', NULL, 1, NULL, 4);

-- --------------------------------------------------------

--
-- Structure de la table `utilisateur`
--

DROP TABLE IF EXISTS `utilisateur`;
CREATE TABLE IF NOT EXISTS `utilisateur` (
  `id_utilisateur` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('USER','ADMIN') NOT NULL DEFAULT 'USER',
  `client_id_client` bigint DEFAULT NULL,
  PRIMARY KEY (`id_utilisateur`),
  UNIQUE KEY `uk_utilisateur_username` (`username`),
  UNIQUE KEY `uk_utilisateur_client` (`client_id_client`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `utilisateur`
--

INSERT INTO `utilisateur` (`id_utilisateur`, `username`, `password`, `role`, `client_id_client`) VALUES
(1, 'student', '$2a$10$eTGPIAEYxPiZ3eWsmtvNFOMjPqV8ZHvQC00PiyG/W2XlPUEuWxnTe', 'USER', NULL),
(2, 'admin', '$2a$10$gxoJqxUdSt0Al8Vd5pHY2.j8pSg2y2eS9jiu02y899VJcjpkj8T3u', 'ADMIN', NULL),
(3, 'olivier', '$2a$10$2nbOzM4zgDJ77lpFC1y7uO92IK4fuvw52pEB9JFjN78is/zZrK6sW', 'USER', NULL),
(4, 'erwan', '$2a$10$jHD2OBlvkALVw032GqPVOusyKOGnBXXJhBnNKV6DY3LpcuVp9VDbS', 'USER', NULL);

-- --------------------------------------------------------

--
-- Structure de la table `vehicle_equipment`
--

DROP TABLE IF EXISTS `vehicle_equipment`;
CREATE TABLE IF NOT EXISTS `vehicle_equipment` (
  `id_vehicule` bigint NOT NULL,
  `id_equipement` bigint NOT NULL,
  PRIMARY KEY (`id_vehicule`,`id_equipement`),
  KEY `FK6s0h3ii9l6165h7whc3ymffku` (`id_equipement`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `vehicle_equipment`
--

INSERT INTO `vehicle_equipment` (`id_vehicule`, `id_equipement`) VALUES
(1, 1),
(2, 1),
(3, 1),
(4, 1),
(5, 1),
(2, 2),
(3, 2),
(4, 2),
(5, 2),
(1, 3),
(3, 3),
(4, 4),
(5, 6),
(6, 6);

-- --------------------------------------------------------

--
-- Structure de la table `vehicule`
--

DROP TABLE IF EXISTS `vehicule`;
CREATE TABLE IF NOT EXISTS `vehicule` (
  `id_vehicule` bigint NOT NULL AUTO_INCREMENT,
  `categorie` enum('BERLINE','CITADINE','SUV','UTILITAIRE') NOT NULL,
  `immatriculation` varchar(20) NOT NULL,
  `marque` varchar(50) NOT NULL,
  `modele` varchar(50) NOT NULL,
  `statut` enum('DISPONIBLE','LOUE','MAINTENANCE') NOT NULL,
  `tarif_journalier` decimal(10,2) NOT NULL,
  `agence_id_agence` bigint DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_vehicule`),
  UNIQUE KEY `UKdf1le5pjiypx9xuwo5d1w6sfk` (`immatriculation`),
  KEY `FKgxa8y6ru964oj7omf4f4xee0b` (`agence_id_agence`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `vehicule`
--

INSERT INTO `vehicule` (`id_vehicule`, `categorie`, `immatriculation`, `marque`, `modele`, `statut`, `tarif_journalier`, `agence_id_agence`, `image`) VALUES
(1, 'CITADINE', 'AB-123-CD', 'Peugeot', '208', 'DISPONIBLE', 39.00, 1, NULL),
(2, 'CITADINE', 'CD-456-EF', 'Renault', 'Clio', 'DISPONIBLE', 42.00, 2, NULL),
(3, 'BERLINE', 'EF-789-GH', 'Volkswagen', 'Golf', 'DISPONIBLE', 59.00, 1, NULL),
(4, 'SUV', 'GH-012-IJ', 'Peugeot', '3008', 'LOUE', 79.00, 2, NULL),
(5, 'SUV', 'IJ-345-KL', 'Toyota', 'RAV4', 'DISPONIBLE', 85.00, 3, NULL),
(6, 'UTILITAIRE', 'KL-678-MN', 'Renault', 'Master', 'MAINTENANCE', 95.00, 3, NULL);

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `contrat`
--
ALTER TABLE `contrat`
  ADD CONSTRAINT `FK6v68gqeivf8btuxy01n7cdvsn` FOREIGN KEY (`id_reservation`) REFERENCES `reservation` (`id_reservation`);

--
-- Contraintes pour la table `employe`
--
ALTER TABLE `employe`
  ADD CONSTRAINT `FKfydt4bdn1l66w8q1ra8owp953` FOREIGN KEY (`agence_id_agence`) REFERENCES `agence` (`id_agence`);

--
-- Contraintes pour la table `maintenance`
--
ALTER TABLE `maintenance`
  ADD CONSTRAINT `FK8dnubj93blb22dqhm9irlowe2` FOREIGN KEY (`vehicule_id_vehicule`) REFERENCES `vehicule` (`id_vehicule`);

--
-- Contraintes pour la table `paiement`
--
ALTER TABLE `paiement`
  ADD CONSTRAINT `FK786mib9jtb1oddagkbkham2ch` FOREIGN KEY (`contract_id_contrat`) REFERENCES `contrat` (`id_contrat`),
  ADD CONSTRAINT `FKmkvgy277gmjwe92vx1r707nq7` FOREIGN KEY (`contrat_id_contrat`) REFERENCES `contrat` (`id_contrat`);

--
-- Contraintes pour la table `reservation`
--
ALTER TABLE `reservation`
  ADD CONSTRAINT `FK3kt9mawec4sqdm8j6830e8yp9` FOREIGN KEY (`id_utilisateur`) REFERENCES `utilisateur` (`id_utilisateur`),
  ADD CONSTRAINT `FK3n2p75a8yexgnchlxy23v1h1g` FOREIGN KEY (`client_id_client`) REFERENCES `client` (`id_client`),
  ADD CONSTRAINT `FK8j6c6w5yeu8g1fcn6b9q5ctke` FOREIGN KEY (`vehicule_id_vehicule`) REFERENCES `vehicule` (`id_vehicule`),
  ADD CONSTRAINT `FKfssa561bvnwbka8aa13tl6ag5` FOREIGN KEY (`contrat_id_contrat`) REFERENCES `contrat` (`id_contrat`);

--
-- Contraintes pour la table `utilisateur`
--
ALTER TABLE `utilisateur`
  ADD CONSTRAINT `fk_utilisateur_client` FOREIGN KEY (`client_id_client`) REFERENCES `client` (`id_client`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Contraintes pour la table `vehicle_equipment`
--
ALTER TABLE `vehicle_equipment`
  ADD CONSTRAINT `FK6s0h3ii9l6165h7whc3ymffku` FOREIGN KEY (`id_equipement`) REFERENCES `equipement` (`id_equipement`),
  ADD CONSTRAINT `FKjmx3b104ht0mtotrhhb01y2cc` FOREIGN KEY (`id_vehicule`) REFERENCES `vehicule` (`id_vehicule`);

--
-- Contraintes pour la table `vehicule`
--
ALTER TABLE `vehicule`
  ADD CONSTRAINT `FKgxa8y6ru964oj7omf4f4xee0b` FOREIGN KEY (`agence_id_agence`) REFERENCES `agence` (`id_agence`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
