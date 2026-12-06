package com.spring.repository;

import com.spring.entity.ClassworkEntity;
import com.spring.entity.ClassworkFileEntity;
import com.spring.entity.ClassworkTopicEntity;

import java.util.List;

public interface ClassworkRepository {

	public void saveTopic(ClassworkTopicEntity topic);

	public void deleteTopic(ClassworkTopicEntity topic);

	public ClassworkTopicEntity findTopicById(Integer id);

	public List<ClassworkTopicEntity> findTopicsByCourseId(Integer courseId);

	public void save(ClassworkEntity classwork);

	public void update(ClassworkEntity classwork);

	public void delete(ClassworkEntity classwork);

	public ClassworkEntity findById(Integer id);

	public List<ClassworkEntity> findByCourseId(Integer courseId);

	public List<ClassworkEntity> findByCourseIds(List<Integer> courseIds);

	public List<ClassworkEntity> findByCourseIdsWithFiles(List<Integer> courseIds);

	public ClassworkFileEntity findFileById(Integer fileId);
}