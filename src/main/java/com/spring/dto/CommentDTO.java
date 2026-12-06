package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CommentDTO {
	private Integer id;
	private Integer courseId;
	private Integer replyToCommentId;
	private Integer targetId;
	private String targetType;
	private String content;
}
