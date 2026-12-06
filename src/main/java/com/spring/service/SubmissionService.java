package com.spring.service;

import com.spring.dto.SubmissionDTO;
import com.spring.entity.SubmissionEntity;
import com.spring.entity.UserEntity;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

public interface SubmissionService {
	SubmissionEntity submitWork(Integer classworkId, SubmissionDTO dto, MultipartFile[] files, UserEntity student)
			throws IOException;

	SubmissionEntity gradeSubmission(Integer submissionId, SubmissionDTO dto, UserEntity teacher);

	SubmissionEntity getStudentSubmission(Integer classworkId, Integer studentId);

	List<SubmissionEntity> getClassworkSubmissions(Integer classworkId);

	List<SubmissionEntity> getStudentSubmissionsForCourses(Integer studentId, List<Integer> courseIds);

	List<SubmissionEntity> getSubmissionsForCoursesWithFiles(List<Integer> courseIds);
}