package com.spring.service;

import com.spring.dto.UserDTO;
import com.spring.entity.UserEntity;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

public interface UserService {
	UserEntity register(UserDTO dto);

	UserEntity login(String email, String password);

	UserEntity findById(Integer id);

	UserEntity findByEmail(String email);

	UserEntity updateProfile(Integer userId, String fullName, MultipartFile profileImageFile, String currentPassword,
			String newPassword, String confirmPassword) throws IOException;

	String generatePasswordResetCode(String email);

	boolean resetPasswordWithCode(String email, String code, String newPassword);
}