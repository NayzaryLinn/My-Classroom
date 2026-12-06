package com.spring.repository;

import com.spring.entity.SubmissionEntity;
import com.spring.entity.SubmissionHistoryEntity;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.Collections;
import java.util.List;

@Repository
public class SubmissionRepositoryImpl implements SubmissionRepository {

	@Autowired
	private SessionFactory sessionFactory;

	private Session currentSession() {
		return sessionFactory.getCurrentSession();
	}

	@Override
	public void saveOrUpdate(SubmissionEntity submission) {
		currentSession().saveOrUpdate(submission);
	}

	@Override
	public SubmissionEntity findById(Integer id) {
		return currentSession().get(SubmissionEntity.class, id);
	}

	@Override
	public SubmissionEntity findByClassworkAndStudent(Integer classworkId, Integer studentId) {
		return currentSession()
				.createQuery(
						"SELECT DISTINCT s FROM SubmissionEntity s LEFT JOIN FETCH s.files WHERE s.classwork.id = :cwId AND s.student.id = :studentId",
						SubmissionEntity.class)
				.setParameter("cwId", classworkId).setParameter("studentId", studentId).uniqueResult();
	}

	@Override
	public List<SubmissionEntity> findByClassworkId(Integer classworkId) {
		return currentSession().createQuery(
				"SELECT DISTINCT s FROM SubmissionEntity s LEFT JOIN FETCH s.files WHERE s.classwork.id = :cwId ORDER BY s.submittedAt DESC",
				SubmissionEntity.class).setParameter("cwId", classworkId).getResultList();
	}

	@Override
	public List<SubmissionEntity> findByStudentIdAndCourseIds(Integer studentId, List<Integer> courseIds) {
		if (courseIds == null || courseIds.isEmpty()) {
			return Collections.emptyList();
		}
		return currentSession().createQuery(
				"FROM SubmissionEntity s WHERE s.student.id = :studentId AND s.classwork.course.id IN :courseIds",
				SubmissionEntity.class).setParameter("studentId", studentId)
				.setParameterList("courseIds", courseIds).getResultList();
	}

	@Override
	public List<SubmissionEntity> findByCourseIdsWithFiles(List<Integer> courseIds) {
		if (courseIds == null || courseIds.isEmpty()) {
			return Collections.emptyList();
		}
		return currentSession().createQuery(
				"SELECT DISTINCT s FROM SubmissionEntity s LEFT JOIN FETCH s.files WHERE s.classwork.course.id IN :courseIds ORDER BY s.submittedAt DESC",
				SubmissionEntity.class).setParameterList("courseIds", courseIds).getResultList();
	}

	@Override
	public List<SubmissionHistoryEntity> findHistoryByClassworkId(Integer classworkId) {
		if (classworkId == null) {
			return Collections.emptyList();
		}
		return currentSession().createQuery(
				"SELECT h FROM SubmissionHistoryEntity h JOIN FETCH h.submission s WHERE s.classwork.id = :cwId ORDER BY h.actionAt DESC, h.id DESC",
				SubmissionHistoryEntity.class).setParameter("cwId", classworkId).getResultList();
	}

	@Override
	public List<SubmissionHistoryEntity> findHistoryBySubmissionId(Integer submissionId) {
		if (submissionId == null) {
			return Collections.emptyList();
		}
		return currentSession().createQuery(
				"SELECT h FROM SubmissionHistoryEntity h WHERE h.submission.id = :subId ORDER BY h.actionAt DESC, h.id DESC",
				SubmissionHistoryEntity.class).setParameter("subId", submissionId).getResultList();
	}
}