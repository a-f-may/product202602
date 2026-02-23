package com.oauth2_101.oauth2_101.controller;

import com.oauth2_101.oauth2_101.dto.QuestionWithTags;
import com.oauth2_101.oauth2_101.service.QuestionService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/questions")
public class QuestionController {

    private final QuestionService questionService;

    public QuestionController(QuestionService questionService) {
        this.questionService = questionService;
    }

    @GetMapping
    public List<QuestionWithTags> findAll(@RequestParam(required = false) Long groupId) {
        return questionService.findAll(groupId);
    }

    @GetMapping("/{id}")
    public QuestionWithTags findById(@PathVariable Long id) {
        return questionService.findById(id);
    }
}
