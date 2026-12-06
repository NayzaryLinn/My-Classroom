package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CourseDTO {
	private Integer id;
	private String courseName;
	private String courseCode;
	private String section;
	private String subject;
	private String description;
	private String classImage;
	private String classStatus;
}
