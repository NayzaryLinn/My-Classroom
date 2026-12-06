package com.spring.repository;

import com.spring.entity.CommentEntity;
import java.util.List;

public interface CommentRepository {
	void save(CommentEntity comment);

	void delete(CommentEntity comment);

	CommentEntity findById(Integer id);

	List<CommentEntity> findByCourseAndTarget(Integer courseId, CommentEntity.TargetType targetType, Integer targetId);

	List<CommentEntity> findAllByCourseId(Integer courseId);
}