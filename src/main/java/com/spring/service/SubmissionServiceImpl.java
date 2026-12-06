package com.spring.service;

import com.spring.dto.SubmissionDTO;
import com.spring.entity.*;
import com.spring.repository.ClassworkRepository;
import com.spring.repository.CourseRepository;
import com.spring.repository.SubmissionRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Service
@Transactional
public class SubmissionServiceImpl implements SubmissionService {

	@Autowired
	private SubmissionRepository submissionRepository;

	@Autowired
	private ClassworkRepository classworkRepository;

	@Autowired
	private CourseRepository courseRepository;

	@Autowired
	private FileStorageHelper fileStorageHelper;

	@Override
	public SubmissionEntity submitWork(Integer classworkId, SubmissionDTO dto, MultipartFile[] files,
			UserEntity student) throws IOException {
		ClassworkEntity cw = classworkRepository.findById(classworkId);
		if (cw == null || cw.getStatus() != ClassworkEntity.ClassworkStatus.published) {
			throw new IllegalArgumentException("Assignment is not available for submission.");
		}
		CourseMemberEntity membership = courseRepository.findMember(cw.getCourse().getId(), student.getId());
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active
				|| membership.getMemberRole() != CourseMemberEntity.MemberRole.student) {
			throw new SecurityException("Only enrolled students can submit assignments.");
		}

		SubmissionEntity submission = submissionRepository.findByClassworkAndStudent(classworkId, student.getId());
		if (submission == null) {
			submission = new SubmissionEntity();
			submission.setClasswork(cw);
			submission.setStudent(student);
		}

		LocalDateTime now = LocalDateTime.now();
		submission.setComment(dto.getComment());
		submission.setSubmittedAt(now);
		boolean isLate = cw.getDueDate() != null && now.isAfter(cw.getDueDate());
		submission.setStatus(
				isLate ? SubmissionEntity.SubmissionStatus.late : SubmissionEntity.SubmissionStatus.submitted);

		if (files != null) {
			for (MultipartFile file : files) {
				FileStorageHelper.StoredFile stored = fileStorageHelper.storeFile(file, "submissions");
				if (stored != null) {
					SubmissionFileEntity sf = new SubmissionFileEntity();
					sf.setSubmission(submission);
					sf.setFileName(stored.fileName);
					sf.setFileUrl(stored.fileUrl);
					sf.setFileType(stored.fileType);
					sf.setFileSize(stored.fileSize);
					submission.getFiles().add(sf);
				}
			}
		}

		submissionRepository.saveOrUpdate(submission);
		return submission;
	}

	@Override
	public SubmissionEntity gradeSubmission(Integer submissionId, SubmissionDTO dto, UserEntity teacher) {
		SubmissionEntity submission = submissionRepository.findById(submissionId);
		if (submission == null) {
			throw new IllegalArgumentException("Submission not found.");
		}
		CourseMemberEntity m = courseRepository.findMember(submission.getClasswork().getCourse().getId(),
				teacher.getId());
		if (m == null || m.getStatus() != CourseMemberEntity.MemberStatus.active
				|| m.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only teachers can grade submissions.");
		}
		if (dto.getMarks() == null || dto.getMarks().compareTo(BigDecimal.ZERO) < 0) {
			throw new IllegalArgumentException("Marks must be 0 or greater.");
		}

		submission.setMarks(dto.getMarks());
		submission.setFeedback(dto.getFeedback());
		submission.setGradedBy(teacher);
		submission.setGradedAt(LocalDateTime.now());
		submission.setStatus("returned".equalsIgnoreCase(dto.getStatus()) ? SubmissionEntity.SubmissionStatus.returned
				: SubmissionEntity.SubmissionStatus.graded);

		submissionRepository.saveOrUpdate(submission);
		return submission;
	}

	@Override
	@Transactional(readOnly = true)
	public SubmissionEntity getStudentSubmission(Integer classworkId, Integer studentId) {
		return submissionRepository.findByClassworkAndStudent(classworkId, studentId);
	}

	@Override
	@Transactional(readOnly = true)
	public List<SubmissionEntity> getClassworkSubmissions(Integer classworkId) {
		return submissionRepository.findByClassworkId(classworkId);
	}

	@Override
	@Transactional(readOnly = true)
	public List<SubmissionEntity> getStudentSubmissionsForCourses(Integer studentId, List<Integer> courseIds) {
		return submissionRepository.findByStudentIdAndCourseIds(studentId, courseIds);
	}

	@Override
	@Transactional(readOnly = true)
	public List<SubmissionEntity> getSubmissionsForCoursesWithFiles(List<Integer> courseIds) {
		return submissionRepository.findByCourseIdsWithFiles(courseIds);
	}
}