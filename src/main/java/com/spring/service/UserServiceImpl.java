package com.spring.service;

import com.spring.dto.UserDTO;
import com.spring.entity.PasswordResetTokenEntity;
import com.spring.entity.UserEntity;
import com.spring.repository.UserRepository;
import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
@Transactional
public class UserServiceImpl implements UserService {

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private FileStorageHelper fileStorageHelper;

	@Override
	public UserEntity register(UserDTO dto) {
		if (userRepository.findByEmail(dto.getEmail()) != null) {
			throw new IllegalArgumentException("An account with this email already exists.");
		}
		UserEntity user = new UserEntity();
		user.setFullName(dto.getFullName().trim());
		user.setEmail(dto.getEmail().trim().toLowerCase());
		user.setPassword(BCrypt.hashpw(dto.getPassword(), BCrypt.gensalt()));
		user.setProfileImage(dto.getProfileImage());
		userRepository.save(user);
		return user;
	}

	@Override
	@Transactional(readOnly = true)
	public UserEntity login(String email, String password) {
		if (email == null || password == null)
			return null;
		UserEntity user = userRepository.findByEmail(email);
		if (user != null && BCrypt.checkpw(password, user.getPassword())) {
			return user;
		}
		return null;
	}

	@Override
	@Transactional(readOnly = true)
	public UserEntity findById(Integer id) {
		return userRepository.findById(id);
	}

	@Override
	@Transactional(readOnly = true)
	public UserEntity findByEmail(String email) {
		return userRepository.findByEmail(email);
	}

	@Override
	public UserEntity updateProfile(Integer userId, String fullName, MultipartFile profileImageFile,
			String currentPassword, String newPassword, String confirmPassword) throws IOException {
		UserEntity user = userRepository.findById(userId);
		if (user == null) {
			throw new IllegalArgumentException("User account not found.");
		}

		if (fullName == null || fullName.trim().length() < 2 || fullName.trim().length() > 100) {
			throw new IllegalArgumentException("Username must be between 2 and 100 characters.");
		}
		user.setFullName(fullName.trim());

		boolean wantsPasswordChange = (currentPassword != null && !currentPassword.isBlank())
				|| (newPassword != null && !newPassword.isBlank())
				|| (confirmPassword != null && !confirmPassword.isBlank());

		if (wantsPasswordChange) {
			if (currentPassword == null || currentPassword.isBlank()) {
				throw new IllegalArgumentException("Please enter your current password to set a new password.");
			}
			if (!BCrypt.checkpw(currentPassword, user.getPassword())) {
				throw new IllegalArgumentException("Current password is incorrect.");
			}
			if (newPassword == null || newPassword.length() < 6) {
				throw new IllegalArgumentException("New password must be at least 6 characters long.");
			}
			if (!newPassword.equals(confirmPassword)) {
				throw new IllegalArgumentException("New password and confirmation do not match.");
			}
			user.setPassword(BCrypt.hashpw(newPassword, BCrypt.gensalt()));
		}

		if (profileImageFile != null && !profileImageFile.isEmpty()) {
			String contentType = profileImageFile.getContentType();
			if (contentType == null || !contentType.startsWith("image/")) {
				throw new IllegalArgumentException(
						"Profile picture must be a valid image file (PNG, JPG, GIF, or WebP).");
			}
			if (profileImageFile.getSize() > 5 * 1024 * 1024) {
				throw new IllegalArgumentException("Profile picture must be smaller than 5 MB.");
			}
			FileStorageHelper.StoredFile stored = fileStorageHelper.storeFile(profileImageFile, "profiles");
			if (stored != null) {
				user.setProfileImage(stored.fileUrl);
			}
		}

		userRepository.update(user);
		return user;
	}

	@Override
	public String generatePasswordResetCode(String email) {
		UserEntity user = userRepository.findByEmail(email);
		if (user == null) {
			throw new IllegalArgumentException("No account found with that email.");
		}
		String rawCode = String.format("%06d", new SecureRandom().nextInt(1_000_000));
		PasswordResetTokenEntity token = new PasswordResetTokenEntity();
		token.setUser(user);
		token.setCodeHash(BCrypt.hashpw(rawCode, BCrypt.gensalt()));
		token.setExpiresAt(LocalDateTime.now().plusMinutes(15));
		token.setUsed(false);
		token.setAttempts(0);
		userRepository.saveResetToken(token);
		return rawCode;
	}

	@Override
	public boolean resetPasswordWithCode(String email, String code, String newPassword) {
		UserEntity user = userRepository.findByEmail(email);
		if (user == null)
			return false;
		PasswordResetTokenEntity token = userRepository.findLatestValidToken(user.getId());
		if (token == null || token.getAttempts() >= 5)
			return false;

		token.setAttempts(token.getAttempts() + 1);
		if (!BCrypt.checkpw(code.trim(), token.getCodeHash())) {
			userRepository.saveResetToken(token);
			return false;
		}

		token.setVerifiedAt(LocalDateTime.now());
		token.setUsed(true);
		userRepository.saveResetToken(token);

		user.setPassword(BCrypt.hashpw(newPassword, BCrypt.gensalt()));
		userRepository.update(user);
		return true;
	}
}