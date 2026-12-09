package com.spring.controller;

import com.spring.entity.ClassworkEntity;
import com.spring.entity.CourseEntity;
import com.spring.entity.UserEntity;
import com.spring.service.ClassworkService;
import com.spring.service.CourseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpSession;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.TextStyle;
import java.time.temporal.TemporalAdjusters;
import java.util.*;
import java.util.stream.Collectors;

@Controller
public class CalendarController {

	@Autowired
	private CourseService courseService;

	@Autowired
	private ClassworkService classworkService;

	@GetMapping("/calendar")
	public String viewCalendar(@RequestParam(value = "month", required = false) String monthParam,
			@RequestParam(value = "courseId", required = false) Integer courseId, HttpSession session, Model model) {
		UserEntity user = (UserEntity) session.getAttribute("loggedInUser");
		List<CourseEntity> activeCourses = courseService.getActiveCourses(user.getId());
		List<CourseEntity> archivedCourses = courseService.getArchivedCourses(user.getId());
		Map<Integer, String> courseRoleMap = courseService.getUserCourseRoleMap(user.getId());
		Set<Integer> mutedCourseIds = courseService.getMutedCourseIds(user.getId());
		List<CourseEntity> calendarCourses = activeCourses.stream()
				.filter(c -> !mutedCourseIds.contains(c.getId())).collect(Collectors.toList());
		Set<Integer> allowedCourseIds = calendarCourses.stream().map(CourseEntity::getId).collect(Collectors.toSet());
		Integer selectedCourseId = (courseId != null && allowedCourseIds.contains(courseId)) ? courseId : null;

		List<Integer> targetCourseIds;
		if (selectedCourseId != null) {
			targetCourseIds = Collections.singletonList(selectedCourseId);
		} else {
			targetCourseIds = new ArrayList<>(allowedCourseIds);
		}

		List<ClassworkEntity> allItems = classworkService.getClassworkForCourses(targetCourseIds).stream()
				.filter(cw -> "teacher".equals(courseRoleMap.get(cw.getCourse().getId()))
						|| cw.getStatus() == ClassworkEntity.ClassworkStatus.published)
				.collect(Collectors.toList());

		YearMonth currentMonth;
		try {
			currentMonth = (monthParam != null && !monthParam.isBlank()) ? YearMonth.parse(monthParam)
					: YearMonth.now();
		} catch (Exception e) {
			currentMonth = YearMonth.now();
		}

		LocalDate firstOfMonth = currentMonth.atDay(1);
		LocalDate gridStart = firstOfMonth.with(TemporalAdjusters.previousOrSame(DayOfWeek.SUNDAY));
		LocalDate gridEnd = currentMonth.atEndOfMonth().with(TemporalAdjusters.nextOrSame(DayOfWeek.SATURDAY));

		LocalDateTime now = LocalDateTime.now();
		Map<LocalDate, List<ClassworkEntity>> itemsByDate = new HashMap<>();
		List<ClassworkEntity> scheduledItems = new ArrayList<>();
		for (ClassworkEntity cw : allItems) {
			if (cw.getDueDate() != null) {
				itemsByDate.computeIfAbsent(cw.getDueDate().toLocalDate(), k -> new ArrayList<>()).add(cw);
				if (!cw.getDueDate().isBefore(now)) {
					scheduledItems.add(cw);
				}
			}
		}

		LocalDate today = LocalDate.now();
		List<CalendarDay> calendarDays = new ArrayList<>();
		for (LocalDate d = gridStart; !d.isAfter(gridEnd); d = d.plusDays(1)) {
			calendarDays.add(new CalendarDay(d.getDayOfMonth(), d.getMonth() == currentMonth.getMonth(),
					d.equals(today), itemsByDate.getOrDefault(d, Collections.emptyList())));
		}

		String monthLabel = currentMonth.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + " "
				+ currentMonth.getYear();

		model.addAttribute("activeNav", "calendar");
		model.addAttribute("activeCourses", activeCourses);
		model.addAttribute("calendarCourses", calendarCourses);
		model.addAttribute("archivedCourses", archivedCourses);
		model.addAttribute("invitations", courseService.getPendingInvitationsForUser(user.getEmail()));
		model.addAttribute("courseRoleMap", courseRoleMap);
		model.addAttribute("selectedCourseId", selectedCourseId);
		model.addAttribute("currentMonth", currentMonth.toString());
		model.addAttribute("prevMonth", currentMonth.minusMonths(1).toString());
		model.addAttribute("nextMonth", currentMonth.plusMonths(1).toString());
		model.addAttribute("monthLabel", monthLabel);
		model.addAttribute("calendarDays", calendarDays);
		model.addAttribute("scheduledItems", scheduledItems);
		return "calendar";
	}

	public static class CalendarDay {
		private final int dayNumber;
		private final boolean inCurrentMonth;
		private final boolean isToday;
		private final List<ClassworkEntity> items;

		public CalendarDay(int dayNumber, boolean inCurrentMonth, boolean isToday, List<ClassworkEntity> items) {
			this.dayNumber = dayNumber;
			this.inCurrentMonth = inCurrentMonth;
			this.isToday = isToday;
			this.items = items;
		}

		public int getDayNumber() {
			return dayNumber;
		}

		public boolean isInCurrentMonth() {
			return inCurrentMonth;
		}

		public boolean getIsToday() {
			return isToday;
		}

		public List<ClassworkEntity> getItems() {
			return items;
		}
	}
}