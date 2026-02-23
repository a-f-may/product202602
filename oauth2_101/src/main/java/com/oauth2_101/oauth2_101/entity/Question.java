package com.oauth2_101.oauth2_101.entity;

import java.time.LocalDateTime;

public record Question(
        Long id,
        Long categoryId,
        Long groupId,
        String title,
        String bodyMd,
        String answerMd,
        Integer difficulty,
        Boolean isPublished,
        Integer sortOrder,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {
}
