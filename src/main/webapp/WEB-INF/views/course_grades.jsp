<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${course.courseName}" /> - Grades</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261208_7">
</head>
<body>
	<jsp:include page="fragments/navbar.jsp" />

	<div class="app-shell">
		<jsp:include page="fragments/sidebar.jsp" />

		<main class="dashboard-main">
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

			<c:if test="${course.classStatus == 'archived'}">
				<div class="archived-notice-bar mb-20">
					<div>
						<strong>This class is archived.</strong> <span class="small">Grades and student submissions are read-only until restored.</span>
					</div>
					<c:if test="${isTeacher}">
						<form action="${pageContext.request.contextPath}/courses/${course.id}/archive" method="post">
							<input type="hidden" name="redirectTo" value="/courses/${course.id}/grades?sort=${sortMode}">
							<button type="submit" class="btn btn-sm btn-primary">Restore Class</button>
						</form>
					</c:if>
				</div>
			</c:if>

			<div class="toolbar grades-toolbar">
				<div>
					<h2 class="page-heading">
						Grades &mdash;
						<c:out value="${course.courseName}" />
					</h2>
					<p class="muted small">Review student submissions and assign
						marks for each assignment.</p>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/grades"
					method="get">
					<select name="sort" class="todo-course-select grades-sort-select"
						onchange="this.form.submit()" aria-label="Sort students">
						<option value="firstName"
							${sortMode == 'firstName' ? 'selected' : ''}>Sort by
							first name</option>
						<option value="lastName"
							${sortMode == 'lastName' ? 'selected' : ''}>Sort by
							last name</option>
					</select>
				</form>
			</div>

			<c:choose>
				<c:when test="${empty students}">
					<div class="empty-state">
						<h3>No students enrolled yet</h3>
						<p class="muted">Students enrolled in this class will appear
							here with their assignment grades.</p>
					</div>
				</c:when>
				<c:when test="${empty gradableItems}">
					<div class="empty-state">
						<h3>No assignments or questions yet</h3>
						<p class="muted">Create an assignment or question in Classwork
							to start grading student work.</p>
					</div>
				</c:when>
				<c:otherwise>
					<div class="card grades-table-wrap">
						<table class="grades-table">
							<thead>
								<tr>
									<th scope="col" class="grades-student-col" aria-label="Student name"></th>
									<c:forEach var="cw" items="${gradableItems}">
										<th scope="col" class="grades-cw-col">
											<div class="grades-cw-date">
												<c:choose>
													<c:when test="${not empty cw.dueDate}"><span class="js-dt-date">${cw.dueDate}</span></c:when>
													<c:otherwise>No due date</c:otherwise>
												</c:choose>
											</div> <a
											href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work&from=grades"
											class="grades-cw-title"><c:out value="${cw.title}" /></a>
											<div class="grades-cw-cap">
												<c:choose>
													<c:when test="${not empty cw.totalMarks}">out of ${cw.totalMarks.stripTrailingZeros().toPlainString()}</c:when>
													<c:otherwise>Ungraded</c:otherwise>
												</c:choose>
											</div>
										</th>
									</c:forEach>
								</tr>
							</thead>
							<tbody>
								<!-- Class Average Row -->
								<tr class="grades-avg-row">
									<td class="grades-student-cell">
										<div class="post-author">
											<span class="avatar-circle sm grades-avg-icon" aria-hidden="true">
												<svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
													<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
													<circle cx="9" cy="7" r="4"></circle>
													<path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
													<path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
												</svg>
											</span>
											<strong>Class average</strong>
										</div>
									</td>
									<c:forEach var="cw" items="${gradableItems}">
										<td class="grades-cell">
											<span class="grades-avg-score">${classAverages[cw.id] == '—' ? '-' : classAverages[cw.id]}<c:if test="${not empty cw.totalMarks}"><span class="grades-mark-max">/${cw.totalMarks.stripTrailingZeros().toPlainString()}</span></c:if></span>
										</td>
									</c:forEach>
								</tr>

								<!-- Per-Student Rows -->
								<c:forEach var="st" items="${students}">
									<tr>
										<td class="grades-student-cell">
											<div class="post-author">
												<c:choose>
													<c:when test="${not empty st.user.profileImage}">
														<img
															src="${pageContext.request.contextPath}${st.user.profileImage}"
															alt="${st.user.fullName}" class="avatar-img sm">
													</c:when>
													<c:otherwise>
														<span class="avatar-circle sm">${st.user.fullName.substring(0,1).toUpperCase()}</span>
													</c:otherwise>
												</c:choose>
												<div class="grades-student-info">
													<strong><c:out value="${st.user.fullName}" /></strong>
													<div class="muted xsmall grades-student-email">
														<c:out value="${st.user.email}" />
													</div>
												</div>
											</div>
										</td>
										<c:forEach var="cw" items="${gradableItems}">
											<c:set var="cellSub" value="${submissionGrid[st.user.id][cw.id]}" />
											<c:set var="gradeKey" value="${st.user.id}-${cw.id}" />
											<td class="grades-cell"><c:choose>
													<c:when
														test="${not empty cellSub && cellSub.status != 'draft'}">
														<c:choose>
															<c:when test="${not empty cellSub.marks}">
																<div id="gradeSavedView-${gradeKey}" class="grades-saved-row">
																	<span class="grades-score-fraction">${cellSub.marks.stripTrailingZeros().toPlainString()}<c:if test="${not empty cw.totalMarks}"><span class="grades-mark-max">/${cw.totalMarks.stripTrailingZeros().toPlainString()}</span></c:if></span>
																	<c:if test="${course.classStatus != 'archived'}">
																		<div class="ann-menu-wrap">
																			<button type="button" class="kebab-btn ann-kebab-btn grades-cell-kebab"
																				onclick="toggleGradeCellMenu(event, 'gradeCellMenu-${gradeKey}')"
																				title="Grade options" aria-label="Grade options" aria-expanded="false">&#8942;</button>
																			<div id="gradeCellMenu-${gradeKey}"
																				class="class-dropdown ann-dropdown grades-cell-dropdown hidden">
																				<button type="button" class="class-dropdown-item"
																					onclick="openGradeCellEdit('${gradeKey}')">Edit</button>
																				<a
																					href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work&from=grades#sub-${cellSub.id}"
																					class="class-dropdown-item">Review Work</a>
																			</div>
																		</div>
																	</c:if>
																</div>
																<c:if test="${course.classStatus != 'archived'}">
																	<form id="gradeEditForm-${gradeKey}"
																		action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${cellSub.id}"
																		method="post" class="grades-inline-form hidden">
																		<input type="hidden" name="redirectUrl"
																			value="/courses/${course.id}/grades?sort=${sortMode}">
																		<input type="hidden" name="status" value="graded">
																		<span class="grades-mark-field">
																			<input id="gradeMarkInput-${gradeKey}" type="number" step="0.01" min="0"
																				<c:if test="${not empty cw.totalMarks}">max="${cw.totalMarks.stripTrailingZeros().toPlainString()}"</c:if>
																				name="marks"
																				value="${cellSub.marks.stripTrailingZeros().toPlainString()}"
																				data-saved-marks="${cellSub.marks.stripTrailingZeros().toPlainString()}"
																				class="grades-mark-input"
																				aria-label="Marks for ${st.user.fullName} on ${cw.title}"
																				placeholder="-" required>
																			<c:if test="${not empty cw.totalMarks}">
																				<span class="grades-mark-max">/${cw.totalMarks.stripTrailingZeros().toPlainString()}</span>
																			</c:if>
																		</span>
																		<div class="grades-edit-actions">
																			<button type="submit" class="btn btn-xs btn-outline grades-save-btn">Save</button>
																			<button type="button" class="btn btn-xs btn-ghost grades-cancel-btn"
																				onclick="cancelGradeCellEdit('${gradeKey}')" title="Cancel">&times;</button>
																		</div>
																	</form>
																</c:if>
															</c:when>
															<c:when test="${course.classStatus == 'archived'}">
																<div class="small">
																	<span class="grades-score-fraction">-<c:if test="${not empty cw.totalMarks}"><span class="grades-mark-max">/${cw.totalMarks.stripTrailingZeros().toPlainString()}</span></c:if></span>
																</div>
															</c:when>
															<c:otherwise>
																<form
																	action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${cellSub.id}"
																	method="post" class="grades-inline-form">
																	<input type="hidden" name="redirectUrl"
																		value="/courses/${course.id}/grades?sort=${sortMode}">
																	<input type="hidden" name="status" value="graded">
																	<span class="grades-mark-field">
																		<input type="number" step="0.01" min="0"
																			<c:if test="${not empty cw.totalMarks}">max="${cw.totalMarks.stripTrailingZeros().toPlainString()}"</c:if>
																			name="marks" value=""
																			class="grades-mark-input"
																			aria-label="Marks for ${st.user.fullName} on ${cw.title}"
																			placeholder="-" required>
																		<c:if test="${not empty cw.totalMarks}">
																			<span class="grades-mark-max">/${cw.totalMarks.stripTrailingZeros().toPlainString()}</span>
																		</c:if>
																	</span>
																	<button type="submit" class="btn btn-xs btn-outline grades-save-btn">Save</button>
																</form>
															</c:otherwise>
														</c:choose>
														<div class="grades-cell-meta">
															<div class="badge-inline-group">
																<span
																	class="badge ${cellSub.status == 'late' ? 'badge-danger' : ''}">${cellSub.status}</span>
																<c:if test="${cellSub.status != 'late' && cellSub.isLate}">
																	<span class="badge badge-danger">Late</span>
																</c:if>
															</div>
															<c:if test="${empty cellSub.marks || course.classStatus == 'archived'}">
																<a
																	href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work&from=grades#sub-${cellSub.id}"
																	class="grades-review-link">Review Work</a>
															</c:if>
														</div>
													</c:when>
													<c:otherwise>
														<span class="grades-unsubmitted-dash" title="Not submitted">-</span>
													</c:otherwise>
												</c:choose></td>
										</c:forEach>
									</tr>
								</c:forEach>
							</tbody>
						</table>
					</div>
				</c:otherwise>
			</c:choose>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>
