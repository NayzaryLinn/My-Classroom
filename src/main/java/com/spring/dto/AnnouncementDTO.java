package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AnnouncementDTO {
	private Integer id;
	private Integer courseId;
	private String title;
	private String content;
}
