package com.spring.dto;

import java.math.BigDecimal;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SubmissionDTO {
	private Integer id;
	private Integer classworkId;
	private String comment;
	private BigDecimal marks;
	private String feedback;
	private String status;
}
