package com.spring.controller;

import com.spring.dto.AnnouncementDTO;
import com.spring.dto.CommentDTO;
import com.spring.entity.*;
import com.spring.service.AnnouncementService;
import com.spring.service.ClassworkService;
import com.spring.service.CommentService;
import com.spring.service.CourseService;
import com.spring.service.SubmissionService;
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
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Controller
@RequestMapping("/courses/{courseId}")
public class CourseStreamController {

	@Autowired
	private CourseService courseService;

	@Autowired
	private AnnouncementService announcementService;

	@Autowired
	private ClassworkService classworkService;

	@Autowired
	private CommentService commentService;

	@Autowired
	private SubmissionService submissionService;

	@GetMapping("/stream")
	public String viewStream(@PathVariable("courseId") Integer courseId, HttpSession session, Model model,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		CourseMemberEntity membership = courseService.getActiveMembership(courseId, user.getId());
		if (membership == null) {
			redirectAttributes.addFlashAttribute("errorMessage", "You are not enrolled in this class.");
			return "redirect:/dashboard";
		}

		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		boolean isMutedStudent = !isTeacher && Boolean.TRUE.equals(membership.getIsMuted());
		CourseEntity course = courseService.findById(courseId);
		List<AnnouncementEntity> announcements;
		List<CommentEntity> allComments;
		List<StreamFeedItem> streamFeed;
		List<ClassworkEntity> upcomingClasswork;

		if (isMutedStudent) {
			announcements = Collections.emptyList();
			allComments = Collections.emptyList();
			streamFeed = Collections.emptyList();
			upcomingClasswork = Collections.emptyList();
		} else {
			announcements = announcementService.getVisibleCourseAnnouncements(courseId, user.getId());
			Set<Integer> visibleAnnouncementIds = announcements.stream().map(AnnouncementEntity::getId)
					.collect(Collectors.toSet());
			allComments = commentService.getAllCourseComments(courseId).stream()
					.filter(c -> c.getTargetType() != CommentEntity.TargetType.announcement
							|| (c.getTargetId() != null && visibleAnnouncementIds.contains(c.getTargetId())))
					.collect(Collectors.toList());
			List<ClassworkEntity> allCourseClasswork = classworkService.getCourseClasswork(courseId).stream()
					.filter(cw -> isTeacher || cw.getStatus() == ClassworkEntity.ClassworkStatus.published)
					.collect(Collectors.toList());

			streamFeed = new ArrayList<>();
			for (AnnouncementEntity ann : announcements) {
				streamFeed.add(new StreamFeedItem(ann, null));
			}
			for (ClassworkEntity cw : allCourseClasswork) {
				streamFeed.add(new StreamFeedItem(null, cw));
			}
			streamFeed.sort((a, b) -> {
				LocalDateTime ta = a.getStreamSortAt();
				LocalDateTime tb = b.getStreamSortAt();
				int cmp = (tb != null && ta != null) ? tb.compareTo(ta) : 0;
				if (cmp != 0) {
					return cmp;
				}
				return Integer.compare(b.getSortId(), a.getSortId());
			});

			LocalDateTime now = LocalDateTime.now();
			if (isTeacher) {
				upcomingClasswork = allCourseClasswork.stream()
						.filter(cw -> cw.getDueDate() != null && !cw.getDueDate().isBefore(now))
						.sorted(Comparator.comparing(ClassworkEntity::getDueDate))
						.collect(Collectors.toList());
			} else {
				Map<Integer, SubmissionEntity> submissionMap = new HashMap<>();
				for (SubmissionEntity sub : submissionService.getStudentSubmissionsForCourses(user.getId(),
						Collections.singletonList(courseId))) {
					if (sub.getClasswork() != null) {
						submissionMap.put(sub.getClasswork().getId(), sub);
					}
				}
				upcomingClasswork = allCourseClasswork.stream()
						.filter(cw -> cw.getStatus() == ClassworkEntity.ClassworkStatus.published
								&& cw.getType() == ClassworkEntity.ClassworkType.assignment
								&& cw.getDueDate() != null && !cw.getDueDate().isBefore(now))
						.filter(cw -> {
							SubmissionEntity sub = submissionMap.get(cw.getId());
							return sub == null || sub.getStatus() == SubmissionEntity.SubmissionStatus.draft;
						})
						.sorted(Comparator.comparing(ClassworkEntity::getDueDate))
						.collect(Collectors.toList());
			}
		}

		model.addAttribute("course", course);
		model.addAttribute("membership", membership);
		model.addAttribute("isTeacher", isTeacher);
		model.addAttribute("isMutedStudent", isMutedStudent);
		if (isTeacher) {
			model.addAttribute("courseMembers", courseService.getCourseMembers(courseId));
		}
		model.addAttribute("activeTab", "stream");
		model.addAttribute("activeCourses", courseService.getActiveCourses(user.getId()));
		model.addAttribute("archivedCourses", courseService.getArchivedCourses(user.getId()));
		model.addAttribute("courseRoleMap", courseService.getUserCourseRoleMap(user.getId()));
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("announcements", announcements);
		model.addAttribute("streamFeed", streamFeed);
		model.addAttribute("allComments", allComments);
		model.addAttribute("upcomingClasswork", upcomingClasswork);
		return "course_stream";
	}

