package com.oauth2_101.oauth2_101.controller;

import com.oauth2_101.oauth2_101.entity.Tag;
import com.oauth2_101.oauth2_101.mapper.TagMapper;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/tags")
public class TagController {

    private final TagMapper tagMapper;

    public TagController(TagMapper tagMapper) {
        this.tagMapper = tagMapper;
    }

    @GetMapping
    public List<Tag> findAll() {
        return tagMapper.findAll();
    }
}
