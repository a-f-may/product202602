package com.oauth2_101.oauth2_101.dto;

public record AuthResponse(
        String token,
        String email,
        String name,
        String picture
) {
}