	@PostMapping("/regenerate-code")
	public String regenerateCode(@PathVariable("courseId") Integer courseId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			CourseEntity updated = courseService.regenerateCourseCode(courseId, user);
			redirectAttributes.addFlashAttribute("successMessage",
					"New class code generated: " + updated.getCourseCode());
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/toggle-code")
	public String toggleCourseCode(@PathVariable("courseId") Integer courseId, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			CourseEntity updated = courseService.toggleCourseCodeEnabled(courseId, user);
			redirectAttributes.addFlashAttribute("successMessage",
					Boolean.FALSE.equals(updated.getCodeEnabled()) ? "Class code turned off."
							: "Class code turned on: " + updated.getCourseCode());
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/announcements/create")
	public String createAnnouncement(@PathVariable("courseId") Integer courseId, @ModelAttribute AnnouncementDTO dto,
			@RequestParam(value = "attachments", required = false) MultipartFile[] files, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		dto.setCourseId(courseId);
		try {
			announcementService.createAnnouncement(dto, files, user);
			redirectAttributes.addFlashAttribute("successMessage", "Announcement posted.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/announcements/{id}/edit")
	public String editAnnouncement(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			@ModelAttribute AnnouncementDTO dto, HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			announcementService.updateAnnouncement(id, dto, user);
			redirectAttributes.addFlashAttribute("successMessage", "Announcement updated.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/announcements/{id}/delete")
	public String deleteAnnouncement(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			announcementService.deleteAnnouncement(id, user);
			redirectAttributes.addFlashAttribute("successMessage", "Announcement deleted.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/announcements/{id}/move-to-top")
	public String moveAnnouncementToTop(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			announcementService.moveToTop(id, user);
			redirectAttributes.addFlashAttribute("successMessage", "Post moved to top of stream.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/classwork/{id}/move-to-top")
	public String moveClassworkToTop(@PathVariable("courseId") Integer courseId, @PathVariable("id") Integer id,
			HttpSession session, RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			classworkService.moveToTop(id, user);
			redirectAttributes.addFlashAttribute("successMessage", "Post moved to top of stream.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/comments/add")
	public String addComment(@PathVariable("courseId") Integer courseId, @ModelAttribute CommentDTO dto,
			@RequestParam(value = "redirectUrl", required = false) String redirectUrl, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		dto.setCourseId(courseId);
		try {
			commentService.addComment(dto, user);
			redirectAttributes.addFlashAttribute("successMessage", "Comment added.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		if (redirectUrl != null && redirectUrl.startsWith("/courses/" + courseId)) {
			return "redirect:" + redirectUrl;
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	@PostMapping("/comments/{commentId}/delete")
	public String deleteComment(@PathVariable("courseId") Integer courseId,
			@PathVariable("commentId") Integer commentId,
			@RequestParam(value = "redirectUrl", required = false) String redirectUrl, HttpSession session,
			RedirectAttributes redirectAttributes) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		try {
			commentService.deleteComment(commentId, user);
			redirectAttributes.addFlashAttribute("successMessage", "Comment removed.");
		} catch (Exception e) {
			redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
		}
		if (redirectUrl != null && redirectUrl.startsWith("/courses/" + courseId)) {
			return "redirect:" + redirectUrl;
		}
		return "redirect:/courses/" + courseId + "/stream";
	}

	public static class StreamFeedItem {
		private final AnnouncementEntity announcement;
		private final ClassworkEntity classwork;

		public StreamFeedItem(AnnouncementEntity announcement, ClassworkEntity classwork) {
			this.announcement = announcement;
			this.classwork = classwork;
		}

		public boolean isAnnouncementItem() {
			return announcement != null;
		}

		public boolean isClassworkItem() {
			return classwork != null;
		}

		public AnnouncementEntity getAnnouncement() {
			return announcement;
		}

		public ClassworkEntity getClasswork() {
			return classwork;
		}

		public LocalDateTime getStreamSortAt() {
			if (announcement != null) {
				return announcement.getStreamPinnedAt() != null ? announcement.getStreamPinnedAt()
						: announcement.getCreatedAt();
			}
			if (classwork != null) {
				return classwork.getStreamPinnedAt() != null ? classwork.getStreamPinnedAt()
						: classwork.getCreatedAt();
			}
			return null;
		}

		public LocalDateTime getCreatedAt() {
			if (announcement != null) {
				return announcement.getCreatedAt();
			}
			return classwork != null ? classwork.getCreatedAt() : null;
		}

		public int getSortId() {
			if (announcement != null && announcement.getId() != null) {
				return announcement.getId();
			}
			return (classwork != null && classwork.getId() != null) ? classwork.getId() : 0;
		}
	}
}