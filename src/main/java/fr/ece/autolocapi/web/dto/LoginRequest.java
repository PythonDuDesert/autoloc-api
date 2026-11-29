package fr.ece.autolocapi.web.dto;

public record LoginRequest(
        String username,
        String password
) {
}