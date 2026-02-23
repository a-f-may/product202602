package com.oauth2_101.oauth2_101.mapper;

import com.oauth2_101.oauth2_101.entity.Question;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Optional;

@Mapper
public interface QuestionMapper {

    @Select("SELECT id, category_id, group_id, title, body_md, answer_md, difficulty, is_published, sort_order, created_at, updated_at FROM questions")
    List<Question> findAll();

    @Select("SELECT id, category_id, group_id, title, body_md, answer_md, difficulty, is_published, sort_order, created_at, updated_at FROM questions WHERE id = #{id}")
    Optional<Question> findById(Long id);

    @Select("SELECT DISTINCT q.id, q.category_id, q.group_id, q.title, q.body_md, q.answer_md, q.difficulty, q.is_published, q.sort_order, q.created_at, q.updated_at FROM questions q INNER JOIN question_tags qt ON qt.question_id = q.id WHERE qt.tag_id = #{tagId}")
    List<Question> findByTagId(Long tagId);

    @Select("SELECT id, category_id, group_id, title, body_md, answer_md, difficulty, is_published, sort_order, created_at, updated_at FROM questions WHERE group_id = #{groupId} ORDER BY sort_order")
    List<Question> findByGroupId(Long groupId);
}
