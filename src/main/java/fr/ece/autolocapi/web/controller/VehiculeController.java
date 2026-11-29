package fr.ece.autolocapi.web.controller;

import static fr.ece.autolocapi.web.Http.badRequest;
import static fr.ece.autolocapi.web.Http.conflict;
import static fr.ece.autolocapi.web.Http.notFound;

import fr.ece.autolocapi.domain.Vehicule;
import fr.ece.autolocapi.repository.AgenceRepository;
import fr.ece.autolocapi.repository.EquipementRepository;
import fr.ece.autolocapi.repository.VehiculeRepository;
import fr.ece.autolocapi.web.dto.Dtos.VehiculeDto;
import fr.ece.autolocapi.web.dto.Dtos.VehiculeRequest;
import jakarta.validation.Valid;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/vehicules")
@Transactional(readOnly = true)
public class VehiculeController {

    private final VehiculeRepository vehicules;
    private final AgenceRepository agences;
    private final EquipementRepository equipements;

    /** Dossier où sont stockées les photos envoyées (hors du jar). */
    @Value("${autoloc.photos.dir:uploads/photos}")
    private String photosDir;

    public VehiculeController(VehiculeRepository vehicules, AgenceRepository agences,
                              EquipementRepository equipements) {
        this.vehicules = vehicules;
        this.agences = agences;
        this.equipements = equipements;
    }

    @GetMapping
    public List<VehiculeDto> list() {
        return vehicules.findAllByOrderByMarqueAscModeleAsc().stream().map(VehiculeDto::from).toList();
    }

    @GetMapping("/{id}")
    public VehiculeDto get(@PathVariable Long id) {
        return VehiculeDto.from(find(id));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Transactional
    public VehiculeDto create(@Valid @RequestBody VehiculeRequest r) {
        Vehicule v = new Vehicule();
        apply(v, r, -1L);
        return VehiculeDto.from(vehicules.saveAndFlush(v));
    }

    @PutMapping("/{id}")
    @Transactional
    public VehiculeDto update(@PathVariable Long id, @Valid @RequestBody VehiculeRequest r) {
        Vehicule v = find(id);
        apply(v, r, id);
        return VehiculeDto.from(vehicules.saveAndFlush(v));
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Transactional
    public void delete(@PathVariable Long id) {
        Vehicule v = find(id);
        String photo = v.getPhoto();
        vehicules.delete(v);
        vehicules.flush();          // 409 si des réservations ou maintenances le référencent encore
        deletePhotoFile(photo);
    }

    /** Ajoute ou remplace la photo du véhicule (ADMIN : couvert par POST /api/vehicules/**). */
    @PostMapping(path = "/{id}/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @Transactional
    public VehiculeDto uploadPhoto(@PathVariable Long id, @RequestParam("file") MultipartFile file)
            throws IOException {
        Vehicule v = find(id);
        if (file.isEmpty()) {
            throw badRequest("Aucun fichier reçu.");
        }
        String ext = switch (String.valueOf(file.getContentType())) {
            case "image/jpeg" -> "jpg";
            case "image/png" -> "png";
            case "image/webp" -> "webp";
            default -> throw badRequest("Format accepté : JPG, PNG ou WEBP.");
        };

        Path dir = photosPath();
        Files.createDirectories(dir);
        // Nom généré côté serveur : aucun chemin ni nom de fichier venant du client n'est utilisé.
        String filename = "vehicule-" + v.getIdVehicule() + "-" + UUID.randomUUID() + "." + ext;
        file.transferTo(dir.resolve(filename));

        deletePhotoFile(v.getPhoto());
        v.setPhoto(filename);
        return VehiculeDto.from(vehicules.saveAndFlush(v));
    }

    @DeleteMapping("/{id}/photo")
    @Transactional
    public VehiculeDto deletePhoto(@PathVariable Long id) {
        Vehicule v = find(id);
        deletePhotoFile(v.getPhoto());
        v.setPhoto(null);
        return VehiculeDto.from(vehicules.saveAndFlush(v));
    }

    private Path photosPath() {
        return Paths.get(photosDir).toAbsolutePath().normalize();
    }

    private void deletePhotoFile(String filename) {
        if (filename == null) return;
        try {
            Files.deleteIfExists(photosPath().resolve(filename));
        } catch (IOException ignored) {
            // un fichier orphelin ne bloque pas l'opération
        }
    }

    private Vehicule find(Long id) {
        return vehicules.findById(id).orElseThrow(() -> notFound("Véhicule"));
    }

    private void apply(Vehicule v, VehiculeRequest r, Long selfId) {
        String immat = r.immatriculation().trim().toUpperCase();
        if (vehicules.existsByImmatriculationIgnoreCaseAndIdVehiculeNot(immat, selfId)) {
            throw conflict("Un véhicule avec cette immatriculation existe déjà.");
        }
        v.setImmatriculation(immat);
        v.setMarque(r.marque().trim());
        v.setModele(r.modele().trim());
        v.setCategorie(r.categorie());
        v.setTarifJournalier(r.tarifJournalier());
        v.setStatut(r.statut());
        v.setAgence(r.idAgence() == null ? null
                : agences.findById(r.idAgence()).orElseThrow(() -> notFound("Agence")));
        Set<Long> ids = r.equipementIds() == null ? Set.of() : r.equipementIds();
        v.setEquipements(new HashSet<>(equipements.findAllById(ids)));
    }
}
