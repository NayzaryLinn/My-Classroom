package com.spring.dto;

import java.math.BigDecimal;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ClassworkDTO {
	private Integer id;
	private Integer courseId;
	private Integer topicId;
	private String type;
	private String title;
	private String description;
	private String dueDate;
	private BigDecimal totalMarks;
	private String status;
}
