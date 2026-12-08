package com.spring.service;

import com.spring.dto.ClassworkDTO;
import com.spring.entity.*;
import com.spring.mapper.EntityMapper;
import com.spring.repository.ClassworkRepository;
import com.spring.repository.CourseRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional
public class ClassworkServiceImpl implements ClassworkService {

	@Autowired
	private ClassworkRepository classworkRepository;

	@Autowired
	private CourseRepository courseRepository;

	@Autowired
	private EntityMapper entityMapper;

	@Autowired
	private FileStorageHelper fileStorageHelper;

	private void verifyTeacher(Integer courseId, Integer userId) {
		CourseMemberEntity m = courseRepository.findMember(courseId, userId);
		if (m == null || m.getStatus() != CourseMemberEntity.MemberStatus.active
				|| m.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only course teachers can manage classwork.");
		}
	}

	private void verifyCourseActive(Integer courseId) {
		CourseServiceImpl.verifyCourseActive(courseRepository.findById(courseId));
	}

	@Override
	public ClassworkTopicEntity createTopic(Integer courseId, String name, UserEntity teacher) {
		verifyTeacher(courseId, teacher.getId());
		verifyCourseActive(courseId);
		String cleanName = (name == null || name.isBlank()) ? "Untitled" : name.trim();
		if (cleanName.length() > 150) {
			throw new IllegalArgumentException("Topic name must be 150 characters or fewer.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		ClassworkTopicEntity topic = new ClassworkTopicEntity();
		topic.setCourse(course);
		topic.setName(cleanName);
		topic.setDisplayOrder(classworkRepository.findTopicsByCourseId(courseId).size() + 1);
		classworkRepository.saveTopic(topic);
		return topic;
	}

	@Override
	public void deleteTopic(Integer courseId, Integer topicId, UserEntity teacher) {
		verifyTeacher(courseId, teacher.getId());
		verifyCourseActive(courseId);
		ClassworkTopicEntity topic = classworkRepository.findTopicById(topicId);
		if (topic != null && topic.getCourse().getId().equals(courseId)) {
			classworkRepository.deleteTopic(topic);
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<ClassworkTopicEntity> getCourseTopics(Integer courseId) {
		return classworkRepository.findTopicsByCourseId(courseId);
	}

	private ClassworkEntity.ClassworkType validateAndParseClassworkFields(ClassworkDTO dto) {
		if (dto.getTitle() == null || dto.getTitle().isBlank()) {
			throw new IllegalArgumentException("Title is required.");
		}
		if (dto.getTitle().trim().length() > 200) {
			throw new IllegalArgumentException("Title must be 200 characters or fewer.");
		}
		ClassworkEntity.ClassworkType parsedType;
		try {
			parsedType = ClassworkEntity.ClassworkType.valueOf(dto.getType());
		} catch (Exception ex) {
			throw new IllegalArgumentException("Invalid classwork type.");
		}
		if (parsedType != ClassworkEntity.ClassworkType.material && dto.getTotalMarks() != null) {
			if (dto.getTotalMarks().compareTo(BigDecimal.ZERO) < 0
					|| dto.getTotalMarks().compareTo(BigDecimal.valueOf(100)) > 0) {
				throw new IllegalArgumentException("Total marks must be between 0 and 100.");
			}
		}
		if (parsedType == ClassworkEntity.ClassworkType.question
				&& "multiple_choice".equalsIgnoreCase(dto.getQuestionType() != null ? dto.getQuestionType().trim() : "")) {
			long validOptions = dto.getQuestionOptionsList() == null ? 0
					: dto.getQuestionOptionsList().stream().filter(o -> o != null && !o.isBlank()).count();
			if (validOptions < 2) {
				throw new IllegalArgumentException("Multiple choice questions require at least 2 options.");
			}
		}
		return parsedType;
	}

	@Override
	public ClassworkEntity createClasswork(ClassworkDTO dto, MultipartFile[] files, UserEntity teacher)
			throws IOException {
		verifyTeacher(dto.getCourseId(), teacher.getId());
		verifyCourseActive(dto.getCourseId());
		ClassworkEntity.ClassworkType parsedType = validateAndParseClassworkFields(dto);
		CourseEntity course = courseRepository.findById(dto.getCourseId());

		ClassworkEntity cw = new ClassworkEntity();
		cw.setCourse(course);
		cw.setCreatedBy(teacher);
		cw.setType(parsedType);
		cw.setTitle(dto.getTitle().trim());
		cw.setDescription(dto.getDescription());
		cw.setDueDate(entityMapper.parseDateTime(dto.getDueDate()));
		cw.setAllowLateSubmission(dto.getAllowLateSubmission() != null ? dto.getAllowLateSubmission() : Boolean.TRUE);
		cw.setTotalMarks(dto.getTotalMarks());
		applyQuestionFields(cw, dto);
		cw.setStatus(dto.getStatus() != null && !dto.getStatus().isBlank()
				? ClassworkEntity.ClassworkStatus.valueOf(dto.getStatus())
				: ClassworkEntity.ClassworkStatus.published);

		if (dto.getTopicId() != null && dto.getTopicId() > 0) {
			ClassworkTopicEntity topic = classworkRepository.findTopicById(dto.getTopicId());
			if (topic == null || !topic.getCourse().getId().equals(dto.getCourseId())) {
				throw new IllegalArgumentException("Selected topic does not belong to this class.");
			}
			cw.setTopic(topic);
		}

		attachFiles(cw, files);
		Set<Integer> reusedFileIds = attachReusedFiles(cw, dto.getReusedFileIds(), teacher);
		attachReusedLessons(cw, dto.getReusedLessonIds(), reusedFileIds, teacher);
		classworkRepository.save(cw);
		return cw;
	}

	@Override
	public ClassworkEntity updateClasswork(Integer id, ClassworkDTO dto, MultipartFile[] files, UserEntity teacher)
			throws IOException {
		ClassworkEntity cw = classworkRepository.findById(id);
		if (cw == null)
			return null;
		verifyTeacher(cw.getCourse().getId(), teacher.getId());
		CourseServiceImpl.verifyCourseActive(cw.getCourse());
		ClassworkEntity.ClassworkType parsedType = validateAndParseClassworkFields(dto);

		cw.setType(parsedType);
		cw.setTitle(dto.getTitle().trim());
		cw.setDescription(dto.getDescription());
		if (parsedType == ClassworkEntity.ClassworkType.material) {
			cw.setDueDate(null);
			cw.setAllowLateSubmission(true);
			cw.setTotalMarks(null);
		} else {
			cw.setDueDate(entityMapper.parseDateTime(dto.getDueDate()));
			if (dto.getAllowLateSubmission() != null) {
				cw.setAllowLateSubmission(dto.getAllowLateSubmission());
			}
			cw.setTotalMarks(dto.getTotalMarks());
		}
		applyQuestionFields(cw, dto);
		if (dto.getStatus() != null && !dto.getStatus().isBlank()) {
			cw.setStatus(ClassworkEntity.ClassworkStatus.valueOf(dto.getStatus()));
		}
		if (dto.getTopicId() != null && dto.getTopicId() > 0) {
			ClassworkTopicEntity topic = classworkRepository.findTopicById(dto.getTopicId());
			if (topic == null || !topic.getCourse().getId().equals(cw.getCourse().getId())) {
				throw new IllegalArgumentException("Selected topic does not belong to this class.");
			}
			cw.setTopic(topic);
		} else {
			cw.setTopic(null);
		}

		if (dto.getRemoveFileIds() != null && !dto.getRemoveFileIds().isEmpty() && cw.getFiles() != null) {
			Set<Integer> removeIds = new HashSet<>(dto.getRemoveFileIds());
			Iterator<ClassworkFileEntity> it = cw.getFiles().iterator();
			while (it.hasNext()) {
				ClassworkFileEntity existing = it.next();
				if (existing.getId() != null && removeIds.contains(existing.getId())) {
					it.remove();
				}
			}
		}

		attachFiles(cw, files);
		classworkRepository.update(cw);
		return cw;
	}

	private void applyQuestionFields(ClassworkEntity cw, ClassworkDTO dto) {
		if (cw.getType() != ClassworkEntity.ClassworkType.question) {
			return;
		}
		String qType = (dto.getQuestionType() != null && "multiple_choice".equalsIgnoreCase(dto.getQuestionType().trim()))
				? "multiple_choice"
				: "short_answer";
		cw.setQuestionType(qType);
		if ("multiple_choice".equals(qType) && dto.getQuestionOptionsList() != null) {
			String joined = dto.getQuestionOptionsList().stream()
					.filter(o -> o != null && !o.isBlank())
					.map(String::trim)
					.collect(Collectors.joining("\n"));
			cw.setQuestionOptions(joined);
		} else {
			cw.setQuestionOptions(null);
		}
		cw.setAllowPeerReply(true);
		cw.setAllowEditAnswer(true);
	}

	private void attachFiles(ClassworkEntity cw, MultipartFile[] files) throws IOException {
		if (files == null)
			return;
		for (MultipartFile file : files) {
			FileStorageHelper.StoredFile stored = fileStorageHelper.storeFile(file, "classwork");
			if (stored != null) {
				ClassworkFileEntity cf = new ClassworkFileEntity();
				cf.setClasswork(cw);
				cf.setFileName(stored.fileName);
				cf.setFileUrl(stored.fileUrl);
				cf.setFileType(stored.fileType);
				cf.setFileSize(stored.fileSize);
				cw.getFiles().add(cf);
			}
		}
	}

	private Set<Integer> attachReusedFiles(ClassworkEntity cw, List<Integer> reusedFileIds, UserEntity teacher)
			throws IOException {
		Set<Integer> attachedSourceIds = new HashSet<>();
		if (reusedFileIds == null || reusedFileIds.isEmpty()) {
			return attachedSourceIds;
		}
		for (Integer fileId : reusedFileIds) {
			if (fileId == null || !attachedSourceIds.add(fileId))
				continue;
			ClassworkFileEntity src = classworkRepository.findFileById(fileId);
			if (src == null || src.getClasswork() == null || src.getClasswork().getCourse() == null)
				continue;
			verifyTeacher(src.getClasswork().getCourse().getId(), teacher.getId());
			FileStorageHelper.StoredFile copied = fileStorageHelper.copyExistingFile(src.getFileUrl(),
					src.getFileName(), src.getFileType(), src.getFileSize(), "classwork");
			ClassworkFileEntity cf = new ClassworkFileEntity();
			cf.setClasswork(cw);
			cf.setFileName(copied.fileName);
			cf.setFileUrl(copied.fileUrl);
			cf.setFileType(copied.fileType);
			cf.setFileSize(copied.fileSize);
			cw.getFiles().add(cf);
		}
		return attachedSourceIds;
	}

	private void attachReusedLessons(ClassworkEntity cw, List<Integer> reusedLessonIds,
			Set<Integer> alreadyReusedFileIds, UserEntity teacher) throws IOException {
		if (reusedLessonIds == null || reusedLessonIds.isEmpty()) {
			return;
		}
		Set<Integer> seenLessons = new HashSet<>();
		for (Integer lessonId : reusedLessonIds) {
			if (lessonId == null || !seenLessons.add(lessonId))
				continue;
			ClassworkEntity src = classworkRepository.findById(lessonId);
			if (src == null || src.getCourse() == null)
				continue;
			verifyTeacher(src.getCourse().getId(), teacher.getId());

			if (src.getFiles() != null) {
				for (ClassworkFileEntity srcFile : src.getFiles()) {
					if (srcFile.getId() != null && !alreadyReusedFileIds.add(srcFile.getId())) {
						continue;
					}
					FileStorageHelper.StoredFile copied = fileStorageHelper.copyExistingFile(srcFile.getFileUrl(),
							srcFile.getFileName(), srcFile.getFileType(), srcFile.getFileSize(), "classwork");
					ClassworkFileEntity cf = new ClassworkFileEntity();
					cf.setClasswork(cw);
					cf.setFileName(copied.fileName);
					cf.setFileUrl(copied.fileUrl);
					cf.setFileType(copied.fileType);
					cf.setFileSize(copied.fileSize);
					cw.getFiles().add(cf);
				}
			}

			String lessonDesc = src.getDescription() != null ? src.getDescription().trim() : "";
			String currentDesc = cw.getDescription() != null ? cw.getDescription().trim() : "";
			if (!lessonDesc.isEmpty() && !currentDesc.contains(lessonDesc)) {
				cw.setDescription(currentDesc.isEmpty()
						? lessonDesc
						: currentDesc + "\n\n--- Reused Lesson: " + src.getTitle() + " ---\n" + lessonDesc);
			} else if (lessonDesc.isEmpty() && (src.getFiles() == null || src.getFiles().isEmpty())) {
				String marker = "Reused lesson: " + src.getTitle();
				if (!currentDesc.contains(marker)) {
					cw.setDescription(currentDesc.isEmpty() ? marker : currentDesc + "\n\n" + marker);
				}
			}
		}
	}

	@Override
	public void deleteClasswork(Integer id, UserEntity teacher) {
		ClassworkEntity cw = classworkRepository.findById(id);
		if (cw != null) {
			verifyTeacher(cw.getCourse().getId(), teacher.getId());
			CourseServiceImpl.verifyCourseActive(cw.getCourse());
			classworkRepository.delete(cw);
		}
	}

	@Override
	public void moveToTop(Integer id, UserEntity teacher) {
		ClassworkEntity cw = classworkRepository.findById(id);
		if (cw == null) {
			throw new IllegalArgumentException("Classwork not found.");
		}
		verifyTeacher(cw.getCourse().getId(), teacher.getId());
		CourseServiceImpl.verifyCourseActive(cw.getCourse());
		cw.setStreamPinnedAt(LocalDateTime.now());
		classworkRepository.update(cw);
	}

	@Override
	@Transactional(readOnly = true)
	public ClassworkEntity findById(Integer id) {
		return classworkRepository.findById(id);
	}

	@Override
	@Transactional(readOnly = true)
	public List<ClassworkEntity> getCourseClasswork(Integer courseId) {
		return classworkRepository.findByCourseId(courseId);
	}

	@Override
	@Transactional(readOnly = true)
	public List<ClassworkEntity> getClassworkForCourses(List<Integer> courseIds) {
		return classworkRepository.findByCourseIds(courseIds);
	}

	@Override
	@Transactional(readOnly = true)
	public List<ClassworkEntity> getClassworkWithFilesForCourses(List<Integer> courseIds) {
		return classworkRepository.findByCourseIdsWithFiles(courseIds);
	}

	@Override
	@Transactional(readOnly = true)
	public List<ClassworkEntity> getReusableClassworkForTeacher(Integer currentCourseId, Integer teacherId) {
		List<Integer> otherTaughtCourseIds = courseRepository.findActiveMembershipsByUserId(teacherId).stream()
				.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.teacher
						&& m.getCourse() != null && !m.getCourse().getId().equals(currentCourseId))
				.map(m -> m.getCourse().getId()).collect(Collectors.toList());
		return classworkRepository.findByCourseIdsWithFiles(otherTaughtCourseIds);
	}

	@Override
	@Transactional(readOnly = true)
	public List<ClassworkEntity> getReusableAttachmentsAndLessonsForTeacher(Integer teacherId) {
		List<Integer> taughtCourseIds = courseRepository.findActiveMembershipsByUserId(teacherId).stream()
				.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.teacher && m.getCourse() != null)
				.map(m -> m.getCourse().getId()).collect(Collectors.toList());
		return classworkRepository.findByCourseIdsWithFiles(taughtCourseIds).stream()
				.filter(cw -> (cw.getFiles() != null && !cw.getFiles().isEmpty())
						|| cw.getType() == ClassworkEntity.ClassworkType.material)
				.collect(Collectors.toList());
	}

	@Override
	public ClassworkEntity reuseClasswork(Integer targetCourseId, Integer sourceClassworkId, Integer targetTopicId,
			List<Integer> selectedFileIds, MultipartFile[] extraFiles, UserEntity teacher) throws IOException {
		verifyTeacher(targetCourseId, teacher.getId());
		verifyCourseActive(targetCourseId);
		ClassworkEntity source = classworkRepository.findById(sourceClassworkId);
		if (source == null || source.getCourse() == null) {
			throw new IllegalArgumentException("Source classwork not found.");
		}
		verifyTeacher(source.getCourse().getId(), teacher.getId());

		CourseEntity targetCourse = courseRepository.findById(targetCourseId);
		ClassworkEntity copy = new ClassworkEntity();
		copy.setCourse(targetCourse);
		copy.setCreatedBy(teacher);
		copy.setType(source.getType());
		copy.setTitle(source.getTitle());
		copy.setDescription(source.getDescription());
		copy.setTotalMarks(source.getTotalMarks());
		copy.setDueDate(source.getDueDate());
		copy.setAllowLateSubmission(source.isLateSubmissionAllowed());
		copy.setQuestionType(source.getQuestionType());
		copy.setQuestionOptions(source.getQuestionOptions());
		copy.setAllowPeerReply(source.getAllowPeerReply());
		copy.setAllowEditAnswer(source.getAllowEditAnswer());
		copy.setStatus(ClassworkEntity.ClassworkStatus.published);

		if (targetTopicId != null && targetTopicId > 0) {
			ClassworkTopicEntity topic = classworkRepository.findTopicById(targetTopicId);
			if (topic == null || !topic.getCourse().getId().equals(targetCourseId)) {
				throw new IllegalArgumentException("Selected topic does not belong to this class.");
			}
			copy.setTopic(topic);
		} else if (targetTopicId != null && targetTopicId == -1 && source.getTopic() != null) {
			String srcTopicName = (source.getTopic().getName() == null || source.getTopic().getName().isBlank())
					? "Untitled"
					: source.getTopic().getName().trim();
			ClassworkTopicEntity matched = classworkRepository.findTopicsByCourseId(targetCourseId).stream()
					.filter(t -> t.getName() != null && t.getName().equalsIgnoreCase(srcTopicName)).findFirst()
					.orElse(null);
			if (matched == null) {
				matched = createTopic(targetCourseId, srcTopicName, teacher);
			}
			copy.setTopic(matched);
		}

		if (selectedFileIds != null && !selectedFileIds.isEmpty()) {
			attachReusedFiles(copy, selectedFileIds, teacher);
		} else if (source.getFiles() != null && !source.getFiles().isEmpty()) {
			List<Integer> allFileIds = source.getFiles().stream().map(ClassworkFileEntity::getId)
					.collect(Collectors.toList());
			attachReusedFiles(copy, allFileIds, teacher);
		}

		attachFiles(copy, extraFiles);
		classworkRepository.save(copy);
		return copy;
	}
}