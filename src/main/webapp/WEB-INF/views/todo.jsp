<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>To-do - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261208_7">
</head>
<body>
	<jsp:include page="fragments/navbar.jsp" />

	<div class="app-shell">
		<jsp:include page="fragments/sidebar.jsp" />

		<main class="dashboard-main">
			<div class="container narrow mt-0">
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

				<!-- Top Tabs: Assigned | Missing | Done -->
				<div class="todo-tabs-bar mb-20">
					<a
						href="${pageContext.request.contextPath}/todo?tab=assigned<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>"
						class="todo-tab ${activeTab == 'assigned' ? 'active' : ''}">
						Assigned <span class="todo-tab-count">${assignedItems.size()}</span>
					</a> <a
						href="${pageContext.request.contextPath}/todo?tab=missing<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>"
						class="todo-tab ${activeTab == 'missing' ? 'active' : ''}">
						Missing <span class="todo-tab-count">${missingItems.size()}</span>
					</a> <a
						href="${pageContext.request.contextPath}/todo?tab=done<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>"
						class="todo-tab ${activeTab == 'done' ? 'active' : ''}">
						Done <span class="todo-tab-count">${doneItems.size()}</span>
					</a>
				</div>

				<!-- Course Filter Dropdown -->
				<form action="${pageContext.request.contextPath}/todo" method="get"
					class="todo-filter-bar mb-20">
					<input type="hidden" name="tab" value="${activeTab}"> <select
						name="courseId" class="todo-course-select"
						onchange="this.form.submit()" aria-label="Filter by class">
						<option value="">All classes</option>
						<c:forEach var="ec" items="${enrolledCourses}">
							<option value="${ec.id}"
								${selectedCourseId == ec.id ? 'selected' : ''}>
								<c:out value="${ec.courseName}" />
								<c:if test="${not empty ec.section}"> (<c:out
										value="${ec.section}" />)</c:if>
							</option>
						</c:forEach>
					</select>
				</form>

				<!-- Selected Assignment Details Card (auto-shown when clicked from Stream or To-do row) -->
				<c:if test="${not empty selectedTodo}">
					<div class="card todo-detail-card mb-20">
						<div class="form-row-between">
							<div class="todo-detail-badges">
								<span class="badge"><c:out
										value="${selectedTodo.classwork.course.courseName}" /></span> <span
									class="badge ${selectedTodo.category == 'missing' || selectedTodo.submission.status == 'late' || selectedTodo.submission.isLate ? 'badge-danger' : ''}">
									<c:choose>
										<c:when test="${selectedTodo.category == 'done'}">Done • ${selectedTodo.submission.status}</c:when>
										<c:when test="${selectedTodo.category == 'missing'}">Missing</c:when>
										<c:otherwise>Assigned</c:otherwise>
									</c:choose>
								</span>
								<c:if
									test="${selectedTodo.category == 'done' && selectedTodo.submission.status != 'late' && selectedTodo.submission.isLate}">
									<span class="badge badge-danger">Late</span>
								</c:if>
								<c:if test="${selectedTodo.submission != null && selectedTodo.submission.status == 'draft' && not empty selectedTodo.submission.firstSubmittedAt}">
									<span class="badge">Unsubmitted</span>
								</c:if>
								<c:if test="${selectedTodo.locked}">
									<span class="badge badge-danger">Closed — Late submissions not allowed</span>
								</c:if>
							</div>
							<a
								href="${pageContext.request.contextPath}/courses/${selectedTodo.classwork.course.id}/stream"
								class="small-link">Go to <c:out
									value="${selectedTodo.classwork.course.courseName}" /> Stream
							</a>
						</div>

						<h3 class="mt-12">
							<c:out value="${selectedTodo.classwork.title}" />
						</h3>
						<div class="muted small mt-4">
							Course: <strong><c:out
									value="${selectedTodo.classwork.course.courseName}" /></strong>
							<c:if test="${not empty selectedTodo.classwork.topic}"> • Topic: <c:out
									value="${empty selectedTodo.classwork.topic.name ? 'Untitled' : selectedTodo.classwork.topic.name}" />
							</c:if>
							<c:if test="${not empty selectedTodo.classwork.totalMarks}"> • ${selectedTodo.classwork.totalMarks.stripTrailingZeros().toPlainString()} points</c:if>
							<c:choose>
								<c:when test="${not empty selectedTodo.classwork.dueDate}"> • Due: <span class="js-dt">${selectedTodo.classwork.dueDate}</span></c:when>
								<c:otherwise> • No due date</c:otherwise>
							</c:choose>
						</div>

						<c:if test="${not empty selectedTodo.classwork.description}">
							<hr class="divider">
							<p class="announcement-text">
								<c:out value="${selectedTodo.classwork.description}" />
							</p>
						</c:if>

						<c:if test="${not empty selectedTodo.classwork.files}">
							<div class="attachment-list mt-12">
								<c:forEach var="f" items="${selectedTodo.classwork.files}">
									<a href="${pageContext.request.contextPath}${f.fileUrl}"
										target="_blank" class="attachment-chip"><jsp:include page="fragments/file_icon.jsp" /> <c:out
											value="${f.fileName}" />
									</a>
								</c:forEach>
							</div>
						</c:if>

						<c:if
							test="${not empty selectedTodo.submission && not empty selectedTodo.submission.marks}">
							<c:set var="todoDetailMax" value="${not empty selectedTodo.classwork.totalMarks ? selectedTodo.classwork.totalMarks.stripTrailingZeros().toPlainString() : '100'}" />
							<div class="grade-box">
								Grade: <strong>${selectedTodo.submission.marks.stripTrailingZeros().toPlainString()}<span class="grades-mark-max">/${todoDetailMax}</span></strong>
								<c:if test="${not empty selectedTodo.submission.feedback}">
									<div class="small mt-4">
										Feedback:
										<c:out value="${selectedTodo.submission.feedback}" />
									</div>
								</c:if>
							</div>
						</c:if>

						<div class="modal-actions mt-16">
							<a
								href="${pageContext.request.contextPath}/courses/${selectedTodo.classwork.course.id}/classwork/${selectedTodo.classwork.id}?from=todo"
								class="btn btn-primary btn-sm">
								<c:choose>
									<c:when test="${selectedTodo.category == 'done'}">View Submission</c:when>
									<c:when test="${selectedTodo.locked}">View Assignment (Closed)</c:when>
									<c:when test="${selectedTodo.submission != null && selectedTodo.submission.status == 'draft' && not empty selectedTodo.submission.firstSubmittedAt}">Open &amp; Resubmit Assignment</c:when>
									<c:otherwise>Open &amp; Submit Assignment</c:otherwise>
								</c:choose>
							</a>
						</div>
					</div>
				</c:if>

				<!-- Empty state if user is not enrolled as student in any class -->
				<c:choose>
					<c:when test="${empty enrolledCourses}">
						<div class="empty-state">
							<h3>No enrolled classes yet</h3>
							<p class="muted">Join a class as a student to track your
								assigned, missing, and completed work here.</p>
						</div>
					</c:when>

					<c:when test="${activeTab == 'assigned'}">
						<!-- Assigned Category (grouped by No due date, This week, Next week, Later) -->
						<div class="todo-group card mb-16">
							<button type="button" class="todo-group-toggle" aria-expanded="false"
								onclick="toggleTodoGroup('todoNoDueList', this)">
								<span>No due date</span> <span class="todo-group-right">
									<span class="todo-group-count">${noDueDateItems.size()}</span>
									<span class="todo-group-chevron" aria-hidden="true">&#9662;</span>
								</span>
							</button>
							<div id="todoNoDueList" class="todo-group-list hidden">
								<c:choose>
									<c:when test="${empty noDueDateItems}">
										<p class="muted small todo-empty-msg">No assignments
											without a due date.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="item" items="${noDueDateItems}">
											<a
												href="${pageContext.request.contextPath}/todo?tab=assigned<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>&assignmentId=${item.classwork.id}"
												class="todo-row ${not empty selectedTodo && selectedTodo.classwork.id == item.classwork.id ? 'selected' : ''}">
												<span class="todo-item-icon" aria-hidden="true">
													<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
														<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
														<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
													</svg>
												</span>
												<div class="todo-row-info">
													<div class="todo-row-title">
														<c:out value="${item.classwork.title}" />
													</div>
													<div class="muted xsmall">
														<c:out value="${item.classwork.course.courseName}" />
														• Posted <span class="js-dt">${item.classwork.createdAt}</span>
													</div>
												</div> <span class="todo-row-meta muted xsmall">No due date</span>
											</a>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</div>

						<div class="todo-group card mb-16">
							<button type="button" class="todo-group-toggle" aria-expanded="false"
								onclick="toggleTodoGroup('todoThisWeekList', this)">
								<span>This week</span> <span class="todo-group-right"> <span
									class="todo-group-count">${thisWeekItems.size()}</span> <span class="todo-group-chevron" aria-hidden="true">&#9662;</span>
								</span>
							</button>
							<div id="todoThisWeekList" class="todo-group-list hidden">
								<c:choose>
									<c:when test="${empty thisWeekItems}">
										<p class="muted small todo-empty-msg">Nothing due this
											week.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="item" items="${thisWeekItems}">
											<a
												href="${pageContext.request.contextPath}/todo?tab=assigned<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>&assignmentId=${item.classwork.id}"
												class="todo-row ${not empty selectedTodo && selectedTodo.classwork.id == item.classwork.id ? 'selected' : ''}">
												<span class="todo-item-icon" aria-hidden="true">
													<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
														<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
														<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
													</svg>
												</span>
												<div class="todo-row-info">
													<div class="todo-row-title">
														<c:out value="${item.classwork.title}" />
													</div>
													<div class="muted xsmall">
														<c:out value="${item.classwork.course.courseName}" />
													</div>
												</div> <span class="todo-row-meta muted xsmall">Due
													<span class="js-dt">${item.classwork.dueDate}</span></span>
											</a>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</div>

						<div class="todo-group card mb-16">
							<button type="button" class="todo-group-toggle" aria-expanded="false"
								onclick="toggleTodoGroup('todoNextWeekList', this)">
								<span>Next week</span> <span class="todo-group-right"> <span
									class="todo-group-count">${nextWeekItems.size()}</span> <span class="todo-group-chevron" aria-hidden="true">&#9662;</span>
								</span>
							</button>
							<div id="todoNextWeekList" class="todo-group-list hidden">
								<c:choose>
									<c:when test="${empty nextWeekItems}">
										<p class="muted small todo-empty-msg">Nothing due next
											week.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="item" items="${nextWeekItems}">
											<a
												href="${pageContext.request.contextPath}/todo?tab=assigned<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>&assignmentId=${item.classwork.id}"
												class="todo-row ${not empty selectedTodo && selectedTodo.classwork.id == item.classwork.id ? 'selected' : ''}">
												<span class="todo-item-icon" aria-hidden="true">
													<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
														<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
														<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
													</svg>
												</span>
												<div class="todo-row-info">
													<div class="todo-row-title">
														<c:out value="${item.classwork.title}" />
													</div>
													<div class="muted xsmall">
														<c:out value="${item.classwork.course.courseName}" />
													</div>
												</div> <span class="todo-row-meta muted xsmall">Due
													<span class="js-dt">${item.classwork.dueDate}</span></span>
											</a>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</div>

						<div class="todo-group card mb-16">
							<button type="button" class="todo-group-toggle" aria-expanded="false"
								onclick="toggleTodoGroup('todoLaterList', this)">
								<span>Later</span> <span class="todo-group-right"> <span
									class="todo-group-count">${laterItems.size()}</span> <span class="todo-group-chevron" aria-hidden="true">&#9662;</span>
								</span>
							</button>
							<div id="todoLaterList" class="todo-group-list hidden">
								<c:choose>
									<c:when test="${empty laterItems}">
										<p class="muted small todo-empty-msg">No assignments due
											later.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="item" items="${laterItems}">
											<a
												href="${pageContext.request.contextPath}/todo?tab=assigned<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>&assignmentId=${item.classwork.id}"
												class="todo-row ${not empty selectedTodo && selectedTodo.classwork.id == item.classwork.id ? 'selected' : ''}">
												<span class="todo-item-icon" aria-hidden="true">
													<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
														<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
														<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
													</svg>
												</span>
												<div class="todo-row-info">
													<div class="todo-row-title">
														<c:out value="${item.classwork.title}" />
													</div>
													<div class="muted xsmall">
														<c:out value="${item.classwork.course.courseName}" />
													</div>
												</div> <span class="todo-row-meta muted xsmall">Due
													<span class="js-dt">${item.classwork.dueDate}</span></span>
											</a>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</div>
					</c:when>

					<c:when test="${activeTab == 'missing'}">
						<div class="card todo-group">
							<button type="button" class="todo-group-toggle" aria-expanded="false"
								onclick="toggleTodoGroup('todoMissingList', this)">
								<span>Missing Assignments</span> <span class="todo-group-right">
									<span class="todo-group-count">${missingItems.size()}</span>
									<span class="todo-group-chevron" aria-hidden="true">&#9662;</span>
								</span>
							</button>
							<div id="todoMissingList" class="todo-group-list hidden">
								<c:choose>
									<c:when test="${empty missingItems}">
										<p class="muted small todo-empty-msg">Great job — you have
											no missing assignments!</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="item" items="${missingItems}">
											<a
												href="${pageContext.request.contextPath}/todo?tab=missing<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>&assignmentId=${item.classwork.id}"
												class="todo-row ${not empty selectedTodo && selectedTodo.classwork.id == item.classwork.id ? 'selected' : ''}">
												<span class="todo-item-icon missing" aria-hidden="true">
													<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
														<circle cx="12" cy="12" r="10"></circle>
														<line x1="12" y1="8" x2="12" y2="12"></line>
														<line x1="12" y1="16" x2="12.01" y2="16"></line>
													</svg>
												</span>
												<div class="todo-row-info">
													<div class="todo-row-title">
														<c:out value="${item.classwork.title}" />
													</div>
													<div class="muted xsmall">
														<c:out value="${item.classwork.course.courseName}" />
													</div>
												</div> <span class="todo-row-meta todo-missing-date xsmall">Due
													<span class="js-dt">${item.classwork.dueDate}</span></span>
											</a>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</div>
					</c:when>

					<c:otherwise>
						<div class="card todo-group">
							<button type="button" class="todo-group-toggle" aria-expanded="false"
								onclick="toggleTodoGroup('todoDoneList', this)">
								<span>Completed &amp; Submitted</span> <span class="todo-group-right">
									<span class="todo-group-count">${doneItems.size()}</span>
									<span class="todo-group-chevron" aria-hidden="true">&#9662;</span>
								</span>
							</button>
							<div id="todoDoneList" class="todo-group-list hidden">
								<c:choose>
									<c:when test="${empty doneItems}">
										<p class="muted small todo-empty-msg">You have not
											submitted any assignments yet.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="item" items="${doneItems}">
											<a
												href="${pageContext.request.contextPath}/todo?tab=done<c:if test='${not empty selectedCourseId}'>&courseId=${selectedCourseId}</c:if>&assignmentId=${item.classwork.id}"
												class="todo-row ${not empty selectedTodo && selectedTodo.classwork.id == item.classwork.id ? 'selected' : ''}">
												<span class="todo-item-icon done" aria-hidden="true">
													<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
														<polyline points="20 6 9 17 4 12"></polyline>
													</svg>
												</span>
												<div class="todo-row-info">
													<div class="todo-row-title">
														<c:out value="${item.classwork.title}" />
													</div>
													<div class="muted xsmall">
														<c:out value="${item.classwork.course.courseName}" />
														• Submitted <span class="js-dt">${item.submission.submittedAt}</span>
													</div>
												</div> <span class="badge ${item.submission.status == 'late' || item.submission.isLate ? 'badge-danger' : ''}"> <c:choose>
														<c:when test="${not empty item.submission.marks}"><c:set var="todoRowMax" value="${not empty item.classwork.totalMarks ? item.classwork.totalMarks.stripTrailingZeros().toPlainString() : '100'}" />${item.submission.marks.stripTrailingZeros().toPlainString()}/${todoRowMax}<c:if test="${item.submission.isLate}"> (Late)</c:if>
														</c:when>
														<c:otherwise>${item.submission.status}</c:otherwise>
													</c:choose>
											</span>
											</a>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</div>
					</c:otherwise>
				</c:choose>
			</div>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>
