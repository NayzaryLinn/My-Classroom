<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Calendar - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261208_7">
</head>
<body>
	<jsp:include page="fragments/navbar.jsp" />

	<div class="app-shell">
		<jsp:include page="fragments/sidebar.jsp" />

		<main class="dashboard-main">
			<div class="toolbar">
				<div class="btn-group">
					<a
						href="${pageContext.request.contextPath}/calendar?month=${prevMonth}${not empty selectedCourseId ? '&courseId='.concat(selectedCourseId) : ''}"
						class="btn btn-sm btn-outline">&larr; Prev</a>
					<h2 class="calendar-month-title">
						<c:out value="${monthLabel}" />
					</h2>
					<a
						href="${pageContext.request.contextPath}/calendar?month=${nextMonth}${not empty selectedCourseId ? '&courseId='.concat(selectedCourseId) : ''}"
						class="btn btn-sm btn-outline">Next &rarr;</a> <a
						href="${pageContext.request.contextPath}/calendar${not empty selectedCourseId ? '?courseId='.concat(selectedCourseId) : ''}"
						class="btn btn-sm btn-ghost">Today</a>
				</div>

				<form action="${pageContext.request.contextPath}/calendar"
					method="get" class="btn-group">
					<input type="hidden" name="month" value="${currentMonth}">
					<select name="courseId" onchange="this.form.submit()"
						aria-label="Filter calendar by class" class="calendar-course-select">
						<option value="">All Classes</option>
						<c:forEach var="c" items="${calendarCourses}">
							<option value="${c.id}"
								${selectedCourseId == c.id ? 'selected' : ''}>
								<c:out value="${c.courseName}" />
							</option>
						</c:forEach>
					</select>
				</form>
			</div>

			<div class="calendar-layout">
				<!-- Monthly Calendar Grid -->
				<div class="card calendar-grid-card">
					<div class="calendar-weekdays">
						<div>Sun</div>
						<div>Mon</div>
						<div>Tue</div>
						<div>Wed</div>
						<div>Thu</div>
						<div>Fri</div>
						<div>Sat</div>
					</div>
					<div class="calendar-days">
						<c:forEach var="day" items="${calendarDays}">
							<div
								class="calendar-cell ${day.inCurrentMonth ? '' : 'other-month'} ${day.isToday ? 'today' : ''}">
								<div class="calendar-day-num">${day.dayNumber}</div>
								<div class="calendar-events">
									<c:forEach var="cw" items="${day.items}">
										<a
											href="${pageContext.request.contextPath}/courses/${cw.course.id}/classwork/${cw.id}?from=calendar"
											class="calendar-event-pill event-${cw.type}"
											title="${cw.course.courseName}: ${cw.title}"> <c:out
												value="${cw.title}" />
										</a>
									</c:forEach>
								</div>
							</div>
						</c:forEach>
					</div>
				</div>

				<!-- Scheduled Deadlines List -->
				<div class="card">
					<h3>Scheduled Work</h3>
					<p class="muted small mb-16">Click any item to view, submit, or
						grade.</p>
					<c:choose>
						<c:when test="${empty scheduledItems}">
							<p class="muted small">No upcoming scheduled work.</p>
						</c:when>
						<c:otherwise>
							<ul class="clean-list calendar-agenda-list ${scheduledItems.size() > 5 ? 'calendar-agenda-scrollable' : ''}">
								<c:forEach var="cw" items="${scheduledItems}">
									<li class="calendar-agenda-item">
										<div class="form-row-between">
											<span class="badge">${cw.type}</span> <span
												class="muted xsmall calendar-agenda-course"><c:out
													value="${cw.course.courseName}" /></span>
										</div> <a
										href="${pageContext.request.contextPath}/courses/${cw.course.id}/classwork/${cw.id}?from=calendar"
										class="fw-bold calendar-agenda-link">
											<c:out value="${cw.title}" />
									</a>
										<div class="muted xsmall">Due: <span class="js-dt">${cw.dueDate}</span></div>
									</li>
								</c:forEach>
							</ul>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>