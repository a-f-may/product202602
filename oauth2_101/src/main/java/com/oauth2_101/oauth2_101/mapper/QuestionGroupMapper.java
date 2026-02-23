package com.oauth2_101.oauth2_101.mapper;

import com.oauth2_101.oauth2_101.entity.QuestionGroup;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Optional;

@Mapper
public interface QuestionGroupMapper {

    @Select("SELECT id, title, description, created_at, updated_at FROM question_groups ORDER BY id")
    List<QuestionGroup> findAll();

    @Select("SELECT DISTINCT g.id, g.title, g.description, g.created_at, g.updated_at FROM question_groups g INNER JOIN question_group_tags gt ON gt.group_id = g.id WHERE gt.tag_id = #{tagId} ORDER BY g.id")
    List<QuestionGroup> findByTagId(Long tagId);

    @Select("SELECT id, title, description, created_at, updated_at FROM question_groups WHERE id = #{id}")
    Optional<QuestionGroup> findById(Long id);

    @Select("SELECT COUNT(*) FROM questions WHERE group_id = #{groupId}")
    int countQuestionsByGroupId(Long groupId);

    @Select("SELECT id FROM questions WHERE group_id = #{groupId} ORDER BY sort_order LIMIT 1")
    Long findFirstQuestionIdByGroupId(Long groupId);
}
