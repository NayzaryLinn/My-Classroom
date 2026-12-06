package com.spring.repository;

import com.spring.entity.CommentEntity;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class CommentRepositoryImpl implements CommentRepository {

	@Autowired
	private SessionFactory sessionFactory;

	private Session currentSession() {
		return sessionFactory.getCurrentSession();
	}

	@Override
	public void save(CommentEntity comment) {
		currentSession().save(comment);
	}

	@Override
	public void delete(CommentEntity comment) {
		currentSession().delete(comment);
	}

	@Override
	public CommentEntity findById(Integer id) {
		return currentSession().get(CommentEntity.class, id);
	}

	@Override
	public List<CommentEntity> findByCourseAndTarget(Integer courseId, CommentEntity.TargetType targetType,
			Integer targetId) {
		if (targetId == null) {
			return currentSession().createQuery(
					"FROM CommentEntity c WHERE c.course.id = :courseId AND c.targetType = :targetType AND c.targetId IS NULL ORDER BY c.createdAt ASC",
					CommentEntity.class).setParameter("courseId", courseId).setParameter("targetType", targetType)
					.getResultList();
		}
		return currentSession().createQuery(
				"FROM CommentEntity c WHERE c.course.id = :courseId AND c.targetType = :targetType AND c.targetId = :targetId ORDER BY c.createdAt ASC",
				CommentEntity.class).setParameter("courseId", courseId).setParameter("targetType", targetType)
				.setParameter("targetId", targetId).getResultList();
	}

	@Override
	public List<CommentEntity> findAllByCourseId(Integer courseId) {
		return currentSession()
				.createQuery("FROM CommentEntity c WHERE c.course.id = :courseId ORDER BY c.createdAt ASC",
						CommentEntity.class)
				.setParameter("courseId", courseId).getResultList();
	}
}