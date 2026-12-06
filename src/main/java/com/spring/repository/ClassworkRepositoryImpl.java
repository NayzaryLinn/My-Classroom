package com.spring.repository;

import com.spring.entity.ClassworkEntity;
import com.spring.entity.ClassworkFileEntity;
import com.spring.entity.ClassworkTopicEntity;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.Collections;
import java.util.List;

@Repository
public class ClassworkRepositoryImpl implements ClassworkRepository {

	@Autowired
	private SessionFactory sessionFactory;

	private Session currentSession() {
		return sessionFactory.getCurrentSession();
	}

	@Override
	public void saveTopic(ClassworkTopicEntity topic) {
		currentSession().saveOrUpdate(topic);
	}

	@Override
	public void deleteTopic(ClassworkTopicEntity topic) {
		currentSession().delete(topic);
	}

	@Override
	public ClassworkTopicEntity findTopicById(Integer id) {
		return currentSession().get(ClassworkTopicEntity.class, id);
	}

	@Override
	public List<ClassworkTopicEntity> findTopicsByCourseId(Integer courseId) {
		return currentSession().createQuery(
				"FROM ClassworkTopicEntity t WHERE t.course.id = :courseId ORDER BY t.createdAt DESC, t.id DESC",
				ClassworkTopicEntity.class).setParameter("courseId", courseId).getResultList();
	}

	@Override
	public void save(ClassworkEntity classwork) {
		currentSession().save(classwork);
	}

	@Override
	public void update(ClassworkEntity classwork) {
		currentSession().update(classwork);
	}

	@Override
	public void delete(ClassworkEntity classwork) {
		currentSession().delete(classwork);
	}

	@Override
	public ClassworkEntity findById(Integer id) {
		return currentSession().createQuery(
				"SELECT DISTINCT c FROM ClassworkEntity c LEFT JOIN FETCH c.files WHERE c.id = :id",
				ClassworkEntity.class).setParameter("id", id).uniqueResult();
	}

	@Override
	public List<ClassworkEntity> findByCourseId(Integer courseId) {
		return currentSession().createQuery(
				"SELECT DISTINCT c FROM ClassworkEntity c LEFT JOIN FETCH c.files WHERE c.course.id = :courseId ORDER BY c.createdAt DESC",
				ClassworkEntity.class).setParameter("courseId", courseId).getResultList();
	}

	@Override
	public List<ClassworkEntity> findByCourseIds(List<Integer> courseIds) {
		if (courseIds == null || courseIds.isEmpty()) {
			return Collections.emptyList();
		}
		return currentSession().createQuery(
				"SELECT DISTINCT c FROM ClassworkEntity c WHERE c.course.id IN :courseIds ORDER BY c.dueDate ASC, c.createdAt DESC",
				ClassworkEntity.class).setParameterList("courseIds", courseIds).getResultList();
	}

	@Override
	public List<ClassworkEntity> findByCourseIdsWithFiles(List<Integer> courseIds) {
		if (courseIds == null || courseIds.isEmpty()) {
			return Collections.emptyList();
		}
		return currentSession().createQuery(
				"SELECT DISTINCT c FROM ClassworkEntity c LEFT JOIN FETCH c.files WHERE c.course.id IN :courseIds ORDER BY c.createdAt DESC",
				ClassworkEntity.class).setParameterList("courseIds", courseIds).getResultList();
	}

	@Override
	public ClassworkFileEntity findFileById(Integer fileId) {
		return currentSession().get(ClassworkFileEntity.class, fileId);
	}
}