package com.oauth2_101.oauth2_101.dto;

import com.oauth2_101.oauth2_101.entity.Tag;

import java.util.List;

public record QuestionGroupSummary(
        Long id,
        String title,
        String description,
        List<Tag> tags,
        int questionCount,
        Long firstQuestionId
) {
}
