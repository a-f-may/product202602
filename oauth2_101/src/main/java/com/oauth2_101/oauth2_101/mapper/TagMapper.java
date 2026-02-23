package com.oauth2_101.oauth2_101.mapper;

import com.oauth2_101.oauth2_101.entity.Tag;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface TagMapper {

    @Select("SELECT id, name FROM tags ORDER BY name")
    List<Tag> findAll();

    @Select("SELECT t.id, t.name FROM tags t INNER JOIN question_tags qt ON qt.tag_id = t.id WHERE qt.question_id = #{questionId} ORDER BY t.name")
    List<Tag> findByQuestionId(Long questionId);

    @Select("SELECT t.id, t.name FROM tags t INNER JOIN question_group_tags gt ON gt.tag_id = t.id WHERE gt.group_id = #{groupId} ORDER BY t.name")
    List<Tag> findByGroupId(Long groupId);
}
