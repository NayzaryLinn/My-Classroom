package com.spring.service;

import com.spring.dto.ClassworkDTO;
import com.spring.entity.ClassworkEntity;
import com.spring.entity.ClassworkTopicEntity;
import com.spring.entity.UserEntity;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

public interface ClassworkService {
	ClassworkTopicEntity createTopic(Integer courseId, String name, UserEntity teacher);

	public void deleteTopic(Integer courseId, Integer topicId, UserEntity teacher);

	List<ClassworkTopicEntity> getCourseTopics(Integer courseId);

	ClassworkEntity createClasswork(ClassworkDTO dto, MultipartFile[] files, UserEntity teacher) throws IOException;

	ClassworkEntity updateClasswork(Integer id, ClassworkDTO dto, MultipartFile[] files, UserEntity teacher)
			throws IOException;

	public void deleteClasswork(Integer id, UserEntity teacher);

	void moveToTop(Integer id, UserEntity teacher);

	ClassworkEntity findById(Integer id);

	List<ClassworkEntity> getCourseClasswork(Integer courseId);

	List<ClassworkEntity> getClassworkForCourses(List<Integer> courseIds);

	List<ClassworkEntity> getClassworkWithFilesForCourses(List<Integer> courseIds);

	List<ClassworkEntity> getReusableClassworkForTeacher(Integer currentCourseId, Integer teacherId);

	List<ClassworkEntity> getReusableAttachmentsAndLessonsForTeacher(Integer teacherId);

	ClassworkEntity reuseClasswork(Integer targetCourseId, Integer sourceClassworkId, Integer targetTopicId,
			List<Integer> selectedFileIds, MultipartFile[] extraFiles, UserEntity teacher) throws IOException;
}