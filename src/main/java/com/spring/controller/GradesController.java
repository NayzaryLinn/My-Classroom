package com.spring.controller;

import com.spring.entity.*;
import com.spring.service.ClassworkService;
import com.spring.service.CourseService;
import com.spring.service.SubmissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import java.util.stream.Collectors;

@Controller
public class GradesController {

	@Autowired
	private CourseService courseService;

	@Autowired
	private ClassworkService classworkService;

	@Autowired
	private SubmissionService submissionService;

	@GetMapping("/courses/{courseId}/grades")
	public String viewCourseGrades(@PathVariable("courseId") Integer courseId,
			@RequestParam(value = "sort", defaultValue = "firstName") String sort, HttpSession session, Model model,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		CourseMemberEntity membership = courseService.getActiveMembership(courseId, user.getId());
		if (membership == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "You are not enrolled in this class.");
			return "redirect:/dashboard";
		}
		if (membership.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			redirectAttributes.addFlashAttribute("errorMessage", "Only teachers can access the Grades tab.");
			return "redirect:/courses/" + courseId + "/stream";
		}

		CourseEntity course = courseService.findById(courseId);
		List<CourseMemberEntity> students = courseService.getCourseMembers(courseId).stream()
				.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.student)
				.collect(Collectors.toList());

		if ("lastName".equalsIgnoreCase(sort)) {
			students.sort(Comparator.comparing(m -> extractLastName(m.getUser().getFullName()),
					String.CASE_INSENSITIVE_ORDER));
		} else {
			students.sort(Comparator.comparing(m -> m.getUser().getFullName() != null ? m.getUser().getFullName() : "",
					String.CASE_INSENSITIVE_ORDER));
		}

		List<ClassworkEntity> gradableItems = classworkService.getCourseClasswork(courseId).stream()
				.filter(cw -> cw.getType() == ClassworkEntity.ClassworkType.assignment
						|| cw.getType() == ClassworkEntity.ClassworkType.question)
				.collect(Collectors.toList());

		List<SubmissionEntity> courseSubmissions = submissionService
				.getSubmissionsForCoursesWithFiles(Collections.singletonList(courseId));

		Map<Integer, Map<Integer, SubmissionEntity>> submissionGrid = new HashMap<>();
		for (SubmissionEntity sub : courseSubmissions) {
			if (sub.getStudent() != null && sub.getClasswork() != null) {
				submissionGrid.computeIfAbsent(sub.getStudent().getId(), k -> new HashMap<>())
						.put(sub.getClasswork().getId(), sub);
			}
		}

		Map<Integer, String> classAverages = new HashMap<>();
		for (ClassworkEntity cw : gradableItems) {
			List<BigDecimal> marksList = new ArrayList<>();
			for (CourseMemberEntity st : students) {
				Map<Integer, SubmissionEntity> row = submissionGrid.get(st.getUser().getId());
				if (row != null) {
					SubmissionEntity sub = row.get(cw.getId());
					if (sub != null && sub.getMarks() != null) {
						marksList.add(sub.getMarks());
					}
				}
			}
			if (marksList.isEmpty()) {
				classAverages.put(cw.getId(), "—");
			} else {
				BigDecimal sum = marksList.stream().reduce(BigDecimal.ZERO, BigDecimal::add);
				BigDecimal avg = sum.divide(BigDecimal.valueOf(marksList.size()), 1, RoundingMode.HALF_UP)
						.stripTrailingZeros();
				classAverages.put(cw.getId(), avg.toPlainString());
			}
		}

		model.addAttribute("course", course);
		model.addAttribute("membership", membership);
		model.addAttribute("isTeacher", true);
		model.addAttribute("activeTab", "grades");
		model.addAttribute("activeCourses", courseService.getActiveCourses(user.getId()));
		model.addAttribute("archivedCourses", courseService.getArchivedCourses(user.getId()));
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(user.getId()));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("students", students);
		model.addAttribute("gradableItems", gradableItems);
		model.addAttribute("submissionGrid", submissionGrid);
		model.addAttribute("classAverages", classAverages);
		model.addAttribute("sortMode", sort);
		return "course_grades";
	}

	@GetMapping("/to-review")
	public String viewToReview(@RequestParam(value = "tab", defaultValue = "toReview") String tab,
			@RequestParam(value = "courseId", required = false) Integer courseId, HttpSession session, Model model,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		List<CourseEntity> activeCourses = courseService.getActiveCourses(user.getId());
		List<CourseEntity> archivedCourses = courseService.getArchivedCourses(user.getId());
		Map<Integer, String> courseRoleMap = courseService.getUserCourseRoleMap(user.getId());

		List<CourseEntity> teachingCourses = activeCourses.stream()
				.filter(c -> "teacher".equals(courseRoleMap.get(c.getId()))).collect(Collectors.toList());

		if (teachingCourses.isEmpty()) {
			redirectAttributes.addFlashAttribute("errorMessage", "Only teachers can access assignment review.");
			return "redirect:/dashboard";
		}

		Set<Integer> teachingCourseIds = teachingCourses.stream().map(CourseEntity::getId).collect(Collectors.toSet());
		Integer selectedCourseId = (courseId != null && teachingCourseIds.contains(courseId)) ? courseId : null;
		List<Integer> targetCourseIds = selectedCourseId != null ? Collections.singletonList(selectedCourseId)
				: new ArrayList<>(teachingCourseIds);

		List<SubmissionEntity> allSubmissions = submissionService.getSubmissionsForCoursesWithFiles(targetCourseIds)
				.stream().filter(s -> s.getStatus() != SubmissionEntity.SubmissionStatus.draft)
				.collect(Collectors.toList());

		List<SubmissionEntity> toReviewSubmissions = allSubmissions.stream()
				.filter(s -> s.getStatus() == SubmissionEntity.SubmissionStatus.submitted
						|| s.getStatus() == SubmissionEntity.SubmissionStatus.late)
				.collect(Collectors.toList());

		List<SubmissionEntity> reviewedSubmissions = allSubmissions.stream()
				.filter(s -> s.getStatus() == SubmissionEntity.SubmissionStatus.graded
						|| s.getStatus() == SubmissionEntity.SubmissionStatus.returned)
				.collect(Collectors.toList());

		String activeTab = "reviewed".equalsIgnoreCase(tab) ? "reviewed" : "toReview";

		model.addAttribute("activeNav", "toReview");
		model.addAttribute("activeTab", activeTab);
		model.addAttribute("activeCourses", activeCourses);
		model.addAttribute("archivedCourses", archivedCourses);
		model.addAttribute("courseRoleMap", courseRoleMap);
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("teachingCourses", teachingCourses);
		model.addAttribute("selectedCourseId", selectedCourseId);
		model.addAttribute("toReviewSubmissions", toReviewSubmissions);
		model.addAttribute("reviewedSubmissions", reviewedSubmissions);
		return "to_review";
	}

	private String extractLastName(String fullName) {
		if (fullName == null || fullName.isBlank()) {
			return "";
		}
		String trimmed = fullName.trim();
		int idx = trimmed.lastIndexOf(' ');
		return idx >= 0 ? trimmed.substring(idx + 1) : trimmed;
	}
}
