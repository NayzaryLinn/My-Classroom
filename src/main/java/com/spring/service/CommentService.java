package com.spring.service;

import com.spring.dto.CommentDTO;
import com.spring.entity.CommentEntity;
import com.spring.entity.UserEntity;

import java.util.List;

public interface CommentService {
	CommentEntity addComment(CommentDTO dto, UserEntity author);

	void deleteComment(Integer commentId, UserEntity currentUser);

	List<CommentEntity> getCommentsForTarget(Integer courseId, CommentEntity.TargetType targetType, Integer targetId);

	List<CommentEntity> getAllCourseComments(Integer courseId);
}