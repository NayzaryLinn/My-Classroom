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
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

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
		if (Boolean.TRUE.equals(membership.getIsMuted())) {
			throw new SecurityException(
					"You have been muted by your teacher and cannot submit or resubmit assignments.");
		}
		CourseServiceImpl.verifyCourseActive(cw.getCourse());

		LocalDateTime now = LocalDateTime.now();
		boolean isLate = cw.getDueDate() != null && now.isAfter(cw.getDueDate());
		if (isLate && !cw.isLateSubmissionAllowed()) {
			throw new IllegalStateException(
					"Late submissions are not allowed for this assignment because the due date has passed.");
		}

		SubmissionEntity submission = submissionRepository.findByClassworkAndStudent(classworkId, student.getId());
		boolean isNew = (submission == null);
		if (!isNew && (submission.getStatus() == SubmissionEntity.SubmissionStatus.graded
				|| submission.getMarks() != null)) {
			throw new IllegalStateException(
					"This submission has already been graded and can no longer be edited or resubmitted.");
		}
		if (isNew) {
			submission = new SubmissionEntity();
			submission.setClasswork(cw);
			submission.setStudent(student);
			submission.setStatus(SubmissionEntity.SubmissionStatus.draft);
			submission.setIsLate(false);
			submission.setFirstSubmittedLate(false);
			submission.setSubmissionCount(0);
		} else if (submission.getFirstSubmittedAt() == null && submission.getSubmittedAt() != null
				&& submission.getStatus() != SubmissionEntity.SubmissionStatus.draft) {
			submission.setFirstSubmittedAt(submission.getSubmittedAt());
			submission.setFirstSubmittedLate(
					Boolean.TRUE.equals(submission.getIsLate()) || submission.getStatus() == SubmissionEntity.SubmissionStatus.late);
			if (submission.getSubmissionCount() == null || submission.getSubmissionCount() == 0) {
				submission.setSubmissionCount(1);
			}
		}

		String prevComment = submission.getComment() == null ? "" : submission.getComment().trim();
		String nextComment = (dto != null && dto.getComment() != null) ? dto.getComment().trim() : "";
		boolean commentChanged = isNew ? !nextComment.isEmpty() : !prevComment.equals(nextComment);

		List<String> removedFileNames = new ArrayList<>();
		if (dto != null && dto.getRemoveFileIds() != null && !dto.getRemoveFileIds().isEmpty()) {
			Set<Integer> removeIds = new HashSet<>(dto.getRemoveFileIds());
			Iterator<SubmissionFileEntity> it = submission.getFiles().iterator();
			while (it.hasNext()) {
				SubmissionFileEntity existingFile = it.next();
				if (existingFile.getId() != null && removeIds.contains(existingFile.getId())) {
					removedFileNames.add(existingFile.getFileName());
					it.remove();
				}
			}
		}

		List<String> addedFileNames = new ArrayList<>();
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
					addedFileNames.add(stored.fileName);
				}
			}
		}

		submission.setComment(dto != null ? dto.getComment() : null);

		String currentFileSummary = submission.getFiles().stream()
				.map(SubmissionFileEntity::getFileName)
				.collect(Collectors.joining(", "));
		String editDetails = buildEditDetails(commentChanged, addedFileNames, removedFileNames);

		boolean isEditOnly = dto != null && "edit".equalsIgnoreCase(dto.getSubmitAction());
		if (!isEditOnly) {
			if (cw.getType() == ClassworkEntity.ClassworkType.question
					&& "multiple_choice".equalsIgnoreCase(cw.getQuestionType())) {
				if (nextComment.isEmpty()) {
					throw new IllegalArgumentException("Please select an answer option before submitting.");
				}
			} else if (nextComment.isEmpty() && submission.getFiles().isEmpty()) {
				throw new IllegalArgumentException(
						cw.getType() == ClassworkEntity.ClassworkType.question
								? "Please enter an answer or attach at least one file before submitting."
								: "Please attach at least one file or enter a note before turning in.");
			}
		}
		if (isEditOnly) {
			submission.setLastEditedAt(now);
			recordHistory(submission, SubmissionHistoryEntity.ActionType.edited, now, isLate,
					submission.getComment(), currentFileSummary,
					editDetails.isEmpty() ? "Edited assignment work" : editDetails);
		} else {
			boolean isResubmission = submission.getFirstSubmittedAt() != null
					|| (submission.getSubmissionCount() != null && submission.getSubmissionCount() > 0);

			if (isResubmission && (commentChanged || !addedFileNames.isEmpty() || !removedFileNames.isEmpty())) {
				submission.setLastEditedAt(now);
				recordHistory(submission, SubmissionHistoryEntity.ActionType.edited, now, isLate,
						submission.getComment(), currentFileSummary, editDetails);
			}

			if (!isResubmission) {
				submission.setFirstSubmittedAt(now);
				submission.setFirstSubmittedLate(isLate);
				submission.setSubmissionCount(1);
			} else {
				int prevCount = submission.getSubmissionCount() != null ? submission.getSubmissionCount() : 1;
				submission.setSubmissionCount(prevCount + 1);
			}

			submission.setSubmittedAt(now);
			submission.setIsLate(isLate);
			submission.setStatus(
					isLate ? SubmissionEntity.SubmissionStatus.late : SubmissionEntity.SubmissionStatus.submitted);

			SubmissionHistoryEntity.ActionType actionType = isResubmission
					? SubmissionHistoryEntity.ActionType.resubmitted
					: SubmissionHistoryEntity.ActionType.submitted;
			String submitDetails = (isResubmission ? "Resubmitted assignment" : "Original submission")
					+ (isLate ? " (Late)" : " (On time)");
			recordHistory(submission, actionType, now, isLate, submission.getComment(), currentFileSummary,
					submitDetails);
		}

		submissionRepository.saveOrUpdate(submission);
		return submission;
	}

	private String buildEditDetails(boolean commentChanged, List<String> addedFiles, List<String> removedFiles) {
		List<String> parts = new ArrayList<>();
		if (commentChanged) {
			parts.add("Updated note/answer");
		}
		if (!addedFiles.isEmpty()) {
			parts.add("Added file(s): " + String.join(", ", addedFiles));
		}
		if (!removedFiles.isEmpty()) {
			parts.add("Removed file(s): " + String.join(", ", removedFiles));
		}
		return String.join("; ", parts);
	}

	private void recordHistory(SubmissionEntity submission, SubmissionHistoryEntity.ActionType actionType,
			LocalDateTime actionAt, boolean isLate, String commentSnapshot, String fileNames, String details) {
		SubmissionHistoryEntity entry = new SubmissionHistoryEntity();
		entry.setSubmission(submission);
		entry.setActionType(actionType);
		entry.setActionAt(actionAt);
		entry.setIsLate(isLate);
		entry.setCommentSnapshot(commentSnapshot);
		entry.setFileNames(fileNames);
		entry.setDetails(details);
		submission.getHistory().add(entry);
	}

	@Override
	public SubmissionEntity unsubmitWork(Integer classworkId, UserEntity student) {
		ClassworkEntity cw = classworkRepository.findById(classworkId);
		if (cw == null || cw.getStatus() != ClassworkEntity.ClassworkStatus.published) {
			throw new IllegalArgumentException("Assignment is not available.");
		}
		CourseMemberEntity membership = courseRepository.findMember(cw.getCourse().getId(), student.getId());
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active
				|| membership.getMemberRole() != CourseMemberEntity.MemberRole.student) {
			throw new SecurityException("Only enrolled students can unsubmit assignments.");
		}
		if (Boolean.TRUE.equals(membership.getIsMuted())) {
			throw new SecurityException("You have been muted by your teacher and cannot modify submissions.");
		}
		CourseServiceImpl.verifyCourseActive(cw.getCourse());

		SubmissionEntity submission = submissionRepository.findByClassworkAndStudent(classworkId, student.getId());
		if (submission == null || submission.getStatus() == SubmissionEntity.SubmissionStatus.draft) {
			throw new IllegalStateException("This assignment is not currently submitted.");
		}
		if (submission.getStatus() == SubmissionEntity.SubmissionStatus.graded || submission.getMarks() != null) {
			throw new IllegalStateException(
					"Cannot unsubmit because this submission has already been graded.");
		}

		LocalDateTime now = LocalDateTime.now();
		boolean isLate = cw.getDueDate() != null && now.isAfter(cw.getDueDate());
		if (isLate && !cw.isLateSubmissionAllowed()) {
			throw new IllegalStateException(
					"Cannot unsubmit because the due date has passed and late submissions are not allowed.");
		}

		if (submission.getFirstSubmittedAt() == null && submission.getSubmittedAt() != null) {
			submission.setFirstSubmittedAt(submission.getSubmittedAt());
			submission.setFirstSubmittedLate(
					Boolean.TRUE.equals(submission.getIsLate())
							|| submission.getStatus() == SubmissionEntity.SubmissionStatus.late);
			if (submission.getSubmissionCount() == null || submission.getSubmissionCount() == 0) {
				submission.setSubmissionCount(1);
			}
		}

		submission.setStatus(SubmissionEntity.SubmissionStatus.draft);
		submission.setLastEditedAt(now);

		String currentFileSummary = submission.getFiles().stream()
				.map(SubmissionFileEntity::getFileName)
				.collect(Collectors.joining(", "));
		recordHistory(submission, SubmissionHistoryEntity.ActionType.edited, now, isLate,
				submission.getComment(), currentFileSummary, "Unsubmitted assignment to edit");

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
		CourseServiceImpl.verifyCourseActive(submission.getClasswork().getCourse());
		if (dto.getMarks() == null || dto.getMarks().compareTo(BigDecimal.ZERO) < 0) {
			throw new IllegalArgumentException("Marks must be 0 or greater.");
		}
		BigDecimal effectiveMaxMarks = submission.getClasswork().getTotalMarks() != null
				? submission.getClasswork().getTotalMarks()
				: BigDecimal.valueOf(100);
		if (dto.getMarks().compareTo(effectiveMaxMarks) > 0) {
			throw new IllegalArgumentException("Marks cannot exceed total points ("
					+ effectiveMaxMarks.stripTrailingZeros().toPlainString() + ").");
		}

		submission.setMarks(dto.getMarks());
		submission.setFeedback(dto.getFeedback());
		submission.setGradedBy(teacher);
		submission.setGradedAt(LocalDateTime.now());
		submission.setStatus(SubmissionEntity.SubmissionStatus.graded);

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

	@Override
	@Transactional(readOnly = true)
	public Map<Integer, List<SubmissionHistoryEntity>> getSubmissionHistoryMapForClasswork(Integer classworkId) {
		List<SubmissionHistoryEntity> all = submissionRepository.findHistoryByClassworkId(classworkId);
		Map<Integer, List<SubmissionHistoryEntity>> map = new HashMap<>();
		for (SubmissionHistoryEntity h : all) {
			if (h.getSubmission() != null) {
				map.computeIfAbsent(h.getSubmission().getId(), k -> new ArrayList<>()).add(h);
			}
		}
		return map;
	}

	@Override
	@Transactional(readOnly = true)
	public List<SubmissionHistoryEntity> getSubmissionHistory(Integer submissionId) {
		return submissionRepository.findHistoryBySubmissionId(submissionId);
	}
}