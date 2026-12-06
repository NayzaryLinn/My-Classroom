package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class InvitationDTO {
	private Integer courseId;
	private String invitedEmail;
	private String invitedRole;
}
