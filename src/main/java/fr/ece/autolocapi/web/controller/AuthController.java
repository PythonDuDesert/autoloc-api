package fr.ece.autolocapi.web.controller;

import fr.ece.autolocapi.domain.RoleUtilisateur;
import fr.ece.autolocapi.domain.Utilisateur;
import fr.ece.autolocapi.repository.UtilisateurRepository;
import fr.ece.autolocapi.service.JwtService;
import fr.ece.autolocapi.web.dto.LoginRequest;
import fr.ece.autolocapi.web.dto.LoginResponse;
import fr.ece.autolocapi.web.dto.RegisterRequest;
import fr.ece.autolocapi.web.dto.RegisterResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class AuthController {

    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    @PostMapping("/public/register")
    public ResponseEntity<?> register(
            @Valid @RequestBody RegisterRequest request) {

        String username = request.username().trim();

        if (utilisateurRepository.existsByUsername(username)) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Map.of(
                            "message",
                            "Ce nom d'utilisateur existe déjà."
                    ));
        }

        Utilisateur utilisateur = new Utilisateur();
        utilisateur.setUsername(username);
        utilisateur.setPassword(
                passwordEncoder.encode(request.password())
        );
        utilisateur.setRole(RoleUtilisateur.USER);

        Utilisateur saved = utilisateurRepository.save(utilisateur);

        return ResponseEntity.status(HttpStatus.CREATED).body(
                new RegisterResponse(
                        saved.getIdUtilisateur(),
                        saved.getUsername(),
                        saved.getRole().name(),
                        "Compte créé avec succès."
                )
        );
    }

    @PostMapping("/auth/login")
    public ResponseEntity<LoginResponse> login(
            @RequestBody LoginRequest request) {

        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        request.username(),
                        request.password()
                )
        );

        Utilisateur utilisateur = utilisateurRepository
                .findByUsername(request.username())
                .orElseThrow();

        String token = jwtService.generateToken(
                utilisateur.getUsername(),
                utilisateur.getRole().name()
        );

        LoginResponse response = new LoginResponse(
                token,
                "Bearer",
                jwtService.getExpiration(),
                utilisateur.getUsername(),
                utilisateur.getRole().name()
        );

        return ResponseEntity.ok(response);
    }
}