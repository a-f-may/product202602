package com.oauth2_101.oauth2_101.controller;

import com.oauth2_101.oauth2_101.dto.QuestionGroupSummary;
import com.oauth2_101.oauth2_101.entity.QuestionGroup;
import com.oauth2_101.oauth2_101.entity.Tag;
import com.oauth2_101.oauth2_101.mapper.QuestionGroupMapper;
import com.oauth2_101.oauth2_101.mapper.TagMapper;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/groups")
public class QuestionGroupController {

    private final QuestionGroupMapper groupMapper;
    private final TagMapper tagMapper;

    public QuestionGroupController(QuestionGroupMapper groupMapper, TagMapper tagMapper) {
        this.groupMapper = groupMapper;
        this.tagMapper = tagMapper;
    }

    @GetMapping
    public List<QuestionGroupSummary> findAll(@RequestParam(required = false) Long tagId) {
        List<QuestionGroup> groups = (tagId != null)
                ? groupMapper.findByTagId(tagId)
                : groupMapper.findAll();
        return groups.stream().map(this::toSummary).toList();
    }

    private QuestionGroupSummary toSummary(QuestionGroup g) {
        List<Tag> tags = tagMapper.findByGroupId(g.id());
        int count = groupMapper.countQuestionsByGroupId(g.id());
        Long firstId = groupMapper.findFirstQuestionIdByGroupId(g.id());
        return new QuestionGroupSummary(g.id(), g.title(), g.description(), tags, count, firstId);
    }
}
