package com.spring.controller;

import com.spring.dto.CourseDTO;
import com.spring.entity.CourseEntity;
import com.spring.entity.CourseMemberEntity;
import com.spring.entity.InvitationEntity;
import com.spring.entity.UserEntity;
import com.spring.service.CourseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.List;

@Controller
public class DashboardController {

	@Autowired
	private CourseService courseService;

	@GetMapping("/dashboard")
	public String dashboard(@RequestParam(value = "filter", defaultValue = "all") String filter, HttpSession session,
			Model model) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		List<CourseEntity> activeCourses = courseService.getActiveCourses(user.getId());
		List<CourseEntity> archivedCourses = courseService.getArchivedCourses(user.getId());
		List<CourseEntity> allCourses = new ArrayList<>(activeCourses);
		allCourses.addAll(archivedCourses);

		model.addAttribute("activeNav", "home");
		model.addAttribute("activeCourses", activeCourses);
		model.addAttribute("archivedCourses", archivedCourses);
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(user.getId()));
		model.addAttribute("mutedCourseIds", courseService.getMutedCourseIds(user.getId()));
		model.addAttribute("courseTeachersMap", courseService.getCourseTeachersDisplayMap(allCourses));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("courseDTO", new CourseDTO());
		model.addAttribute("filterMode", filter);
		return "dashboard";
	}

	@PostMapping("/courses/create")
	public String createCourse(@ModelAttribute("courseDTO") CourseDTO courseDTO,
			@RequestParam(value = "classImageFile", required = false) MultipartFile classImageFile, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		if (courseDTO.getCourseName() == null || courseDTO.getCourseName().isBlank()) {
			redirectAttributes.addFlashAttribute("errorMessage", "Class Name is required");
			return "redirect:/dashboard";
		}
		try {
			CourseEntity created = courseService.createCourse(courseDTO, classImageFile, user);
			redirectAttributes.addFlashAttribute("successMessage",
					"Class '" + created.getCourseName() + "' created! Class code: " + created.getCourseCode());
			return "redirect:/courses/" + created.getId() + "/stream";
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
			return "redirect:/dashboard";
		}
	}

	@GetMapping("/courses/join")
	public String joinCourseByInviteLink(@RequestParam(value = "code", required = false) String code,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		if (code == null || code.isBlank()) {
			redirectAttributes.addFlashAttribute("errorMessage", "Invalid class invite link.");
			return "redirect:/dashboard";
		}
		try {
			CourseEntity joined = courseService.joinCourseByCode(code, user);
			redirectAttributes.addFlashAttribute("successMessage", "Joined " + joined.getCourseName() + "!");
			return "redirect:/courses/" + joined.getId() + "/stream";
		} catch (IllegalArgumentException e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
			return "redirect:/dashboard";
		}
	}

	@PostMapping("/courses/join")
	public String joinCourse(@RequestParam("courseCode") String courseCode, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			CourseEntity joined = courseService.joinCourseByCode(courseCode, user);
			redirectAttributes.addFlashAttribute("successMessage", "Joined " + joined.getCourseName() + "!");
			return "redirect:/courses/" + joined.getId() + "/stream";
		} catch (IllegalArgumentException e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
			return "redirect:/dashboard";
		}
	}

	@PostMapping("/courses/{courseId}/edit")
	public String editCourse(@PathVariable("courseId") Integer courseId, @ModelAttribute CourseDTO courseDTO,
			@RequestParam(value = "classImageFile", required = false) MultipartFile classImageFile, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			courseService.updateCourse(courseId, courseDTO, classImageFile, user);
			redirectAttributes.addFlashAttribute("successMessage", "Class settings updated.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/courses/{courseId}/archive")
	public String toggleArchive(@PathVariable("courseId") Integer courseId,
			@RequestParam(value = "redirectTo", required = false) String redirectTo, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			courseService.toggleArchiveCourse(courseId, user);
			CourseEntity updated = courseService.findById(courseId);
			boolean isNowArchived = updated.getClassStatus() == CourseEntity.ClassStatus.archived;
			redirectAttributes.addFlashAttribute("successMessage",
					isNowArchived ? "Class '" + updated.getCourseName() + "' moved to Archived Classes."
							: "Class '" + updated.getCourseName() + "' restored to active classes.");
			if (redirectTo != null && !redirectTo.isBlank()) {
				return "redirect:" + redirectTo;
			}
			return isNowArchived ? "redirect:/dashboard" : "redirect:/dashboard?filter=archived";
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
			return "redirect:/dashboard";
		}
	}

	@PostMapping("/courses/{courseId}/delete")
	public String deleteCourse(@PathVariable("courseId") Integer courseId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			courseService.deleteCourse(courseId, user);
			redirectAttributes.addFlashAttribute("successMessage", "Class deleted permanently.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/dashboard";
	}

	@PostMapping("/invitations/{id}/accept")
	public String acceptInvitation(@PathVariable("id") Integer id, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			InvitationEntity accepted = courseService.acceptInvitation(id, user);
			if (accepted.getInvitedRole() == CourseMemberEntity.MemberRole.teacher) {
				redirectAttributes.addFlashAttribute("successMessage",
						"Co-Teacher invitation accepted! You now have Teacher access to '"
								+ accepted.getCourse().getCourseName() + "'.");
				return "redirect:/courses/" + accepted.getCourse().getId() + "/people";
			}
			redirectAttributes.addFlashAttribute("successMessage",
					"Invitation accepted! Joined '" + accepted.getCourse().getCourseName() + "'.");
			return "redirect:/courses/" + accepted.getCourse().getId() + "/stream";
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/dashboard";
	}

	@PostMapping("/invitations/{id}/reject")
	public String rejectInvitation(@PathVariable("id") Integer id,
			@RequestParam(value = "redirectUrl", required = false) String redirectUrl, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		courseService.rejectInvitation(id, user);
		redirectAttributes.addFlashAttribute("successMessage", "Invitation declined.");
		if (redirectUrl != null && redirectUrl.startsWith("/")) {
			return "redirect:" + redirectUrl;
		}
		return "redirect:/dashboard";
	}
}