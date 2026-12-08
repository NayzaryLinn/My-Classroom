 package com.spring.controller;

import com.spring.dto.UserDTO;
import com.spring.entity.UserEntity;
import com.spring.service.CourseService;
import com.spring.service.UserService;
import com.spring.util.ValidationUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

@Controller
public class AuthController {

	@Autowired
	private UserService userService;

	@Autowired
	private CourseService courseService;

	@GetMapping("/")
	public String root(HttpSession session) {
		if (session.getAttribute("loggedInUser") != null) {
			return "redirect:/dashboard";
		}
		return "redirect:/login";
	}

	@GetMapping("/login")
	public String showLoginPage() {
		return "login";
	}

	@PostMapping("/login")
	public String processLogin(@RequestParam("email") String email, @RequestParam("password") String password,
			HttpSession session, RedirectAttributes redirectAttributes) {
		if (!ValidationUtils.isValidEmail(email) || password == null || password.isBlank()) {
			redirectAttributes.addFlashAttribute("errorMessage", "Please enter a valid email address and password.");
			return "redirect:/login";
		}
		UserEntity user = userService.login(email.trim().toLowerCase(), password);
		if (user == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "Invalid email or password.");
			return "redirect:/login";
		}
		session.setAttribute("loggedInUser", user);
		return "redirect:/dashboard";
	}

	@GetMapping("/register")
	public String showRegisterPage(Model model) {
		model.addAttribute("userDTO", new UserDTO());
		return "register";
	}

	@PostMapping("/register")
	public String processRegister(@ModelAttribute("userDTO") UserDTO userDTO, RedirectAttributes redirectAttributes) {
		if (userDTO.getFullName() == null || userDTO.getFullName().trim().length() < 2
				|| userDTO.getFullName().trim().length() > 100) {
			redirectAttributes.addFlashAttribute("errorMessage", "Full name must be between 2 and 100 characters.");
			return "redirect:/register";
		}
		if (!ValidationUtils.isValidEmail(userDTO.getEmail())) {
			redirectAttributes.addFlashAttribute("errorMessage", "Please enter a valid email address.");
			return "redirect:/register";
		}
		if (userDTO.getPassword() == null || userDTO.getPassword().length() < 6) {
			redirectAttributes.addFlashAttribute("errorMessage", "Password must be at least 6 characters.");
			return "redirect:/register";
		}
		if (!userDTO.getPassword().equals(userDTO.getConfirmPassword())) {
			redirectAttributes.addFlashAttribute("errorMessage", "Passwords do not match.");
			return "redirect:/register";
		}
		try {
			userService.register(userDTO);
			redirectAttributes.addFlashAttribute("successMessage", "Registration successful! Please sign in.");
			return "redirect:/login";
		} catch (IllegalArgumentException e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
			return "redirect:/register";
		}
	}

	@GetMapping("/logout")
	public String logout(HttpSession session) {
		session.invalidate();
		return "redirect:/login";
	}

	@GetMapping("/profile")
	public String showProfile(HttpSession session, Model model) {
		UserEntity sessionUser = (UserEntity) session.getAttribute("loggedInUser");
		UserEntity freshUser = userService.findById(sessionUser.getId());
		session.setAttribute("loggedInUser", freshUser);

		model.addAttribute("activeNav", "profile");
		model.addAttribute("user", freshUser);
		model.addAttribute("activeCourses", courseService.getActiveCourses(freshUser.getId()));
		model.addAttribute("archivedCourses", courseService.getArchivedCourses(freshUser.getId()));
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(freshUser.getId()));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(freshUser.getEmail()));
		return "profile";
	}

	@PostMapping("/profile")
	public String updateProfile(@RequestParam(value = "fullName", required = false) String fullName,
			@RequestParam(value = "profileImageFile", required = false) MultipartFile profileImageFile,
			@RequestParam(value = "currentPassword", required = false) String currentPassword,
			@RequestParam(value = "newPassword", required = false) String newPassword,
			@RequestParam(value = "confirmPassword", required = false) String confirmPassword,
			@RequestParam(value = "section", defaultValue = "profile") String section, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity sessionUser = (UserEntity) session.getAttribute("loggedInUser");
		String effectiveName = (fullName != null) ? fullName : sessionUser.getFullName();
		try {
			UserEntity updated = userService.updateProfile(sessionUser.getId(), effectiveName, profileImageFile,
					currentPassword, newPassword, confirmPassword);
			session.setAttribute("loggedInUser", updated);
			redirectAttributes.addFlashAttribute("activeSection", section);
			String successMsg = "Profile settings saved successfully.";
			if ("security".equals(section)) {
				successMsg = "Password updated successfully.";
			} else if ("photo".equals(section)) {
				successMsg = "Profile picture updated successfully.";
			}
			redirectAttributes.addFlashAttribute("successMessage", successMsg);
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("activeSection", section);
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/profile";
	}

	@GetMapping("/forgot-password")
	public String showForgotPassword() {
		return "forgot_password";
	}

	@PostMapping("/forgot-password")
	public String requestResetCode(@RequestParam("email") String email, RedirectAttributes redirectAttributes) {
		if (!ValidationUtils.isValidEmail(email)) {
			redirectAttributes.addFlashAttribute("errorMessage", "Please enter a valid email address.");
			return "redirect:/forgot-password";
		}
		try {
			String code = userService.generatePasswordResetCode(email.trim().toLowerCase());
			redirectAttributes.addFlashAttribute("resetEmail", email.trim().toLowerCase());
			redirectAttributes.addFlashAttribute("successMessage",
					"Verification code generated (Demo Dev Code: " + code + "). Valid for 15 minutes.");
		} catch (IllegalArgumentException e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/forgot-password";
	}

	@PostMapping("/reset-password")
	public String resetPassword(@RequestParam("email") String email, @RequestParam("code") String code,
			@RequestParam("newPassword") String newPassword, RedirectAttributes redirectAttributes) {
		if (!ValidationUtils.isValidEmail(email)) {
			redirectAttributes.addFlashAttribute("errorMessage", "Please enter a valid email address.");
			return "redirect:/forgot-password";
		}
		if (code == null || !code.trim().matches("\\d{6}")) {
			redirectAttributes.addFlashAttribute("resetEmail", email.trim().toLowerCase());
			redirectAttributes.addFlashAttribute("errorMessage", "Verification code must be 6 digits.");
			return "redirect:/forgot-password";
		}
		if (newPassword == null || newPassword.length() < 6) {
			redirectAttributes.addFlashAttribute("resetEmail", email.trim().toLowerCase());
			redirectAttributes.addFlashAttribute("errorMessage", "New password must be at least 6 characters.");
			return "redirect:/forgot-password";
		}
		boolean success = userService.resetPasswordWithCode(email, code, newPassword);
		if (success) {
			redirectAttributes.addFlashAttribute("successMessage", "Password reset successful! You can now log in.");
			return "redirect:/login";
		}
		redirectAttributes.addFlashAttribute("resetEmail", email);
		redirectAttributes.addFlashAttribute("errorMessage", "Invalid or expired reset code.");
		return "redirect:/forgot-password";
	}
}