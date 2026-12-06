package com.spring.controller;

import com.spring.dto.ClassworkDTO;
import com.spring.dto.SubmissionDTO;
import com.spring.entity.*;
import com.spring.mapper.EntityMapper;
import com.spring.service.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Controller
@RequestMapping("/courses/{courseId}")
public class ClassworkController {

	@Autowired
	private CourseService courseService;

	@Autowired
	private ClassworkService classworkService;

	@Autowired
	private SubmissionService submissionService;

	@Autowired
	private CommentService commentService;

	@Autowired
	private EntityMapper entityMapper;

	@GetMapping("/classwork")
	public String viewClasswork(@PathVariable("courseId") Integer courseId,
			@RequestParam(value = "topicId", required = false) Integer topicId, HttpSession session, Model model,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		CourseMemberEntity membership = courseService.getActiveMembership(courseId, user.getId());
		if (membership == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "You are not enrolled in this class.");
			return "redirect:/dashboard";
		}

		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		CourseEntity course = courseService.findById(courseId);
		List<ClassworkTopicEntity> topics = classworkService.getCourseTopics(courseId);
		List<ClassworkEntity> classworkList = classworkService.getCourseClasswork(courseId).stream()
				.filter(cw -> isTeacher || cw.getStatus() == ClassworkEntity.ClassworkStatus.published)
				.collect(Collectors.toList());

