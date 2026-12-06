<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>To review - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
	<jsp:include page="fragments/navbar.jsp" />

	<div class="app-shell">
		<jsp:include page="fragments/sidebar.jsp" />

		<main class="dashboard-main">
			<div class="container narrow" style="margin-top: 0;">
				<c:if test="${not empty successMessage}">
					<div class="alert alert-success">
						<c:out value="${successMessage}" />
					</div>
				</c:if>
				<c:if test="${not empty errorMessage}">
					<div class="alert alert-error">
						<c:out value="${errorMessage}" />
					</div>
				</c:if>

				<!-- Tabs: To review | Reviewed -->
				<div class="todo-tabs-bar mb-20">
					<a
						href="${pageContext.request.contextPath}/to-review?tab=toReview<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>"
						class="todo-tab ${activeTab == 'toReview' ? 'active' : ''}">
						To review <span class="todo-tab-count">${toReviewSubmissions.size()}</span>
					</a> <a
						href="${pageContext.request.contextPath}/to-review?tab=reviewed<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>"
						class="todo-tab ${activeTab == 'reviewed' ? 'active' : ''}">
						Reviewed <span class="todo-tab-count">${reviewedSubmissions.size()}</span>
					</a>
				</div>

				<!-- Course Filter -->
				<form action="${pageContext.request.contextPath}/to-review"
					method="get" class="todo-filter-bar mb-20">
					<input type="hidden" name="tab" value="${activeTab}"> <select
						name="courseId" class="todo-course-select"
						onchange="this.form.submit()" aria-label="Filter by class">
						<option value="">All teaching classes</option>
						<c:forEach var="tc" items="${teachingCourses}">
							<option value="${tc.id}"
								${selectedCourseId == tc.id ? 'selected' : ''}>
								<c:out value="${tc.courseName}" />
								<c:if test="${not empty tc.section}"> (<c:out
										value="${tc.section}" />)</c:if>
							</option>
						</c:forEach>
					</select>
				</form>

				<c:set var="displaySubmissions"
					value="${activeTab == 'reviewed' ? reviewedSubmissions : toReviewSubmissions}" />

				<c:choose>
					<c:when test="${empty displaySubmissions}">
						<div class="empty-state">
							<h3>
								${activeTab == 'reviewed' ? 'No graded submissions yet' : 'All caught up!'}
							</h3>
							<p class="muted">
								${activeTab == 'reviewed' ? 'Graded and returned student submissions will appear here.' : 'No pending student submissions waiting for review.'}
							</p>
						</div>
					</c:when>
					<c:otherwise>
						<div class="form-stack">
							<c:forEach var="sub" items="${displaySubmissions}">
								<div class="card">
									<div class="form-row-between">
										<div class="post-author">
											<c:choose>
												<c:when test="${not empty sub.student.profileImage}">
													<img
														src="${pageContext.request.contextPath}${sub.student.profileImage}"
														alt="${sub.student.fullName}" class="avatar-img">
												</c:when>
												<c:otherwise>
													<span class="avatar-circle">${sub.student.fullName.substring(0,1).toUpperCase()}</span>
												</c:otherwise>
											</c:choose>
											<div>
												<strong><c:out value="${sub.student.fullName}" /></strong>
												<div class="muted xsmall">
													<c:out value="${sub.classwork.course.courseName}" />
													• <a
														href="${pageContext.request.contextPath}/courses/${sub.classwork.course.id}/classwork/${sub.classwork.id}?view=work">
														<c:out value="${sub.classwork.title}" />
													</a> • Submitted <span class="js-dt">${sub.submittedAt}</span>
												</div>
											</div>
										</div>
										<span
											class="badge ${sub.status == 'late' ? 'badge-danger' : ''}">${sub.status}</span>
									</div>

									<c:if test="${not empty sub.comment}">
										<p class="small mt-12 pre-wrap"><c:out value="${sub.comment}" /></p>
									</c:if>

									<c:if test="${not empty sub.files}">
										<div class="attachment-list mt-12">
											<c:forEach var="sf" items="${sub.files}">
												<a href="${pageContext.request.contextPath}${sf.fileUrl}"
													target="_blank" class="attachment-chip"> &#128196; <c:out
														value="${sf.fileName}" />
												</a>
											</c:forEach>
										</div>
									</c:if>

									<form
										action="${pageContext.request.contextPath}/courses/${sub.classwork.course.id}/classwork/${sub.classwork.id}/grade/${sub.id}"
										method="post" class="form-stack mt-16">
										<input type="hidden" name="redirectUrl"
											value="/to-review?tab=${activeTab}<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>">
										<div class="form-row-2">
											<input type="number" step="0.01" min="0" name="marks"
												value="${sub.marks}"
												placeholder="Marks<c:if test='${not empty sub.classwork.totalMarks}'> / ${sub.classwork.totalMarks}</c:if>"
												required> <select name="status">
												<option value="graded"
													${sub.status == 'graded' ? 'selected' : ''}>Graded</option>
												<option value="returned"
													${sub.status == 'returned' ? 'selected' : ''}>Returned</option>
											</select>
										</div>
										<input type="text" name="feedback"
											value="<c:out value='${sub.feedback}'/>"
											placeholder="Feedback to student...">
										<div class="modal-actions">
											<a
												href="${pageContext.request.contextPath}/courses/${sub.classwork.course.id}/classwork/${sub.classwork.id}?view=work"
												class="btn btn-sm btn-ghost">Open Assignment</a>
											<button type="submit" class="btn btn-sm btn-primary">Save
												Grade</button>
										</div>
									</form>
								</div>
							</c:forEach>
						</div>
					</c:otherwise>
				</c:choose>
			</div>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
