package com.spring.repository;

import com.spring.entity.AnnouncementEntity;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class AnnouncementRepositoryImpl implements AnnouncementRepository {

	@Autowired
	private SessionFactory sessionFactory;

	private Session currentSession() {
		return sessionFactory.getCurrentSession();
	}

	@Override
	public void save(AnnouncementEntity announcement) {
		currentSession().save(announcement);
	}

	@Override
	public void update(AnnouncementEntity announcement) {
		currentSession().update(announcement);
	}

	@Override
	public void delete(AnnouncementEntity announcement) {
		currentSession().delete(announcement);
	}

	@Override
	public AnnouncementEntity findById(Integer id) {
		return currentSession().get(AnnouncementEntity.class, id);
	}

	@Override
	public List<AnnouncementEntity> findByCourseId(Integer courseId) {
		return currentSession().createQuery(
				"SELECT DISTINCT a FROM AnnouncementEntity a LEFT JOIN FETCH a.files WHERE a.course.id = :courseId ORDER BY a.createdAt DESC",
				AnnouncementEntity.class).setParameter("courseId", courseId).getResultList();
	}
}