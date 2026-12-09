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
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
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
		if (!isTeacher && Boolean.TRUE.equals(membership.getIsMuted())) {
			redirectAttributes.addFlashAttribute("errorMessage",
					"You have been muted by your teacher and cannot view course activities or perform actions in this class.");
			return "redirect:/courses/" + courseId + "/stream";
		}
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
		List<CommentEntity> cwComments = commentService.getAllCourseComments(courseId).stream()
				.filter(c -> c.getTargetType() == CommentEntity.TargetType.classwork && c.getTargetId() != null)
				.collect(Collectors.toList());
		Map<Integer, List<CommentEntity>> cwCommentsMap = new HashMap<>();
		for (CommentEntity cmt : cwComments) {
			cwCommentsMap.computeIfAbsent(cmt.getTargetId(), k -> new ArrayList<>()).add(cmt);
		}
		model.addAttribute("cwCommentsMap", cwCommentsMap);
		if (isTeacher) {
			List<ClassworkEntity> reusableClasswork = classworkService.getReusableClassworkForTeacher(courseId,
					user.getId());
			List<ClassworkEntity> reusableAttachItems = classworkService
					.getReusableAttachmentsAndLessonsForTeacher(user.getId());
			model.addAttribute("reusableClasswork", reusableClasswork);
			model.addAttribute("reusableAttachItems", reusableAttachItems);
			model.addAttribute("reusableCourseGroups",
					buildReusableCourseGroups(courseId, user.getId(), reusableAttachItems));

			int totalStudents = (int) courseService.getCourseMembers(courseId).stream()
					.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.student)
					.count();
			List<SubmissionEntity> courseSubs = submissionService
					.getSubmissionsForCoursesWithFiles(Collections.singletonList(courseId));
			Map<Integer, int[]> cwCounts = new HashMap<>();
			for (SubmissionEntity sub : courseSubs) {
				if (sub.getClasswork() == null || sub.getStatus() == SubmissionEntity.SubmissionStatus.draft) {
					continue;
				}
				int[] arr = cwCounts.computeIfAbsent(sub.getClasswork().getId(), k -> new int[2]);
				arr[1]++; // total submitted (ungraded + graded)
				if (sub.getStatus() == SubmissionEntity.SubmissionStatus.submitted
						|| sub.getStatus() == SubmissionEntity.SubmissionStatus.late) {
					arr[0]++; // to review
				}
			}
			Map<Integer, ClassworkStats> cwStatsMap = new HashMap<>();
			for (ClassworkEntity cw : classworkList) {
				int[] arr = cwCounts.getOrDefault(cw.getId(), new int[2]);
				int toReview = arr[0];
				int assigned = Math.max(0, totalStudents - arr[1]);
				cwStatsMap.put(cw.getId(), new ClassworkStats(toReview, assigned));
			}
			model.addAttribute("cwStatsMap", cwStatsMap);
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
		if (!isTeacher && Boolean.TRUE.equals(membership.getIsMuted())) {
			redirectAttributes.addFlashAttribute("errorMessage",
					"You have been muted by your teacher and cannot view course activities or perform actions in this class.");
			return "redirect:/courses/" + courseId + "/stream";
		}
		ClassworkEntity cw = classworkService.findById(id);
		if (cw == null || !cw.getCourse().getId().equals(courseId)
				|| (!isTeacher && cw.getStatus() != ClassworkEntity.ClassworkStatus.published)) {
			redirectAttributes.addFlashAttribute("errorMessage", "Classwork not found.");
			return "redirect:/courses/" + courseId + "/classwork";
		}
		if (cw.getCourse().getClassStatus() == CourseEntity.ClassStatus.archived
				&& cw.getType() == ClassworkEntity.ClassworkType.material) {
			redirectAttributes.addFlashAttribute("errorMessage",
					"This class is archived. Material interaction is disabled until restored.");
			if ("stream".equalsIgnoreCase(from)) {
				return "redirect:/courses/" + courseId + "/stream";
			}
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
			Map<Integer, List<SubmissionHistoryEntity>> submissionHistoryMap = submissionService
					.getSubmissionHistoryMapForClasswork(id);
			Map<Integer, Boolean> historyLateMap = new HashMap<>();
			LocalDateTime deadline = cw.getDueDate();
			for (List<SubmissionHistoryEntity> histList : submissionHistoryMap.values()) {
				for (SubmissionHistoryEntity h : histList) {
					boolean entryLate = deadline != null && h.getActionAt() != null
							&& h.getActionAt().isAfter(deadline);
					historyLateMap.put(h.getId(), entryLate);
				}
			}
			Map<Integer, Boolean> origLateMap = new HashMap<>();
			Map<Integer, Boolean> resubLateMap = new HashMap<>();
			for (SubmissionEntity sub : submissions) {
				LocalDateTime origAt = sub.getFirstSubmittedAt() != null ? sub.getFirstSubmittedAt()
						: sub.getSubmittedAt();
				origLateMap.put(sub.getId(), deadline != null && origAt != null && origAt.isAfter(deadline));
				resubLateMap.put(sub.getId(), deadline != null && sub.getSubmittedAt() != null
						&& sub.getSubmittedAt().isAfter(deadline));
			}
			model.addAttribute("submissions", submissions);
			model.addAttribute("courseStudents", courseStudents);
			model.addAttribute("submissionByStudentId", submissionByStudentId);
			model.addAttribute("submissionHistoryMap", submissionHistoryMap);
			model.addAttribute("historyLateMap", historyLateMap);
			model.addAttribute("origLateMap", origLateMap);
			model.addAttribute("resubLateMap", resubLateMap);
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
			@RequestParam(value = "redirectUrl", required = false) String redirectUrl, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			classworkService.deleteClasswork(id, user);
			redirectAttributes.addFlashAttribute("successMessage", "Classwork deleted.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		if (redirectUrl != null && redirectUrl.startsWith("/courses/" + courseId)) {
			return "redirect:" + redirectUrl;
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

	private List<CourseReuseGroup> buildReusableCourseGroups(Integer currentCourseId, Integer teacherId,
			List<ClassworkEntity> attachItems) {
		Map<Integer, String> roleMap = courseService.getUserCourseRoleMap(teacherId);
		List<CourseEntity> orderedCourses = new ArrayList<>();
		for (CourseEntity c : courseService.getActiveCourses(teacherId)) {
			if ("teacher".equals(roleMap.get(c.getId())) && !c.getId().equals(currentCourseId)) {
				orderedCourses.add(c);
			}
		}
		for (CourseEntity c : courseService.getArchivedCourses(teacherId)) {
			if ("teacher".equals(roleMap.get(c.getId())) && !c.getId().equals(currentCourseId)) {
				orderedCourses.add(c);
			}
		}
		for (CourseEntity c : courseService.getActiveCourses(teacherId)) {
			if ("teacher".equals(roleMap.get(c.getId())) && c.getId().equals(currentCourseId)) {
				orderedCourses.add(c);
			}
		}

		Map<Integer, List<ClassworkEntity>> itemsByCourse = new LinkedHashMap<>();
		for (ClassworkEntity cw : attachItems) {
			if (cw.getCourse() != null && cw.getCourse().getId() != null) {
				itemsByCourse.computeIfAbsent(cw.getCourse().getId(), k -> new ArrayList<>()).add(cw);
			}
		}

		List<CourseReuseGroup> groups = new ArrayList<>();
		for (CourseEntity c : orderedCourses) {
			List<ClassworkEntity> posts = itemsByCourse.getOrDefault(c.getId(), Collections.emptyList());
			int totalFiles = 0;
			int totalLessons = 0;
			for (ClassworkEntity cw : posts) {
				if (cw.getFiles() != null) {
					totalFiles += cw.getFiles().size();
				}
				if (cw.getType() == ClassworkEntity.ClassworkType.material) {
					totalLessons++;
				}
			}
			groups.add(new CourseReuseGroup(c, posts, totalFiles, totalLessons, c.getId().equals(currentCourseId)));
		}
		return groups;
	}

	public static class CourseReuseGroup {
		private final CourseEntity course;
		private final List<ClassworkEntity> items;
		private final int fileCount;
		private final int lessonCount;
		private final boolean currentCourse;

		public CourseReuseGroup(CourseEntity course, List<ClassworkEntity> items, int fileCount, int lessonCount,
				boolean currentCourse) {
			this.course = course;
			this.items = items;
			this.fileCount = fileCount;
			this.lessonCount = lessonCount;
			this.currentCourse = currentCourse;
		}

		public CourseEntity getCourse() {
			return course;
		}

		public List<ClassworkEntity> getItems() {
			return items;
		}

		public int getFileCount() {
			return fileCount;
		}

		public int getLessonCount() {
			return lessonCount;
		}

		public boolean isCurrentCourse() {
			return currentCourse;
		}
	}

	public static class ClassworkStats {
		private final int toReview;
		private final int assigned;

		public ClassworkStats(int toReview, int assigned) {
			this.toReview = toReview;
			this.assigned = assigned;
		}

		public int getToReview() {
			return toReview;
		}

		public int getAssigned() {
			return assigned;
		}
	}
}