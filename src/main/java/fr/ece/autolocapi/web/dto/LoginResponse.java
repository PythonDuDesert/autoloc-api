package fr.ece.autolocapi.web.dto;

public record LoginResponse(
        String token,
        String type,
        long expiresIn,
        String username,
        String role
) {
}