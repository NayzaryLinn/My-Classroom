package com.spring.repository;

import com.spring.entity.SubmissionEntity;
import com.spring.entity.SubmissionHistoryEntity;
import java.util.List;

public interface SubmissionRepository {
	void saveOrUpdate(SubmissionEntity submission);

	SubmissionEntity findById(Integer id);

	SubmissionEntity findByClassworkAndStudent(Integer classworkId, Integer studentId);

	List<SubmissionEntity> findByClassworkId(Integer classworkId);

	List<SubmissionEntity> findByStudentIdAndCourseIds(Integer studentId, List<Integer> courseIds);

	List<SubmissionEntity> findByCourseIdsWithFiles(List<Integer> courseIds);

	List<SubmissionHistoryEntity> findHistoryByClassworkId(Integer classworkId);

	List<SubmissionHistoryEntity> findHistoryBySubmissionId(Integer submissionId);
}