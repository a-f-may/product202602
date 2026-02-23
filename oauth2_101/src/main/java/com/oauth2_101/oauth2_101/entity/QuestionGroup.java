package com.oauth2_101.oauth2_101.entity;

import java.time.LocalDateTime;

public record QuestionGroup(
        Long id,
        String title,
        String description,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {
}
