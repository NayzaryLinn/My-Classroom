package com.spring.mapper;

import com.spring.dto.*;
import com.spring.entity.*;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;

@Component
public class EntityMapper {

	private static final DateTimeFormatter ISO_LOCAL_DATE_TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");

	public UserDTO toUserDTO(UserEntity entity) {
		if (entity == null)
			return null;
		UserDTO dto = new UserDTO();
		dto.setId(entity.getId());
		dto.setFullName(entity.getFullName());
		dto.setEmail(entity.getEmail());
		dto.setProfileImage(entity.getProfileImage());
		return dto;
	}

	public CourseEntity toCourseEntity(CourseDTO dto) {
		CourseEntity entity = new CourseEntity();
		entity.setId(dto.getId());
		entity.setCourseName(dto.getCourseName());
		entity.setSection(dto.getSection());
		entity.setSubject(dto.getSubject());
		entity.setDescription(dto.getDescription());
		entity.setClassImage(dto.getClassImage());
		if (dto.getClassStatus() != null && !dto.getClassStatus().isBlank()) {
			entity.setClassStatus(CourseEntity.ClassStatus.valueOf(dto.getClassStatus()));
		}
		return entity;
	}

	public CourseDTO toCourseDTO(CourseEntity entity) {
		if (entity == null)
			return null;
		CourseDTO dto = new CourseDTO();
		dto.setId(entity.getId());
		dto.setCourseName(entity.getCourseName());
		dto.setCourseCode(entity.getCourseCode());
		dto.setSection(entity.getSection());
		dto.setSubject(entity.getSubject());
		dto.setDescription(entity.getDescription());
		dto.setClassImage(entity.getClassImage());
		dto.setClassStatus(entity.getClassStatus().name());
		return dto;
	}

	public ClassworkDTO toClassworkDTO(ClassworkEntity entity) {
		if (entity == null)
			return null;
		ClassworkDTO dto = new ClassworkDTO();
		dto.setId(entity.getId());
		dto.setCourseId(entity.getCourse().getId());
		dto.setTopicId(entity.getTopic() != null ? entity.getTopic().getId() : null);
		dto.setType(entity.getType().name());
		dto.setTitle(entity.getTitle());
		dto.setDescription(entity.getDescription());
		dto.setDueDate(entity.getDueDate() != null ? entity.getDueDate().format(ISO_LOCAL_DATE_TIME) : "");
		dto.setAllowLateSubmission(entity.isLateSubmissionAllowed());
		dto.setTotalMarks(entity.getTotalMarks());
		dto.setQuestionType(entity.getQuestionType());
		dto.setQuestionOptionsList(entity.getOptionList());
		dto.setAllowPeerReply(entity.isPeerReplyAllowed());
		dto.setAllowEditAnswer(entity.isEditAnswerAllowed());
		dto.setStatus(entity.getStatus().name());
		return dto;
	}

	public LocalDateTime parseDateTime(String dateTimeStr) {
		if (dateTimeStr == null || dateTimeStr.trim().isEmpty()) {
			return null;
		}
		try {
			return LocalDateTime.parse(dateTimeStr.trim(), ISO_LOCAL_DATE_TIME);
		} catch (DateTimeParseException ex) {
			throw new IllegalArgumentException("Please enter a valid due date and time.");
		}
	}
}