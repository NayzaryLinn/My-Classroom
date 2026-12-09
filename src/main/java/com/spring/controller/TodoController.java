package com.spring.controller;

import com.spring.entity.ClassworkEntity;
import com.spring.entity.CourseEntity;
import com.spring.entity.SubmissionEntity;
import com.spring.entity.UserEntity;
import com.spring.service.ClassworkService;
import com.spring.service.CourseService;
import com.spring.service.SubmissionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpSession;
import java.time.DayOfWeek;
import java.time.LocalDateTime;
import java.time.temporal.TemporalAdjusters;
import java.util.*;
import java.util.stream.Collectors;

@Controller
public class TodoController {

	@Autowired
	private CourseService courseService;

	@Autowired
	private ClassworkService classworkService;

	@Autowired
	private SubmissionService submissionService;

	@GetMapping("/todo")
	public String viewTodo(@RequestParam(value = "tab", required = false) String tab,
			@RequestParam(value = "courseId", required = false) Integer courseId,
			@RequestParam(value = "assignmentId", required = false) Integer assignmentId, HttpSession session,
			Model model) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		List<CourseEntity> activeCourses = courseService.getActiveCourses(user.getId());
		List<CourseEntity> archivedCourses = courseService.getArchivedCourses(user.getId());
		Map<Integer, String> courseRoleMap = courseService.getUserCourseRoleMap(user.getId());
		Set<Integer> mutedCourseIds = courseService.getMutedCourseIds(user.getId());

		List<CourseEntity> enrolledCourses = activeCourses.stream()
				.filter(c -> "student".equals(courseRoleMap.get(c.getId())) && !mutedCourseIds.contains(c.getId()))
				.collect(Collectors.toList());

		Set<Integer> enrolledCourseIds = enrolledCourses.stream().map(CourseEntity::getId).collect(Collectors.toSet());
		Integer selectedCourseId = (courseId != null && enrolledCourseIds.contains(courseId)) ? courseId : null;

		List<Integer> targetCourseIds = selectedCourseId != null ? Collections.singletonList(selectedCourseId)
				: new ArrayList<>(enrolledCourseIds);

		List<ClassworkEntity> allAssignments = classworkService.getClassworkWithFilesForCourses(targetCourseIds)
				.stream()
				.filter(cw -> cw.getStatus() == ClassworkEntity.ClassworkStatus.published
						&& cw.getType() == ClassworkEntity.ClassworkType.assignment)
				.collect(Collectors.toList());

		Map<Integer, SubmissionEntity> submissionMap = new HashMap<>();
		for (SubmissionEntity sub : submissionService.getStudentSubmissionsForCourses(user.getId(), targetCourseIds)) {
			if (sub.getClasswork() != null) {
				submissionMap.put(sub.getClasswork().getId(), sub);
			}
		}

		LocalDateTime now = LocalDateTime.now();
		LocalDateTime endOfThisWeek = now.toLocalDate().with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY))
				.atTime(23, 59, 59);
		LocalDateTime endOfNextWeek = endOfThisWeek.plusDays(7);

		List<TodoItem> assignedItems = new ArrayList<>();
		List<TodoItem> missingItems = new ArrayList<>();
		List<TodoItem> doneItems = new ArrayList<>();

		List<TodoItem> noDueDateItems = new ArrayList<>();
		List<TodoItem> thisWeekItems = new ArrayList<>();
		List<TodoItem> nextWeekItems = new ArrayList<>();
		List<TodoItem> laterItems = new ArrayList<>();

		TodoItem selectedTodo = null;

		for (ClassworkEntity cw : allAssignments) {
			SubmissionEntity sub = submissionMap.get(cw.getId());
			boolean isSubmitted = sub != null && sub.getStatus() != SubmissionEntity.SubmissionStatus.draft;
			boolean isOverdue = !isSubmitted && cw.getDueDate() != null && cw.getDueDate().isBefore(now);

			String category;
			if (isSubmitted) {
				category = "done";
			} else if (isOverdue) {
				category = "missing";
			} else {
				category = "assigned";
			}

			boolean locked = cw.getDueDate() != null && now.isAfter(cw.getDueDate()) && !cw.isLateSubmissionAllowed();
			TodoItem item = new TodoItem(cw, sub, category, locked);
			if (assignmentId != null && cw.getId().equals(assignmentId)) {
				selectedTodo = item;
			}

			if ("done".equals(category)) {
				doneItems.add(item);
			} else if ("missing".equals(category)) {
				missingItems.add(item);
			} else {
				assignedItems.add(item);
				if (cw.getDueDate() == null) {
					noDueDateItems.add(item);
				} else if (!cw.getDueDate().isAfter(endOfThisWeek)) {
					thisWeekItems.add(item);
				} else if (!cw.getDueDate().isAfter(endOfNextWeek)) {
					nextWeekItems.add(item);
				} else {
					laterItems.add(item);
				}
			}
		}

		Comparator<TodoItem> dueAsc = Comparator.comparing(item -> item.getClasswork().getDueDate());
		thisWeekItems.sort(dueAsc);
		nextWeekItems.sort(dueAsc);
		laterItems.sort(dueAsc);
		missingItems.sort(Comparator.comparing((TodoItem item) -> item.getClasswork().getDueDate()).reversed());
		doneItems.sort((a, b) -> {
			LocalDateTime da = a.getSubmission() != null && a.getSubmission().getSubmittedAt() != null
					? a.getSubmission().getSubmittedAt()
					: a.getClasswork().getCreatedAt();
			LocalDateTime db = b.getSubmission() != null && b.getSubmission().getSubmittedAt() != null
					? b.getSubmission().getSubmittedAt()
					: b.getClasswork().getCreatedAt();
			return db.compareTo(da);
		});

		String activeTab = (tab != null && (tab.equals("assigned") || tab.equals("missing") || tab.equals("done")))
				? tab
				: (selectedTodo != null ? selectedTodo.getCategory() : "assigned");

		model.addAttribute("activeNav", "todo");
		model.addAttribute("activeTab", activeTab);
		model.addAttribute("activeCourses", activeCourses);
		model.addAttribute("archivedCourses", archivedCourses);
		model.addAttribute("courseRoleMap", courseRoleMap);
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("enrolledCourses", enrolledCourses);
		model.addAttribute("selectedCourseId", selectedCourseId);
		model.addAttribute("assignedItems", assignedItems);
		model.addAttribute("missingItems", missingItems);
		model.addAttribute("doneItems", doneItems);
		model.addAttribute("noDueDateItems", noDueDateItems);
		model.addAttribute("thisWeekItems", thisWeekItems);
		model.addAttribute("nextWeekItems", nextWeekItems);
		model.addAttribute("laterItems", laterItems);
		model.addAttribute("selectedTodo", selectedTodo);
		return "todo";
	}

	public static class TodoItem {
		private final ClassworkEntity classwork;
		private final SubmissionEntity submission;
		private final String category;
		private final boolean locked;

		public TodoItem(ClassworkEntity classwork, SubmissionEntity submission, String category, boolean locked) {
			this.classwork = classwork;
			this.submission = submission;
			this.category = category;
			this.locked = locked;
		}

		public ClassworkEntity getClasswork() {
			return classwork;
		}

		public SubmissionEntity getSubmission() {
			return submission;
		}

		public String getCategory() {
			return category;
		}

		public boolean isLocked() {
			return locked;
		}
	}
}
