<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${cw.title}" /> - Classwork</title>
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
						<strong>This class is archived.</strong> <span class="small">All content is read-only. Creating, editing, submitting, and commenting are disabled.</span>
					</div>
					<c:if test="${isTeacher}">
						<form action="${pageContext.request.contextPath}/courses/${course.id}/archive" method="post">
							<input type="hidden" name="redirectTo" value="/courses/${course.id}/classwork/${cw.id}">
							<button type="submit" class="btn btn-sm btn-primary">Restore Class</button>
						</form>
					</c:if>
				</div>
			</c:if>

			<div class="detail-top-bar mb-20">
				<a href="${pageContext.request.contextPath}${backUrl}"
					class="btn btn-sm btn-outline">&larr; Back</a>
				<c:if test="${isTeacher && cw.type != 'material'}">
					<div class="todo-tabs-bar">
						<a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=instructions<c:if test='${not empty fromSource}'>&from=${fromSource}</c:if><c:if test='${not empty param.topicId}'>&topicId=${param.topicId}</c:if>"
							class="todo-tab ${viewMode != 'work' ? 'active' : ''}">Instructions</a>
						<a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work<c:if test='${not empty fromSource}'>&from=${fromSource}</c:if><c:if test='${not empty param.topicId}'>&topicId=${param.topicId}</c:if>"
							class="todo-tab ${viewMode == 'work' ? 'active' : ''}">Review
							Work <span class="todo-tab-count">${submissions.size()}</span>
						</a>
					</div>
				</c:if>
			</div>

			<c:choose>
				<c:when test="${isTeacher && cw.type != 'material' && viewMode == 'work'}">
					<!-- Section 1: Assignment Instructions -->
					<section class="card mb-20" aria-label="Instructions">
						<div class="form-row-between">
							<div class="badge-inline-group">
								<span class="badge badge-${cw.type}">Instructions</span>
								<c:if test="${cw.type == 'question'}">
									<span class="badge badge-question">${cw.questionType == 'multiple_choice' ? 'Multiple choice' : 'Short answer'}</span>
								</c:if>
								<c:if test="${not empty cw.topic}">
									<span class="badge"><c:out value="${empty cw.topic.name ? 'Untitled' : cw.topic.name}" /></span>
								</c:if>
							</div>
							<c:if test="${course.classStatus != 'archived'}">
								<div class="btn-group">
									<button type="button" class="btn btn-sm btn-outline"
										onclick="toggleModal('editCwModal')">Edit</button>
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/delete"
										method="post"
										onsubmit="return confirm('Delete this classwork?');">
										<button type="submit" class="btn btn-sm btn-danger">Delete</button>
									</form>
								</div>
							</c:if>
						</div>
						<h2 class="mt-12">
							<c:out value="${cw.title}" />
						</h2>
						<div class="muted small mt-4">
							Posted by <strong><c:out value="${cw.createdBy.fullName}" /></strong>
							<c:if test="${not empty cw.totalMarks}"> • <strong>${cw.totalMarks} points</strong></c:if>
							<c:if test="${not empty cw.dueDate}"> • Due: <span class="js-dt">${cw.dueDate}</span><c:if test="${!cw.lateSubmissionAllowed}"> • <span class="badge badge-danger badge-xs">Late submissions not allowed</span></c:if></c:if>
						</div>
						<c:if test="${not empty cw.description}">
							<hr class="divider">
							<p class="pre-wrap cw-detail-text"><c:out value="${cw.description}" /></p>
						</c:if>
						<c:if test="${cw.type == 'question' && cw.questionType == 'multiple_choice' && not empty cw.optionList}">
							<ul class="cw-q-view-options mt-12">
								<c:forEach var="opt" items="${cw.optionList}">
									<li class="cw-q-view-option-row">
										<span class="cw-q-mc-radio" aria-hidden="true"></span>
										<span class="small"><c:out value="${opt}" /></span>
									</li>
								</c:forEach>
							</ul>
						</c:if>
						<c:if test="${not empty cw.files}">
							<div class="attachment-list mt-12">
								<c:forEach var="f" items="${cw.files}">
									<c:choose>
										<c:when test="${course.classStatus == 'archived'}">
											<span class="attachment-chip is-disabled" aria-disabled="true"
												title="File access is disabled while this class is archived"><jsp:include
													page="fragments/file_icon.jsp" /> <c:out
													value="${f.fileName}" /> (Archived)</span>
										</c:when>
										<c:otherwise>
											<a href="${pageContext.request.contextPath}${f.fileUrl}"
												target="_blank" class="attachment-chip"><jsp:include
													page="fragments/file_icon.jsp" /> <c:out
													value="${f.fileName}" /> </a>
										</c:otherwise>
									</c:choose>
								</c:forEach>
							</div>
						</c:if>
					</section>

					<!-- Section 2: Student Work Review & Grading Panel -->
					<div class="section-header-line mb-16">
						<h3>Student Work</h3>
					</div>
					<div class="student-work-layout">
						<!-- Left: Student Roster & Status -->
						<div class="card student-roster-card">
							<div class="section-header-line">
								<h4>All students</h4>
								<span class="muted small">${courseStudents.size()}</span>
							</div>
							<c:choose>
								<c:when test="${empty courseStudents}">
									<p class="muted small">No students enrolled in this class
										yet.</p>
								</c:when>
								<c:otherwise>
									<div class="roster-list">
										<c:forEach var="st" items="${courseStudents}">
											<c:set var="stSub" value="${submissionByStudentId[st.user.id]}" />
											<div class="roster-row">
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
													<div>
														<c:choose>
															<c:when test="${not empty stSub && stSub.status != 'draft'}">
																<a href="#sub-${stSub.id}" class="roster-student-link"><strong><c:out value="${st.user.fullName}" /></strong></a>
															</c:when>
															<c:otherwise>
																<strong><c:out value="${st.user.fullName}" /></strong>
															</c:otherwise>
														</c:choose>
														<div class="muted xsmall badge-inline-group">
															<c:choose>
																<c:when test="${not empty stSub && stSub.status != 'draft'}">
																	<span>${stSub.status}</span>
																	<c:if test="${stSub.status != 'late' && stSub.isLate}">
																		<span class="badge badge-danger badge-xs">Late</span>
																	</c:if>
																</c:when>
																<c:when test="${not empty stSub && not empty stSub.firstSubmittedAt}">
																	<span>Unsubmitted</span>
																</c:when>
																<c:otherwise>Assigned</c:otherwise>
															</c:choose>
														</div>
													</div>
												</div>
												<div class="roster-grade">
													<c:set var="cwTotalStr" value="${not empty cw.totalMarks ? cw.totalMarks.stripTrailingZeros().toPlainString() : '100'}" />
													<c:choose>
														<c:when test="${not empty stSub && not empty stSub.marks}">
															<strong>${stSub.marks.stripTrailingZeros().toPlainString()}</strong><span class="muted xsmall">/${cwTotalStr}</span>
														</c:when>
														<c:otherwise>
															<span class="muted">-</span><span class="muted xsmall">/${cwTotalStr}</span>
														</c:otherwise>
													</c:choose>
												</div>
											</div>
										</c:forEach>
									</div>
								</c:otherwise>
							</c:choose>
						</div>

						<!-- Right: Submission Stats + Review & Grading Cards -->
						<div>
							<div class="card mb-20">
								<div class="form-row-between">
									<h3>
										<c:out value="${cw.title}" />
									</h3>
									<c:if test="${not empty cw.totalMarks}">
										<span class="badge">${cw.totalMarks} points</span>
									</c:if>
								</div>
								<div class="work-stats-row mt-12">
									<div class="work-stat-box">
										<span class="work-stat-num">${toReviewCount}</span> <span
											class="muted xsmall">Turned in</span>
									</div>
									<div class="work-stat-box">
										<span class="work-stat-num">${assignedCount}</span> <span
											class="muted xsmall">Assigned</span>
									</div>
									<div class="work-stat-box">
										<span class="work-stat-num">${gradedCount}</span> <span
											class="muted xsmall">Graded</span>
									</div>
									<div class="work-stat-box">
										<span class="work-stat-num work-stat-late">${lateCount}</span> <span
											class="muted xsmall">Late</span>
									</div>
								</div>
								<form
									action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}"
									method="get" class="todo-filter-bar mt-16">
									<input type="hidden" name="view" value="work">
									<c:if test="${not empty fromSource}">
										<input type="hidden" name="from" value="${fromSource}">
									</c:if>
									<select
										name="status" class="todo-course-select"
										onchange="this.form.submit()">
										<option value="all" ${statusFilter == 'all' ? 'selected' : ''}>All
											submissions</option>
										<option value="submitted"
											${statusFilter == 'submitted' ? 'selected' : ''}>Turned
											in (ungraded)</option>
										<option value="late" ${statusFilter == 'late' ? 'selected' : ''}>Late
											submissions</option>
										<option value="graded"
											${statusFilter == 'graded' ? 'selected' : ''}>Graded</option>
									</select>
								</form>
							</div>

							<c:choose>
								<c:when test="${empty submissions}">
									<div class="empty-state">
										<h4>No student submissions yet</h4>
										<p class="muted small">When students submit their work, it
											will appear here for review and grading.</p>
									</div>
								</c:when>
								<c:otherwise>
									<div class="submission-review-grid">
										<c:forEach var="sub" items="${submissions}">
											<c:set var="matchesStatus"
												value="${statusFilter == 'all'
                                                       || (statusFilter == 'submitted' && (sub.status == 'submitted' || sub.status == 'late'))
                                                       || (statusFilter == 'late' && (sub.status == 'late' || sub.isLate))
                                                       || (statusFilter == sub.status.name())}" />
											<c:if test="${matchesStatus}">
												<c:set var="subHistory" value="${submissionHistoryMap[sub.id]}" />
												<c:set var="origSubmittedAt" value="${not empty sub.firstSubmittedAt ? sub.firstSubmittedAt : sub.submittedAt}" />
												<c:set var="origWasLate" value="${not empty sub.firstSubmittedAt ? sub.firstSubmittedLate : (sub.isLate || sub.status == 'late')}" />
												<c:set var="hasResubmission" value="${sub.submissionCount > 1 || (not empty sub.firstSubmittedAt && sub.submittedAt != sub.firstSubmittedAt)}" />
												<div id="sub-${sub.id}" class="card">
													<div class="form-row-between">
														<div class="post-author">
															<c:choose>
																<c:when test="${not empty sub.student.profileImage}">
																	<img
																		src="${pageContext.request.contextPath}${sub.student.profileImage}"
																		alt="${sub.student.fullName}" class="avatar-img sm">
																</c:when>
																<c:otherwise>
																	<span class="avatar-circle sm">${sub.student.fullName.substring(0,1).toUpperCase()}</span>
																</c:otherwise>
															</c:choose>
															<div>
																<strong><c:out value="${sub.student.fullName}" /></strong>
																<div class="muted xsmall">Submitted:
																	<span class="js-dt-sec">${sub.submittedAt}</span></div>
															</div>
														</div>
														<div class="badge-inline-group">
															<span
																class="badge ${sub.status == 'late' ? 'badge-danger' : ''}">${sub.status}</span>
															<c:choose>
																<c:when test="${sub.isLate || sub.status == 'late'}">
																	<c:if test="${sub.status != 'late'}">
																		<span class="badge badge-danger">Late</span>
																	</c:if>
																</c:when>
																<c:otherwise>
																	<span class="badge badge-ontime">On Time</span>
																</c:otherwise>
															</c:choose>
														</div>
													</div>

													<c:if test="${not empty sub.comment}">
														<p class="small mt-12 pre-wrap"><c:out value="${sub.comment}" /></p>
													</c:if>

													<c:if test="${not empty sub.files}">
														<div class="attachment-list mt-12">
															<c:forEach var="sf" items="${sub.files}">
																<a href="${pageContext.request.contextPath}${sf.fileUrl}"
																	target="_blank" class="attachment-chip"><jsp:include page="fragments/file_icon.jsp" />
																	<c:out value="${sf.fileName}" />
																</a>
															</c:forEach>
														</div>
													</c:if>

													<div class="mt-12">
														<c:set var="subTsCount" value="0" />
														<c:if test="${not empty subHistory}">
															<c:forEach var="hc" items="${subHistory}">
																<c:if test="${hc.actionType == 'submitted' || hc.actionType == 'resubmitted'}">
																	<c:set var="subTsCount" value="${subTsCount + 1}" />
																</c:if>
															</c:forEach>
														</c:if>
														<button type="button" class="btn btn-xs btn-outline"
															onclick="toggleElement('history-work-${sub.id}')">
															View Submission History
														</button>
														<div id="history-work-${sub.id}" class="history-panel ${subTsCount > 2 ? 'history-panel-scrollable' : ''} hidden mt-8">
															<div class="history-timeline history-timestamps-only">
																<c:set var="tsCount" value="0" />
																<c:if test="${not empty subHistory}">
																	<c:forEach var="hist" items="${subHistory}">
																		<c:if test="${hist.actionType == 'submitted' || hist.actionType == 'resubmitted'}">
																			<c:set var="tsCount" value="${tsCount + 1}" />
																			<c:set var="histIsLate" value="${historyLateMap[hist.id]}" />
																			<div class="history-entry">
																				<div class="history-entry-header">
																					<span class="badge badge-xs ${hist.actionType == 'submitted' ? 'badge-assignment' : 'badge-material'}">
																						${hist.actionType == 'submitted' ? 'Initial Submission' : 'Resubmission'}
																					</span>
																					<span class="badge badge-xs ${histIsLate ? 'badge-danger' : 'badge-ontime'}">
																						${histIsLate ? 'Late' : 'On Time'}
																					</span>
																					<span class="xsmall js-dt-sec">${hist.actionAt}</span>
																				</div>
																			</div>
																		</c:if>
																	</c:forEach>
																</c:if>
																<c:if test="${tsCount == 0 && not empty origSubmittedAt}">
																	<c:set var="fallbackOrigLate" value="${origLateMap[sub.id]}" />
																	<div class="history-entry">
																		<div class="history-entry-header">
																			<span class="badge badge-xs badge-assignment">Initial Submission</span>
																			<span class="badge badge-xs ${fallbackOrigLate ? 'badge-danger' : 'badge-ontime'}">
																				${fallbackOrigLate ? 'Late' : 'On Time'}
																			</span>
																			<span class="xsmall js-dt-sec">${origSubmittedAt}</span>
																		</div>
																	</div>
																	<c:if test="${hasResubmission && not empty sub.submittedAt}">
																		<c:set var="fallbackResubLate" value="${resubLateMap[sub.id]}" />
																		<div class="history-entry">
																			<div class="history-entry-header">
																				<span class="badge badge-xs badge-material">Resubmission</span>
																				<span class="badge badge-xs ${fallbackResubLate ? 'badge-danger' : 'badge-ontime'}">
																					${fallbackResubLate ? 'Late' : 'On Time'}
																				</span>
																				<span class="xsmall js-dt-sec">${sub.submittedAt}</span>
																			</div>
																		</div>
																	</c:if>
																</c:if>
															</div>
														</div>
													</div>

													<c:set var="cwTotalStr" value="${not empty cw.totalMarks ? cw.totalMarks.stripTrailingZeros().toPlainString() : '100'}" />
													<c:choose>
														<c:when test="${course.classStatus == 'archived'}">
															<div class="mt-12 muted xsmall">
																<c:choose>
																	<c:when test="${not empty sub.marks}">
																		Grade: <strong>${sub.marks.stripTrailingZeros().toPlainString()}/${cwTotalStr}</strong>
																		<c:if test="${not empty sub.feedback}"> &bull; <c:out value="${sub.feedback}" /></c:if>
																	</c:when>
																	<c:otherwise>Grading is disabled while this class is archived.</c:otherwise>
																</c:choose>
															</div>
														</c:when>
														<c:otherwise>
															<c:choose>
																<c:when test="${not empty sub.marks}">
																	<div id="workGradeSaved-${sub.id}" class="work-grade-saved mt-16">
																		<div class="work-grade-summary">
																			<span class="muted xsmall">Marks:</span>
																			<strong>${sub.marks.stripTrailingZeros().toPlainString()}<span class="muted xsmall">/${cwTotalStr}</span></strong>
																			<c:if test="${not empty sub.feedback}">
																				<div class="muted xsmall mt-4">Feedback: <c:out value="${sub.feedback}" /></div>
																			</c:if>
																		</div>
																		<div class="work-done-row mt-12">
																			<button type="button" class="btn btn-sm btn-outline work-done-btn">Done</button>
																			<div class="ann-menu-wrap">
																				<button type="button" class="kebab-btn ann-kebab-btn"
																					onclick="toggleStreamMenu(event, 'workGradeMenu-${sub.id}')"
																					title="Grade options" aria-label="Grade options">&#8942;</button>
																				<div id="workGradeMenu-${sub.id}" class="class-dropdown ann-dropdown hidden">
																					<button type="button" class="class-dropdown-item"
																						onclick="openWorkGradeEdit(${sub.id})">Edit</button>
																				</div>
																			</div>
																		</div>
																	</div>
																	<form id="workGradeEditForm-${sub.id}"
																		action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${sub.id}"
																		method="post" class="form-stack mt-16 hidden">
																		<input type="hidden" name="redirectUrl"
																			value="/courses/${course.id}/classwork/${cw.id}?view=work&status=${statusFilter}<c:if test='${not empty fromSource}'>&from=${fromSource}</c:if>#sub-${sub.id}">
																		<input type="hidden" name="status" value="graded">
																		<input id="workMarkInput-${sub.id}" type="number" step="0.01" min="0"
																			max="${cwTotalStr}"
																			name="marks"
																			value="${sub.marks.stripTrailingZeros().toPlainString()}"
																			data-saved-marks="${sub.marks.stripTrailingZeros().toPlainString()}"
																			placeholder="Marks / ${cwTotalStr}"
																			required>
																		<input id="workFeedbackInput-${sub.id}" type="text" name="feedback"
																			value="<c:out value='${sub.feedback}'/>"
																			data-saved-feedback="<c:out value='${sub.feedback}'/>"
																			placeholder="Feedback to student...">
																		<div class="btn-group">
																			<button type="submit" class="btn btn-sm btn-primary">Save Grade</button>
																			<button type="button" class="btn btn-sm btn-ghost"
																				onclick="cancelWorkGradeEdit(${sub.id})">Cancel</button>
																		</div>
																	</form>
																</c:when>
																<c:otherwise>
																	<form
																		action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${sub.id}"
																		method="post" class="form-stack mt-16">
																		<input type="hidden" name="redirectUrl"
																			value="/courses/${course.id}/classwork/${cw.id}?view=work&status=${statusFilter}<c:if test='${not empty fromSource}'>&from=${fromSource}</c:if>#sub-${sub.id}">
																		<input type="hidden" name="status" value="graded">
																		<input type="number" step="0.01" min="0"
																			max="${cwTotalStr}"
																			name="marks" value=""
																			placeholder="Marks / ${cwTotalStr}"
																			required>
																		<input type="text" name="feedback"
																			value="<c:out value='${sub.feedback}'/>"
																			placeholder="Feedback to student...">
																		<button type="submit" class="btn btn-sm btn-primary">Save
																			Grade</button>
																	</form>
																</c:otherwise>
															</c:choose>
														</c:otherwise>
													</c:choose>
												</div>
											</c:if>
										</c:forEach>
									</div>
								</c:otherwise>
							</c:choose>
						</div>
					</div>
				</c:when>
				<c:otherwise>
					<div class="detail-layout ${cw.type == 'material' || isTeacher ? 'detail-layout-full' : ''}">
				<!-- Left: Classwork Instructions & Class Comments -->
				<div class="detail-main">
					<div class="card mb-20">
						<div class="form-row-between">
							<div class="badge-inline-group">
								<span class="badge badge-${cw.type}">${cw.type == 'material' ? 'Material' : (cw.type == 'question' ? 'Question' : 'Assignment')}</span>
								<c:if test="${cw.type == 'question'}">
									<span class="badge badge-question">${cw.questionType == 'multiple_choice' ? 'Multiple choice' : 'Short answer'}</span>
								</c:if>
								<c:if test="${not empty cw.topic}">
									<span class="badge"><c:out value="${cw.topic.name}" /></span>
								</c:if>
							</div>
							<c:if test="${isTeacher && course.classStatus != 'archived'}">
								<div class="btn-group">
									<button type="button" class="btn btn-sm btn-outline"
										onclick="toggleModal('editCwModal')">Edit</button>
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/delete"
										method="post"
										onsubmit="return confirm('Delete this classwork?');">
										<button type="submit" class="btn btn-sm btn-danger">Delete</button>
									</form>
								</div>
							</c:if>
						</div>

						<h1 class="mt-12">
							<c:out value="${cw.title}" />
						</h1>
						<div class="post-author mt-12 mb-16">
							<c:choose>
								<c:when test="${not empty cw.createdBy.profileImage}">
									<img
										src="${pageContext.request.contextPath}${cw.createdBy.profileImage}"
										alt="${cw.createdBy.fullName}" class="avatar-img sm">
								</c:when>
								<c:otherwise>
									<span class="avatar-circle sm">${cw.createdBy.fullName.substring(0,1).toUpperCase()}</span>
								</c:otherwise>
							</c:choose>
							<div class="muted small">
								Posted by <strong><c:out
										value="${cw.createdBy.fullName}" /></strong>
								<c:if test="${not empty cw.totalMarks}"> • <strong>${cw.totalMarks}
										points</strong>
								</c:if>
								<c:if test="${not empty cw.dueDate}"> • Due: <span class="js-dt">${cw.dueDate}</span><c:if test="${cw.type != 'material' && !cw.lateSubmissionAllowed}"> • <span class="badge badge-danger badge-xs">Late submissions not allowed</span></c:if></c:if>
							</div>
						</div>

						<hr class="divider">
						<div class="muted xsmall mb-4">
							<c:choose>
								<c:when test="${cw.type == 'material'}">Lesson &amp; Material Content</c:when>
								<c:when test="${cw.type == 'question'}">Question Details</c:when>
								<c:otherwise>Instructions</c:otherwise>
							</c:choose>
						</div>
						<c:choose>
							<c:when test="${not empty cw.description}">
								<p class="pre-wrap cw-detail-text"><c:out value="${cw.description}" /></p>
							</c:when>
							<c:otherwise>
								<p class="muted small cw-detail-text">No additional description provided.</p>
							</c:otherwise>
						</c:choose>

						<c:if test="${cw.type == 'question' && cw.questionType == 'multiple_choice' && not empty cw.optionList}">
							<div class="mt-16">
								<div class="muted xsmall mb-4">Options</div>
								<ul class="cw-q-view-options">
									<c:forEach var="opt" items="${cw.optionList}">
										<li class="cw-q-view-option-row">
											<span class="cw-q-mc-radio" aria-hidden="true"></span>
											<span class="small"><c:out value="${opt}" /></span>
										</li>
									</c:forEach>
								</ul>
							</div>
						</c:if>

						<c:if test="${not empty cw.files}">
							<div class="mt-16">
								<div class="muted xsmall mb-4">
									<c:choose>
										<c:when test="${cw.type == 'material'}">Uploaded Files &amp; Lessons (${cw.files.size()})</c:when>
										<c:when test="${cw.type == 'question'}">Reference Files (${cw.files.size()})</c:when>
										<c:otherwise>Attached Files (${cw.files.size()})</c:otherwise>
									</c:choose>
								</div>
								<div class="attachment-list">
									<c:forEach var="f" items="${cw.files}">
										<c:choose>
											<c:when test="${course.classStatus == 'archived'}">
												<span class="attachment-chip is-disabled" aria-disabled="true"
													title="File access is disabled while this class is archived"><jsp:include
														page="fragments/file_icon.jsp" /> <c:out
														value="${f.fileName}" /> (Archived)</span>
											</c:when>
											<c:otherwise>
												<a href="${pageContext.request.contextPath}${f.fileUrl}"
													target="_blank" class="attachment-chip"><jsp:include
														page="fragments/file_icon.jsp" /> <c:out
														value="${f.fileName}" /> </a>
											</c:otherwise>
										</c:choose>
									</c:forEach>
								</div>
							</div>
						</c:if>
					</div>

					<!-- Class Comments on Classwork -->
					<div class="card">
						<h4>Class Comments (${comments.size()})</h4>
						<c:choose>
							<c:when test="${empty comments}">
								<p class="muted small mt-8">No comments yet. Start the discussion below.</p>
							</c:when>
							<c:otherwise>
								<c:forEach var="cmt" items="${comments}">
									<div class="comment-item">
										<div class="comment-author-wrap">
											<c:choose>
												<c:when test="${not empty cmt.user.profileImage}">
													<img
														src="${pageContext.request.contextPath}${cmt.user.profileImage}"
														alt="${cmt.user.fullName}" class="avatar-img sm">
												</c:when>
												<c:otherwise>
													<span class="avatar-circle sm">${cmt.user.fullName.substring(0,1).toUpperCase()}</span>
												</c:otherwise>
											</c:choose>
											<div class="comment-body-wrap">
												<strong><c:out value="${cmt.user.fullName}" /></strong> <span
													class="muted xsmall js-dt">${cmt.createdAt}</span>
												<div class="comment-text">
													<c:out value="${cmt.content}" />
												</div>
											</div>
										</div>
										<c:if
											test="${course.classStatus != 'archived' && (isTeacher || cmt.user.id == sessionScope.loggedInUser.id)}">
											<form
												action="${pageContext.request.contextPath}/courses/${course.id}/comments/${cmt.id}/delete"
												method="post">
												<input type="hidden" name="redirectUrl"
													value="/courses/${course.id}/classwork/${cw.id}">
												<button type="submit" class="btn btn-xs btn-ghost">&times;</button>
											</form>
										</c:if>
									</div>
								</c:forEach>
							</c:otherwise>
						</c:choose>

						<c:choose>
							<c:when test="${course.classStatus == 'archived'}">
								<p class="muted small mt-12">Comments are disabled because this class is archived.</p>
							</c:when>
							<c:when test="${membership.isMuted}">
								<p class="muted small mt-12">You are muted by your teacher and cannot post comments.</p>
							</c:when>
							<c:otherwise>
								<form
									action="${pageContext.request.contextPath}/courses/${course.id}/comments/add"
									method="post" class="comment-form mt-12">
									<input type="hidden" name="targetType" value="classwork">
									<input type="hidden" name="targetId" value="${cw.id}"> <input
										type="hidden" name="redirectUrl"
										value="/courses/${course.id}/classwork/${cw.id}"> <input
										type="text" name="content" required
										placeholder="Add a class comment...">
									<button type="submit" class="btn btn-sm btn-primary">Post</button>
								</form>
							</c:otherwise>
						</c:choose>
					</div>
				</div>

				<!-- Right: Student Submission Box (omitted for Materials and Teacher View Instructions) -->
				<c:if test="${cw.type != 'material' && !isTeacher}">
				<div class="detail-sidebar">
							<c:set var="isSubmitted" value="${not empty mySubmission && mySubmission.status != 'draft'}" />
							<c:set var="isUnsubmittedState" value="${not empty mySubmission && mySubmission.status == 'draft' && not empty mySubmission.firstSubmittedAt}" />
							<c:set var="isGradedState" value="${not empty mySubmission && (mySubmission.status == 'graded' || not empty mySubmission.marks)}" />
							<div class="card">
								<div class="form-row-between">
									<h3>${cw.type == 'question' ? 'Your Answer' : 'Your Work'}</h3>
									<div class="badge-inline-group">
										<c:choose>
											<c:when test="${!isSubmitted}">
												<c:choose>
													<c:when test="${isUnsubmittedState}">
														<span class="badge">Unsubmitted</span>
														<c:if test="${isLocked}">
															<span class="badge badge-danger">Closed</span>
														</c:if>
													</c:when>
													<c:when test="${isLocked}">
														<span class="badge badge-danger">Missing (Closed)</span>
													</c:when>
													<c:when test="${isPastDue}">
														<span class="badge badge-danger">Missing</span>
													</c:when>
													<c:otherwise>
														<span class="badge">${not empty mySubmission ? 'Draft Saved' : 'Assigned'}</span>
													</c:otherwise>
												</c:choose>
											</c:when>
											<c:otherwise>
												<span class="badge ${mySubmission.status == 'late' ? 'badge-danger' : ''}">${mySubmission.status}</span>
												<c:if test="${mySubmission.status != 'late' && mySubmission.isLate}">
													<span class="badge badge-danger">Late</span>
												</c:if>
											</c:otherwise>
										</c:choose>
									</div>
								</div>

								<c:if
									test="${not empty mySubmission && not empty mySubmission.marks}">
									<c:set var="studentTotalStr" value="${not empty cw.totalMarks ? cw.totalMarks.stripTrailingZeros().toPlainString() : '100'}" />
									<div class="grade-box">
										Grade: <strong>${mySubmission.marks.stripTrailingZeros().toPlainString()}<span class="grades-mark-max">/${studentTotalStr}</span></strong>
										<c:if test="${not empty mySubmission.feedback}">
											<div class="small mt-4">
												Feedback:
												<c:out value="${mySubmission.feedback}" />
											</div>
										</c:if>
									</div>
								</c:if>

								<c:if
									test="${not empty mySubmission && not empty mySubmission.files}">
									<div class="attachment-list mb-16">
										<c:forEach var="sf" items="${mySubmission.files}">
											<a href="${pageContext.request.contextPath}${sf.fileUrl}"
												target="_blank" class="attachment-chip"><jsp:include page="fragments/file_icon.jsp" /> <c:out
													value="${sf.fileName}" />
											</a>
										</c:forEach>
									</div>
								</c:if>

								<c:choose>
									<c:when test="${isSubmitted}">
										<c:if test="${not empty mySubmission.comment}">
											<div class="submitted-note-box mt-12">
												<div class="muted xsmall mb-4">Your submitted note / answer</div>
												<p class="small pre-wrap"><c:out value="${mySubmission.comment}" /></p>
											</div>
										</c:if>
										<c:choose>
											<c:when test="${course.classStatus == 'archived'}">
												<div class="alert alert-error mt-12">
													This class is archived. Submissions and edits are disabled.
												</div>
											</c:when>
											<c:when test="${membership.isMuted}">
												<div class="alert alert-error mt-12">
													You have been muted by your teacher and cannot resubmit or modify submissions in this class.
												</div>
											</c:when>
											<c:when test="${isGradedState}">
												<p class="muted small mt-12">
													This submission has been graded and cannot be unsubmitted.
												</p>
											</c:when>
											<c:when test="${isLocked}">
												<div class="alert alert-error mt-12">
													Due date has passed and late submissions are not allowed, so this submission is locked.
												</div>
											</c:when>
											<c:otherwise>
												<button type="button" id="unsubmitTriggerBtn"
													class="btn btn-outline btn-block mt-12"
													onclick="toggleModal('unsubmitConfirmModal')">
													Unsubmit
												</button>
											</c:otherwise>
										</c:choose>
									</c:when>
									<c:when test="${course.classStatus == 'archived'}">
										<c:if test="${not empty mySubmission && not empty mySubmission.comment}">
											<div class="submitted-note-box mt-12">
												<div class="muted xsmall mb-4">Your saved draft / answer</div>
												<p class="small pre-wrap"><c:out value="${mySubmission.comment}" /></p>
											</div>
										</c:if>
										<div class="alert alert-error mt-12">
											This class is archived. Submissions and edits are disabled.
										</div>
									</c:when>
									<c:when test="${membership.isMuted}">
										<c:if test="${not empty mySubmission && not empty mySubmission.comment}">
											<div class="submitted-note-box mt-12">
												<div class="muted xsmall mb-4">Your saved draft / answer</div>
												<p class="small pre-wrap"><c:out value="${mySubmission.comment}" /></p>
											</div>
										</c:if>
										<div class="alert alert-error mt-12">
											You have been muted by your teacher and cannot submit or resubmit work in this class.
										</div>
									</c:when>
									<c:when test="${isLocked}">
										<div class="alert alert-error mt-12">
											Due date has passed. Late submissions are not allowed for this assignment.
										</div>
									</c:when>
									<c:otherwise>
										<c:if test="${isPastDue}">
											<div class="late-notice mt-12 small">
												Due date has passed. Submitting now will be marked as <strong>Late</strong>.
											</div>
										</c:if>
										<c:if test="${isUnsubmittedState}">
											<p class="muted xsmall mt-12">Update your files or answer below, then click <strong>Resubmit</strong> to turn in again.</p>
										</c:if>
										<form id="studentSubmissionForm"
											action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/submit"
											method="post" enctype="multipart/form-data"
											class="form-stack mt-12">
											<div class="form-group">
												<label for="studentSubmissionFilePicker">Upload Files</label>
												<div class="multi-upload-box">
													<input type="file" id="studentSubmissionFiles"
														name="attachments" multiple class="hidden">
													<input type="file" id="studentSubmissionFilePicker"
														multiple class="hidden"
														onchange="handleSubmissionFilesAdded(this)">
													<input type="file" id="studentSubmissionReplacePicker"
														class="hidden"
														onchange="handleSubmissionFileReplaced(this)">
													<div class="multi-upload-actions">
														<button type="button" class="btn btn-sm btn-outline"
															onclick="openSubmissionFilePicker()">
															+ Add Files
														</button>
														<span id="selectedFilesCount" class="muted xsmall">Select one or more files</span>
													</div>
													<div id="selectedFilesList" class="selected-files-list hidden"></div>
												</div>
											</div>
											<c:if test="${not empty mySubmission && not empty mySubmission.files}">
												<div class="remove-files-box">
													<span class="muted xsmall">Uploaded files (${mySubmission.files.size()}) — remove or replace before submitting:</span>
													<c:forEach var="sf" items="${mySubmission.files}">
														<div class="uploaded-file-manage-row" id="saved-file-row-${sf.id}">
															<label class="audience-member-row saved-file-label">
																<input type="checkbox" name="removeFileIds" value="${sf.id}"
																	id="remove-saved-cb-${sf.id}"
																	onchange="onToggleSavedFileRemove(${sf.id}, this.checked)">
																<span class="xsmall" id="saved-file-name-${sf.id}">Remove <c:out value="${sf.fileName}" /></span>
															</label>
															<button type="button" class="btn btn-xs btn-ghost"
																onclick="replaceSavedSubmissionFile(${sf.id})">Replace</button>
														</div>
													</c:forEach>
												</div>
											</c:if>
											<div class="form-group">
												<c:choose>
													<c:when test="${cw.type == 'question' && cw.questionType == 'multiple_choice' && not empty cw.optionList}">
														<label>Select Your Answer</label>
														<div class="cw-q-student-options">
															<c:forEach var="opt" items="${cw.optionList}">
																<label class="cw-q-student-opt-row">
																	<input type="radio" name="comment"
																		value="<c:out value='${opt}'/>"
																		${mySubmission.comment == opt ? 'checked' : ''} required>
																	<span class="small"><c:out value="${opt}" /></span>
																</label>
															</c:forEach>
														</div>
													</c:when>
													<c:otherwise>
														<label>${cw.type == 'question' ? 'Your Answer' : 'Private Note / Answer'}</label>
														<textarea name="comment" rows="3"
															placeholder="${cw.type == 'question' ? 'Type your answer...' : 'Add your answer or private comment...'}"><c:out
																value="${mySubmission.comment}" /></textarea>
													</c:otherwise>
												</c:choose>
											</div>
											<div class="student-work-actions">
												<button type="submit" name="submitAction" value="edit"
													class="btn btn-outline btn-block">
													${not empty mySubmission ? 'Save Edit' : 'Save Draft'}
												</button>
												<button type="submit" name="submitAction" value="submit"
													class="btn btn-primary btn-block">
													${isUnsubmittedState ? 'Resubmit' : 'Submit'}
												</button>
											</div>
										</form>
									</c:otherwise>
								</c:choose>
							</div>
				</div>
				</c:if>
			</div>
				</c:otherwise>
			</c:choose>
		</main>
	</div>

	<!-- Student Unsubmit Confirmation Modal -->
	<c:if test="${!isTeacher && course.classStatus != 'archived' && !membership.isMuted && not empty mySubmission && mySubmission.status != 'draft' && mySubmission.status != 'graded' && empty mySubmission.marks && !isLocked}">
		<div id="unsubmitConfirmModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Unsubmit Assignment?</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('unsubmitConfirmModal')">&times;</button>
				</div>
				<p class="small">Are you sure you want to unsubmit this assignment to edit or add files? Don't forget to resubmit once you are done.</p>
				<c:if test="${isPastDue}">
					<div class="late-notice mt-12 small">
						The due date has passed. If you unsubmit and resubmit, your resubmission will be marked as <strong>Late</strong>.
					</div>
				</c:if>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/unsubmit"
					method="post" class="modal-actions mt-16">
					<button type="button" class="btn btn-ghost"
						onclick="toggleModal('unsubmitConfirmModal')">No</button>
					<button type="submit" class="btn btn-primary">Yes</button>
				</form>
			</div>
		</div>
	</c:if>

	<!-- Edit Classwork Modal -->
	<c:if test="${isTeacher && course.classStatus != 'archived'}">
		<div id="editCwModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3 id="editCwModalTitle">Edit ${cw.type == 'material' ? 'Material' : (cw.type == 'question' ? 'Question' : 'Assignment')}</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('editCwModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/edit"
					method="post" enctype="multipart/form-data" class="form-stack">
					<div class="form-group">
						<label>Type</label> <select name="type"
							onchange="onEditClassworkTypeChange(this.value)">
							<option value="assignment"
								${cw.type == 'assignment' ? 'selected' : ''}>Assignment</option>
							<option value="material"
								${cw.type == 'material' ? 'selected' : ''}>Material</option>
							<option value="question"
								${cw.type == 'question' ? 'selected' : ''}>Question</option>
						</select>
					</div>
					<div class="form-group">
						<label>Title *</label> <input type="text" name="title" required
							value="<c:out value='${cw.title}'/>">
					</div>
					<div class="form-group">
						<label>Description</label>
						<textarea name="description" rows="4"><c:out
								value="${cw.description}" /></textarea>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Topic</label> <select name="topicId">
								<option value="">No Topic</option>
								<c:forEach var="t" items="${topics}">
									<option value="${t.id}"
										${not empty cw.topic && cw.topic.id == t.id ? 'selected' : ''}>
										<c:out value="${t.name}" />
									</option>
								</c:forEach>
							</select>
						</div>
						<div id="editTotalMarksGroup"
							class="form-group ${cw.type == 'material' ? 'hidden' : ''}">
							<label for="editTotalMarksInput">Total Marks (max 100)</label>
							<input id="editTotalMarksInput" type="number" step="0.01" min="0"
								max="100" name="totalMarks" value="${cw.totalMarks}"
								${cw.type == 'material' ? 'disabled' : ''}>
						</div>
					</div>
					<div id="editDueRow" class="form-row-2 ${cw.type == 'material' ? 'hidden' : ''}">
						<div id="editDueDateGroup"
							class="form-group ${cw.type == 'material' ? 'hidden' : ''}">
							<label for="editDueDateInput">Due Date</label>
							<input id="editDueDateInput" type="datetime-local"
								name="dueDate" value="${cwDTO.dueDate}"
								${cw.type == 'material' ? 'disabled' : ''}>
						</div>
						<div id="editLatePolicyGroup"
							class="form-group ${cw.type == 'material' ? 'hidden' : ''}">
							<label for="editLatePolicySelect">Late Submissions</label>
							<select id="editLatePolicySelect" name="allowLateSubmission"
								${cw.type == 'material' ? 'disabled' : ''}>
								<option value="true" ${cw.lateSubmissionAllowed ? 'selected' : ''}>Allow late submissions</option>
								<option value="false" ${!cw.lateSubmissionAllowed ? 'selected' : ''}>Do not allow late submissions</option>
							</select>
						</div>
					</div>
					<c:if test="${not empty cw.files}">
						<div class="form-group">
							<label>Current Attachments</label>
							<div class="saved-files-edit-list">
								<c:forEach var="ef" items="${cw.files}">
									<div class="saved-file-edit-row">
										<a href="${pageContext.request.contextPath}${ef.fileUrl}"
											target="_blank" class="saved-file-edit-link">
											<jsp:include page="fragments/file_icon.jsp" />
											<span class="saved-file-edit-name"><c:out value="${ef.fileName}" /></span>
										</a>
										<label class="saved-file-remove-toggle">
											<input type="checkbox" name="removeFileIds" value="${ef.id}"
												onchange="toggleSavedEditFileRemoval(this)">
											<span class="saved-file-remove-label">Remove</span>
										</label>
									</div>
								</c:forEach>
							</div>
						</div>
					</c:if>
					<div class="form-group cw-attach-group">
						<label>Upload Files (multiple allowed)</label>
						<input type="file" id="editCwAttachPicker" class="cw-sr-file-input"
							multiple tabindex="-1"
							onchange="addClassworkStagedFiles('editCw', this)">
						<input type="file" id="editCwAttachFiles" name="attachments"
							class="cw-sr-file-input" multiple tabindex="-1">
						<div class="cw-q-attach-tools">
							<label for="editCwAttachPicker" class="cw-q-attach-btn"
								role="button" tabindex="0"
								onkeydown="if(event.key==='Enter'||event.key===' '){event.preventDefault();openClassworkAttachPicker('editCw');}">
								<span class="cw-q-attach-circle" aria-hidden="true">
									<svg viewBox="0 0 24 24" width="20" height="20" fill="none"
										stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
										stroke-linejoin="round">
										<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
										<polyline points="17 8 12 3 7 8"></polyline>
										<line x1="12" y1="3" x2="12" y2="15"></line>
									</svg>
								</span>
								<span class="cw-q-attach-label">Upload</span>
							</label>
						</div>
						<div id="editCwAttachedList" class="selected-files-list hidden"></div>
					</div>
					<div id="editQuestionSettingsGroup"
						class="form-stack ${cw.type != 'question' ? 'hidden' : ''}">
						<div class="form-group">
							<label>Question type</label> <select name="questionType"
								onchange="onEditQuestionTypeChange(this.value)">
								<option value="short_answer"
									${cw.questionType != 'multiple_choice' ? 'selected' : ''}>Short
									answer</option>
								<option value="multiple_choice"
									${cw.questionType == 'multiple_choice' ? 'selected' : ''}>Multiple
									choice</option>
							</select>
						</div>
						<div id="editQuestionOptionsPanel"
							class="cw-q-mc-panel ${cw.questionType != 'multiple_choice' ? 'hidden' : ''}">
							<div class="cw-q-mc-label muted xsmall">Answer options</div>
							<div id="editQuestionOptionsList" class="cw-q-mc-list">
								<c:choose>
									<c:when test="${not empty cw.optionList}">
										<c:forEach var="opt" items="${cw.optionList}">
											<div class="cw-q-mc-row">
												<span class="cw-q-mc-radio" aria-hidden="true"></span>
												<input type="text" name="questionOptionsList"
													value="<c:out value='${opt}'/>" placeholder="Option">
												<button type="button" class="btn btn-xs btn-ghost"
													onclick="removeQuestionOptionRow(this)" title="Remove option">&times;</button>
											</div>
										</c:forEach>
									</c:when>
									<c:otherwise>
										<div class="cw-q-mc-row">
											<span class="cw-q-mc-radio" aria-hidden="true"></span>
											<input type="text" name="questionOptionsList" placeholder="Option 1">
											<button type="button" class="btn btn-xs btn-ghost"
												onclick="removeQuestionOptionRow(this)" title="Remove option">&times;</button>
										</div>
										<div class="cw-q-mc-row">
											<span class="cw-q-mc-radio" aria-hidden="true"></span>
											<input type="text" name="questionOptionsList" placeholder="Option 2">
											<button type="button" class="btn btn-xs btn-ghost"
												onclick="removeQuestionOptionRow(this)" title="Remove option">&times;</button>
										</div>
									</c:otherwise>
								</c:choose>
							</div>
							<button type="button" class="btn btn-xs btn-outline mt-8"
								onclick="addQuestionOptionRow('editQuestionOptionsList')">+ Add option</button>
						</div>
					</div>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('editCwModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Save
							Changes</button>
					</div>
				</form>
			</div>
		</div>
	</c:if>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>