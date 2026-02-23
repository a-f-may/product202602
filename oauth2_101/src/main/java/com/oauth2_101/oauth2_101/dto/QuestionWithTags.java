package com.oauth2_101.oauth2_101.dto;

import com.oauth2_101.oauth2_101.entity.Question;
import com.oauth2_101.oauth2_101.entity.Tag;

import java.time.LocalDateTime;
import java.util.List;

public record QuestionWithTags(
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
        LocalDateTime updatedAt,
        List<Tag> tags
) {
    public static QuestionWithTags from(Question q, List<Tag> tags) {
        return new QuestionWithTags(
                q.id(), q.categoryId(), q.groupId(), q.title(), q.bodyMd(), q.answerMd(),
                q.difficulty(), q.isPublished(), q.sortOrder(), q.createdAt(), q.updatedAt(),
                tags
        );
    }
}
