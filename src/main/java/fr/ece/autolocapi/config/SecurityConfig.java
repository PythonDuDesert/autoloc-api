package fr.ece.autolocapi.config;

import fr.ece.autolocapi.service.UtilisateurUserDetailsService;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import java.util.List;

@Configuration
@RequiredArgsConstructor
public class SecurityConfig {
    private final UtilisateurUserDetailsService userDetailsService;

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public DaoAuthenticationProvider authenticationProvider() {
        DaoAuthenticationProvider provider =
                new DaoAuthenticationProvider(userDetailsService);

        provider.setPasswordEncoder(passwordEncoder());

        return provider;
    }

    @Bean
    public AuthenticationManager authenticationManager(
            AuthenticationConfiguration configuration)
            throws Exception {

        return configuration.getAuthenticationManager();
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http)
            throws Exception {
        http.csrf(csrf -> csrf.disable()).sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        // Frontend public
                        .requestMatchers(
                                "/",
                                "/index.html",
                                "/favicon.ico",
                                "/css/**",
                                "/js/**",
                                "/img/**",
                                "/images/**",
                                "/photos/**"
                        ).permitAll()

                        // Authentification publique
                        .requestMatchers(
                                "/api/auth/login",
                                "/api/public/**"
                        ).permitAll()

                        // Monitoring public
                        .requestMatchers(
                                "/actuator/health",
                                "/actuator/prometheus"
                        ).permitAll()

                        // Administration
                        .requestMatchers("/api/admin/**")
                        .hasRole("ADMIN")

                        // Données de gestion (données personnelles, finances) : ADMIN uniquement.
                        // L'inscription est publique : sans ces règles, tout nouveau compte USER
                        // pourrait lire la liste des clients ou modifier le catalogue.
                        .requestMatchers(
                                "/api/clients/**",
                                "/api/agences/**",
                                "/api/contrats/**",
                                "/api/paiements/**",
                                "/api/maintenances/**"
                        ).hasRole("ADMIN")

                        // Catalogue : lecture pour tous, écriture ADMIN
                        .requestMatchers(HttpMethod.POST, "/api/vehicules/**", "/api/equipements/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.PUT, "/api/vehicules/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/api/vehicules/**", "/api/equipements/**").hasRole("ADMIN")

                        // Confirmer / terminer une réservation : ADMIN
                        .requestMatchers(HttpMethod.PATCH, "/api/reservations/*/statut").hasRole("ADMIN")

                        // API authentifiée
                        .requestMatchers("/api/**")
                        .hasAnyRole("USER", "ADMIN")

                        // Tout le reste
                        .anyRequest()
                        .authenticated()
                )
                .oauth2ResourceServer(oauth2 -> oauth2.jwt(jwt -> jwt.jwtAuthenticationConverter(jwtAuthenticationConverter())));
        return http.build();
    }

    @Bean
    public JwtAuthenticationConverter jwtAuthenticationConverter() {
        JwtAuthenticationConverter converter = new JwtAuthenticationConverter();
        converter.setJwtGrantedAuthoritiesConverter(jwt -> {
            String role = jwt.getClaimAsString("role");
            if (role == null || role.isBlank()) {
                return List.of();
            }
            return List.of(
                    new SimpleGrantedAuthority("ROLE_" + role)
            );
        });

        return converter;
    }
}