		model.addAttribute("course", course);
		model.addAttribute("membership", membership);
		model.addAttribute("isTeacher", isTeacher);
		model.addAttribute("activeTab", "classwork");
		model.addAttribute("activeCourses", courseService.getActiveCourses(user.getId()));
		model.addAttribute("archivedCourses", courseService.getArchivedCourses(user.getId()));
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(user.getId()));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("topics", topics);
		model.addAttribute("classworkList", classworkList);
		model.addAttribute("selectedTopicId", topicId);
		if (isTeacher) {
			List<ClassworkEntity> reusableClasswork = classworkService.getReusableClassworkForTeacher(courseId,
					user.getId());
			model.addAttribute("reusableClasswork", reusableClasswork);
		}
		return "course_classwork";
	}

	@PostMapping("/topics/create")
	public String createTopic(@PathVariable("courseId") Integer courseId, @RequestParam("name") String name,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			classworkService.createTopic(courseId, name, user);
			redirectAttributes.addFlashAttribute("successMessage", "Topic created.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork";
	}

	@PostMapping("/topics/{topicId}/delete")
	public String deleteTopic(@PathVariable("courseId") Integer courseId, @PathVariable("topicId") Integer topicId,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			classworkService.deleteTopic(courseId, topicId, user);
			redirectAttributes.addFlashAttribute("successMessage", "Topic removed.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork";
	}

	@PostMapping("/classwork/create")
	public String createClasswork(@PathVariable("courseId") Integer courseId, @ModelAttribute ClassworkDTO dto,
			@RequestParam(value = "attachments", required = false) MultipartFile[] files, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		dto.setCourseId(courseId);
		try {
			classworkService.createClasswork(dto, files, user);
			redirectAttributes.addFlashAttribute("successMessage", "Classwork created!");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork";
	}

	@PostMapping("/classwork/reuse")
	public String reuseClasswork(@PathVariable("courseId") Integer courseId,
			@RequestParam("sourceClassworkId") Integer sourceClassworkId,
			@RequestParam(value = "targetTopicId", required = false) Integer targetTopicId,
			@RequestParam(value = "reusedFileIds", required = false) List<Integer> reusedFileIds,
			@RequestParam(value = "attachments", required = false) MultipartFile[] files, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			classworkService.reuseClasswork(courseId, sourceClassworkId, targetTopicId, reusedFileIds, files, user);
			redirectAttributes.addFlashAttribute("successMessage", "Classwork reused and posted!");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork";
	}

	@GetMapping("/classwork/{id}")
	public String viewClassworkDetail(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			@RequestParam(value = "view", defaultValue = "instructions") String view,
			@RequestParam(value = "status", defaultValue = "all") String statusFilter,
			@RequestParam(value = "from", required = false) String from,
			@RequestParam(value = "topicId", required = false) Integer topicId, HttpSession session,
			Model model, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		CourseMemberEntity membership = courseService.getActiveMembership(courseId, user.getId());
		if (membership == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "Access denied.");
			return "redirect:/dashboard";
		}

		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		ClassworkEntity cw = classworkService.findById(id);
		if (cw == null || !cw.getCourse().getId().equals(courseId)
				|| (!isTeacher && cw.getStatus() != ClassworkEntity.ClassworkStatus.published)) {
			redirectAttributes.addFlashAttribute("errorMessage", "Classwork not found.");
			return "redirect:/courses/" + courseId + "/classwork";
		}

		model.addAttribute("course", cw.getCourse());
		model.addAttribute("membership", membership);
		model.addAttribute("isTeacher", isTeacher);
		model.addAttribute("activeTab", "classwork");
		model.addAttribute("activeCourses", courseService.getActiveCourses(user.getId()));
		model.addAttribute("archivedCourses", courseService.getArchivedCourses(user.getId()));
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(user.getId()));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("cw", cw);
		model.addAttribute("cwDTO", entityMapper.toClassworkDTO(cw));
		model.addAttribute("topics", classworkService.getCourseTopics(courseId));
		model.addAttribute("comments",
				commentService.getCommentsForTarget(courseId, CommentEntity.TargetType.classwork, id));

		LocalDateTime now = LocalDateTime.now();
		boolean isPastDue = cw.getDueDate() != null && now.isAfter(cw.getDueDate());
		boolean isLocked = isPastDue && !cw.isLateSubmissionAllowed();
		model.addAttribute("isPastDue", isPastDue);
		model.addAttribute("isLocked", isLocked);

		String backUrl;
		if ("grades".equalsIgnoreCase(from) && isTeacher) {
			backUrl = "/courses/" + courseId + "/grades";
		} else if ("todo".equalsIgnoreCase(from)) {
			backUrl = "/todo";
		} else if ("stream".equalsIgnoreCase(from)) {
			backUrl = "/courses/" + courseId + "/stream";
		} else if ("calendar".equalsIgnoreCase(from)) {
			backUrl = "/calendar";
		} else if (topicId != null) {
			backUrl = "/courses/" + courseId + "/classwork?topicId=" + topicId;
		} else {
			backUrl = "/courses/" + courseId + "/classwork";
		}
		model.addAttribute("backUrl", backUrl);
		model.addAttribute("fromSource", from);

		if (isTeacher) {
			List<SubmissionEntity> allClassworkSubs = submissionService.getClassworkSubmissions(id);
			List<SubmissionEntity> submissions = allClassworkSubs.stream()
					.filter(sub -> sub.getStatus() != SubmissionEntity.SubmissionStatus.draft)
					.collect(Collectors.toList());
			List<CourseMemberEntity> courseStudents = courseService.getCourseMembers(courseId).stream()
					.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.student)
					.collect(Collectors.toList());
			Map<Integer, SubmissionEntity> submissionByStudentId = new HashMap<>();
			for (SubmissionEntity sub : allClassworkSubs) {
				if (sub.getStudent() != null) {
					submissionByStudentId.put(sub.getStudent().getId(), sub);
				}
			}
			int toReviewCount = 0;
			int gradedCount = 0;
			int lateCount = 0;
			for (SubmissionEntity sub : submissions) {
				if (sub.getStatus() == SubmissionEntity.SubmissionStatus.late
						|| Boolean.TRUE.equals(sub.getIsLate())) {
					lateCount++;
				}
				if (sub.getStatus() == SubmissionEntity.SubmissionStatus.submitted
						|| sub.getStatus() == SubmissionEntity.SubmissionStatus.late) {
					toReviewCount++;
				} else if (sub.getStatus() == SubmissionEntity.SubmissionStatus.graded
						|| sub.getStatus() == SubmissionEntity.SubmissionStatus.returned) {
					gradedCount++;
				}
			}
			int assignedCount = Math.max(0, courseStudents.size() - (toReviewCount + gradedCount));
			model.addAttribute("submissions", submissions);
			model.addAttribute("courseStudents", courseStudents);
			model.addAttribute("submissionByStudentId", submissionByStudentId);
			model.addAttribute("submissionHistoryMap", submissionService.getSubmissionHistoryMapForClasswork(id));
			model.addAttribute("toReviewCount", toReviewCount);
			model.addAttribute("gradedCount", gradedCount);
			model.addAttribute("assignedCount", assignedCount);
			model.addAttribute("lateCount", lateCount);
			String resolvedView = (cw.getType() != ClassworkEntity.ClassworkType.material && "work".equalsIgnoreCase(view))
					? "work"
					: "instructions";
			model.addAttribute("viewMode", resolvedView);
			model.addAttribute("statusFilter", statusFilter);
		} else {
			model.addAttribute("mySubmission", submissionService.getStudentSubmission(id, user.getId()));
		}

		return "classwork_detail";
	}

	@PostMapping("/classwork/{id}/edit")
	public String editClasswork(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			@ModelAttribute ClassworkDTO dto,
			@RequestParam(value = "attachments", required = false) MultipartFile[] files, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		dto.setCourseId(courseId);
		try {
			classworkService.updateClasswork(id, dto, files, user);
			redirectAttributes.addFlashAttribute("successMessage", "Classwork updated.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork/" + id;
	}

	@PostMapping("/classwork/{id}/delete")
	public String deleteClasswork(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			classworkService.deleteClasswork(id, user);
			redirectAttributes.addFlashAttribute("successMessage", "Classwork deleted.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork";
	}

	@PostMapping("/classwork/{id}/submit")
	public String submitStudentWork(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			@ModelAttribute SubmissionDTO dto,
			@RequestParam(value = "attachments", required = false) MultipartFile[] files, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			SubmissionEntity saved = submissionService.submitWork(id, dto, files, user);
			if ("edit".equalsIgnoreCase(dto.getSubmitAction())) {
				redirectAttributes.addFlashAttribute("successMessage",
						"Edits saved and recorded in submission history.");
			} else if (saved.getStatus() == SubmissionEntity.SubmissionStatus.late) {
				redirectAttributes.addFlashAttribute("successMessage",
						"Assignment submitted (marked as Late).");
			} else {
				redirectAttributes.addFlashAttribute("successMessage", "Work submitted successfully!");
			}
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork/" + id;
	}

	@PostMapping("/classwork/{id}/unsubmit")
	public String unsubmitStudentWork(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			submissionService.unsubmitWork(id, user);
			redirectAttributes.addFlashAttribute("successMessage",
					"Assignment unsubmitted. You can now edit and resubmit your work.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/classwork/" + id;
	}

	@PostMapping("/classwork/{id}/grade/{submissionId}")
	public String gradeStudentSubmission(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			@PathVariable("submissionId") Integer submissionId, @ModelAttribute SubmissionDTO dto,
			@RequestParam(value = "redirectUrl", required = false) String redirectUrl, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			submissionService.gradeSubmission(submissionId, dto, user);
			redirectAttributes.addFlashAttribute("successMessage", "Grade saved and returned.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		if (redirectUrl != null && redirectUrl.startsWith("/courses/" + courseId)) {
			return "redirect:" + redirectUrl;
		}
		return "redirect:/courses/" + courseId + "/classwork/" + id + "?view=work";
	}
}