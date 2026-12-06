package com.spring.repository;

import com.spring.entity.PasswordResetTokenEntity;
import com.spring.entity.UserEntity;

public interface UserRepository {
	
	public void save(UserEntity user);

	public void update(UserEntity user);

	public UserEntity findById(Integer id);

	public UserEntity findByEmail(String email);

	public void saveResetToken(PasswordResetTokenEntity token);

	public PasswordResetTokenEntity findLatestValidToken(Integer userId);
}