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
import java.util.List;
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

	@Override
	public ClassworkTopicEntity createTopic(Integer courseId, String name, UserEntity teacher) {
		verifyTeacher(courseId, teacher.getId());
		String cleanName = (name == null || name.isBlank()) ? "Untitled" : name.trim();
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

	@Override
	public ClassworkEntity createClasswork(ClassworkDTO dto, MultipartFile[] files, UserEntity teacher)
			throws IOException {
		verifyTeacher(dto.getCourseId(), teacher.getId());
		if (dto.getTitle() == null || dto.getTitle().isBlank()) {
			throw new IllegalArgumentException("Classwork title is required.");
		}
		CourseEntity course = courseRepository.findById(dto.getCourseId());

		ClassworkEntity cw = new ClassworkEntity();
		cw.setCourse(course);
		cw.setCreatedBy(teacher);
		cw.setType(ClassworkEntity.ClassworkType.valueOf(dto.getType()));
		cw.setTitle(dto.getTitle().trim());
		cw.setDescription(dto.getDescription());
		cw.setDueDate(entityMapper.parseDateTime(dto.getDueDate()));
		cw.setAllowLateSubmission(dto.getAllowLateSubmission() != null ? dto.getAllowLateSubmission() : Boolean.TRUE);
		cw.setTotalMarks(dto.getTotalMarks());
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
		attachReusedFiles(cw, dto.getReusedFileIds(), teacher);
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
		if (dto.getTitle() == null || dto.getTitle().isBlank()) {
			throw new IllegalArgumentException("Classwork title is required.");
		}

		cw.setType(ClassworkEntity.ClassworkType.valueOf(dto.getType()));
		cw.setTitle(dto.getTitle().trim());
		cw.setDescription(dto.getDescription());
		cw.setDueDate(entityMapper.parseDateTime(dto.getDueDate()));
		if (dto.getAllowLateSubmission() != null) {
			cw.setAllowLateSubmission(dto.getAllowLateSubmission());
		}
		cw.setTotalMarks(dto.getTotalMarks());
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

		attachFiles(cw, files);
		classworkRepository.update(cw);
		return cw;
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

	private void attachReusedFiles(ClassworkEntity cw, List<Integer> reusedFileIds, UserEntity teacher)
			throws IOException {
		if (reusedFileIds == null || reusedFileIds.isEmpty()) {
			return;
		}
		for (Integer fileId : reusedFileIds) {
			if (fileId == null)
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
	}

	@Override
	public void deleteClasswork(Integer id, UserEntity teacher) {
		ClassworkEntity cw = classworkRepository.findById(id);
		if (cw != null) {
			verifyTeacher(cw.getCourse().getId(), teacher.getId());
			classworkRepository.delete(cw);
		}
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
	public ClassworkEntity reuseClasswork(Integer targetCourseId, Integer sourceClassworkId, Integer targetTopicId,
			List<Integer> selectedFileIds, MultipartFile[] extraFiles, UserEntity teacher) throws IOException {
		verifyTeacher(targetCourseId, teacher.getId());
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