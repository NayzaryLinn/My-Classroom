package com.spring.dto;

import java.math.BigDecimal;
import java.util.List;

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
	private Boolean allowLateSubmission = true;
	private BigDecimal totalMarks;
	private String status;
	private List<Integer> reusedFileIds;
}
