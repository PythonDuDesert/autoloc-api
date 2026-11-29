-- AutoLoc : données métier de démonstration
-- Ce fichier est exécuté automatiquement par Spring Boot.
-- Le schéma est créé/mis à jour par Hibernate.
-- Les utilisateurs sont gérés par UtilisateurDataInitializer.
--
-- INSERT IGNORE rend le seed idempotent : relancer l'application
-- ne provoque pas d'erreur sur les données déjà présentes.

INSERT IGNORE INTO `agence` (`id_agence`, `adresse`, `nom`, `telephone`, `ville`) VALUES
(1, '12 rue de Rivoli', 'AutoLoc Paris Centre', '01 40 00 11 22', 'Paris'),
(2, '5 cours Lafayette', 'AutoLoc Lyon Part-Dieu', '04 72 00 33 44', 'Lyon'),
(3, '28 boulevard d\ Athènes', 'AutoLoc Marseille Gare', '04 91 00 55 66', 'Marseille');

INSERT IGNORE INTO `client` (`id_client`, `date_inscription`, `email`, `nom`, `num_permis`, `prenom`, `telephone`) VALUES
(1, '2026-08-29', 'claire.martin@example.com', 'Martin', 'P-100001', 'Claire', '06 11 22 33 44'),
(2, '2026-10-18', 'hugo.durand@example.com', 'Durand', 'P-100002', 'Hugo', '06 55 66 77 88'),
(3, '2026-11-17', 'ines.bernard@example.com', 'Bernard', 'P-100003', 'Inès', '06 99 00 11 22');

INSERT IGNORE INTO `equipement` (`id_equipement`, `libelle`) VALUES
(6, 'Attelage'),
(3, 'Bluetooth'),
(4, 'Caméra de recul'),
(1, 'Climatisation'),
(2, 'GPS'),
(5, 'Siège bébé');

INSERT IGNORE INTO `vehicule` (`id_vehicule`, `categorie`, `immatriculation`, `marque`, `modele`, `statut`, `tarif_journalier`, `agence_id_agence`) VALUES
(1, 'CITADINE', 'AB-123-CD', 'Peugeot', '208', 'DISPONIBLE', 39.00, 1),
(2, 'CITADINE', 'CD-456-EF', 'Renault', 'Clio', 'DISPONIBLE', 42.00, 2),
(3, 'BERLINE', 'EF-789-GH', 'Volkswagen', 'Golf', 'DISPONIBLE', 59.00, 1),
(4, 'SUV', 'GH-012-IJ', 'Peugeot', '3008', 'LOUE', 79.00, 2),
(5, 'SUV', 'IJ-345-KL', 'Toyota', 'RAV4', 'DISPONIBLE', 85.00, 3),
(6, 'UTILITAIRE', 'KL-678-MN', 'Renault', 'Master', 'MAINTENANCE', 95.00, 3);

INSERT IGNORE INTO `maintenance` (`id_maintenance`, `date_debut`, `date_fin`, `description`, `vehicule_id_vehicule`) VALUES
(1, '2026-11-25', '2026-12-01', 'Remplacement des plaquettes de frein et révision complète', 6),
(2, '2026-09-28', '2026-09-30', 'Changement des pneus avant', 4);

INSERT IGNORE INTO `vehicle_equipment` (`id_vehicule`, `id_equipement`) VALUES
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

INSERT IGNORE INTO `reservation` (`id_reservation`, `date_debut`, `date_fin`, `statut`, `client_id_client`, `vehicule_id_vehicule`, `id_utilisateur`) VALUES
(1, '2026-11-24', '2026-11-29', 'CONFIRMEE', 1, 4, NULL),
(2, '2026-12-02', '2026-12-06', 'En_ATTENTE', 2, 3, NULL),
(3, '2026-11-07', '2026-11-12', 'TERMINEE', 3, 1, NULL),
(4, '2026-12-09', '2026-12-11', 'ANNULEE', 1, 2, NULL),
(5, '2026-12-07', '2026-12-09', 'ANNULEE', NULL, 1, NULL),
(6, '2026-11-28', '2026-11-29', 'ANNULEE', NULL, 1, NULL);

INSERT IGNORE INTO `contrat` (`id_contrat`, `date_signature`, `montant_total`, `valide`, `id_reservation`) VALUES
(1, '2026-11-24', 395.00, b'1', 1),
(2, '2026-11-07', 195.00, b'1', 3);

INSERT IGNORE INTO `paiement` (`id_paiement`, `date_paiement`, `mode_paiement`, `montant`, `contrat_id_contrat`) VALUES
(1, '2026-11-24', 'CARTE', 150.00, 1),
(2, '2026-11-07', 'VIREMENT', 195.00, 2);
