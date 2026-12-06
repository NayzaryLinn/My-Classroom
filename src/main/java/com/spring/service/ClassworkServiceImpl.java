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
		CourseEntity course = courseRepository.findById(courseId);
		ClassworkTopicEntity topic = new ClassworkTopicEntity();
		topic.setCourse(course);
		topic.setName(name.trim());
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
		CourseEntity course = courseRepository.findById(dto.getCourseId());

		ClassworkEntity cw = new ClassworkEntity();
		cw.setCourse(course);
		cw.setCreatedBy(teacher);
		cw.setType(ClassworkEntity.ClassworkType.valueOf(dto.getType()));
		cw.setTitle(dto.getTitle().trim());
		cw.setDescription(dto.getDescription());
		cw.setDueDate(entityMapper.parseDateTime(dto.getDueDate()));
		cw.setTotalMarks(dto.getTotalMarks());
		cw.setStatus(dto.getStatus() != null && !dto.getStatus().isBlank()
				? ClassworkEntity.ClassworkStatus.valueOf(dto.getStatus())
				: ClassworkEntity.ClassworkStatus.published);

		if (dto.getTopicId() != null && dto.getTopicId() > 0) {
			cw.setTopic(classworkRepository.findTopicById(dto.getTopicId()));
		}

		attachFiles(cw, files);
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

		cw.setType(ClassworkEntity.ClassworkType.valueOf(dto.getType()));
		cw.setTitle(dto.getTitle().trim());
		cw.setDescription(dto.getDescription());
		cw.setDueDate(entityMapper.parseDateTime(dto.getDueDate()));
		cw.setTotalMarks(dto.getTotalMarks());
		if (dto.getStatus() != null && !dto.getStatus().isBlank()) {
			cw.setStatus(ClassworkEntity.ClassworkStatus.valueOf(dto.getStatus()));
		}
		cw.setTopic(
				dto.getTopicId() != null && dto.getTopicId() > 0 ? classworkRepository.findTopicById(dto.getTopicId())
						: null);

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
}