package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class UserDTO {
	private Integer id;
	private String fullName;
	private String email;
	private String password;
	private String confirmPassword;
	private String profileImage;
}
