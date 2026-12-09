package com.spring.controller;

import com.spring.dto.InvitationDTO;
import com.spring.entity.CourseEntity;
import com.spring.entity.CourseMemberEntity;
import com.spring.entity.UserEntity;
import com.spring.service.CourseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.List;
import java.util.stream.Collectors;

@Controller
@RequestMapping("/courses/{courseId}")
public class PeopleController {

	@Autowired
	private CourseService courseService;

	@GetMapping("/people")
	public String viewPeople(@PathVariable("courseId") Integer courseId, HttpSession session, Model model,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		CourseMemberEntity membership = courseService.getActiveMembership(courseId, user.getId());
		if (membership == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "You are not enrolled in this class.");
			return "redirect:/dashboard";
		}

		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		if (!isTeacher && Boolean.TRUE.equals(membership.getIsMuted())) {
			redirectAttributes.addFlashAttribute("errorMessage",
					"You have been muted by your teacher and cannot view course activities or perform actions in this class.");
			return "redirect:/courses/" + courseId + "/stream";
		}
		CourseEntity course = courseService.findById(courseId);
		List<CourseMemberEntity> allMembers = courseService.getCourseMembers(courseId);
		List<CourseMemberEntity> teachers = allMembers.stream()
				.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.teacher).collect(Collectors.toList());
		List<CourseMemberEntity> students = allMembers.stream()
				.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.student).collect(Collectors.toList());
		model.addAttribute("course", course);
		model.addAttribute("membership", membership);
		model.addAttribute("isTeacher", isTeacher);
		model.addAttribute("activeTab", "people");
		model.addAttribute("activeCourses", courseService.getActiveCourses(user.getId()));
		model.addAttribute("archivedCourses", courseService.getArchivedCourses(user.getId()));
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(user.getId()));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("teachers", teachers);
		model.addAttribute("students", students);
		if (isTeacher) {
			model.addAttribute("pendingInvitations", courseService.getPendingInvitationsForCourse(courseId));
		}
		return "course_people";
	}

	@PostMapping("/invite")
	public String inviteMember(@PathVariable("courseId") Integer courseId, @ModelAttribute InvitationDTO dto,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		dto.setCourseId(courseId);
		try {
			courseService.inviteMember(dto, user);
			redirectAttributes.addFlashAttribute("successMessage", "Invitation sent to " + dto.getInvitedEmail());
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/people";
	}

	@PostMapping("/members/{memberId}/remove")
	public String removeMember(@PathVariable("courseId") Integer courseId, @PathVariable("memberId") Integer memberId,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			courseService.removeMember(courseId, memberId, user);
			redirectAttributes.addFlashAttribute("successMessage", "Member removed from class.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/people";
	}

	@PostMapping("/members/{memberId}/mute")
	public String toggleMute(@PathVariable("courseId") Integer courseId, @PathVariable("memberId") Integer memberId,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			courseService.toggleMuteStudent(courseId, memberId, user);
			redirectAttributes.addFlashAttribute("successMessage", "Student mute status updated.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/people";
	}

	@PostMapping("/invitations/{invId}/cancel")
	public String cancelInvitation(@PathVariable("courseId") Integer courseId, @PathVariable("invId") Integer invId,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		courseService.cancelInvitation(invId, user);
		redirectAttributes.addFlashAttribute("successMessage", "Invitation cancelled.");
		return "redirect:/courses/" + courseId + "/people";
	}
}