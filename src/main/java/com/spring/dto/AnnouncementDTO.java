package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class AnnouncementDTO {
	private Integer id;
	private Integer courseId;
	private String title;
	private String content;
	private String visibility;
	private List<Integer> allowedUserIds;
}
