package com.oauth2_101.oauth2_101.service;

import com.oauth2_101.oauth2_101.dto.QuestionWithTags;
import com.oauth2_101.oauth2_101.entity.Question;
import com.oauth2_101.oauth2_101.mapper.QuestionMapper;
import com.oauth2_101.oauth2_101.mapper.TagMapper;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class QuestionService {

    private final QuestionMapper questionMapper;
    private final TagMapper tagMapper;

    public QuestionService(QuestionMapper questionMapper, TagMapper tagMapper) {
        this.questionMapper = questionMapper;
        this.tagMapper = tagMapper;
    }

    public List<QuestionWithTags> findAll(Long groupId) {
        List<Question> questions = (groupId != null)
                ? questionMapper.findByGroupId(groupId)
                : questionMapper.findAll();
        return questions.stream()
                .map(q -> QuestionWithTags.from(q, tagMapper.findByQuestionId(q.id())))
                .toList();
    }

    public QuestionWithTags findById(Long id) {
        Question q = questionMapper.findById(id)
                .orElseThrow(() -> new QuestionNotFoundException(id));
        return QuestionWithTags.from(q, tagMapper.findByQuestionId(q.id()));
    }
}
