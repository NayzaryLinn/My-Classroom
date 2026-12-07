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
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261207_3">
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
									<a href="${pageContext.request.contextPath}${f.fileUrl}"
										target="_blank" class="attachment-chip"><jsp:include page="fragments/file_icon.jsp" /> <c:out
											value="${f.fileName}" />
									</a>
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
													<c:choose>
														<c:when test="${not empty stSub && not empty stSub.marks}">
															<strong>${stSub.marks}</strong><c:if
																test="${not empty cw.totalMarks}"> / ${cw.totalMarks}</c:if>
														</c:when>
														<c:otherwise>
															<span class="muted">___</span><c:if
																test="${not empty cw.totalMarks}">
																<span class="muted xsmall"> / ${cw.totalMarks}</span>
															</c:if>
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
									<input type="hidden" name="view" value="work"> <select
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
										<option value="returned"
											${statusFilter == 'returned' ? 'selected' : ''}>Returned</option>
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

													<div class="submission-summary-meta mt-12">
														<div class="submission-meta-row">
															<span class="muted xsmall">Original submission:</span>
															<span class="xsmall"><span class="js-dt-sec">${origSubmittedAt}</span></span>
															<span class="badge badge-xs ${origWasLate ? 'badge-danger' : 'badge-ontime'}">${origWasLate ? 'Late' : 'On Time'}</span>
														</div>
														<c:if test="${hasResubmission}">
															<div class="submission-meta-row">
																<span class="muted xsmall">Latest resubmission:</span>
																<span class="xsmall"><span class="js-dt-sec">${sub.submittedAt}</span></span>
																<span class="badge badge-xs ${sub.isLate ? 'badge-danger' : 'badge-ontime'}">${sub.isLate ? 'Late' : 'On Time'}</span>
															</div>
														</c:if>
														<c:if test="${not empty sub.lastEditedAt}">
															<div class="submission-meta-row">
																<span class="muted xsmall">Last edited:</span>
																<span class="xsmall"><span class="js-dt-sec">${sub.lastEditedAt}</span></span>
															</div>
														</c:if>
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
														<button type="button" class="btn btn-xs btn-outline"
															onclick="toggleElement('history-work-${sub.id}')">
															Submission &amp; Edit History (${not empty subHistory ? subHistory.size() : 1})
														</button>
														<div id="history-work-${sub.id}" class="history-panel hidden mt-8">
															<div class="history-timeline">
																<c:choose>
																	<c:when test="${not empty subHistory}">
																		<c:forEach var="hist" items="${subHistory}">
																			<div class="history-entry">
																				<div class="history-entry-header">
																					<span class="badge badge-xs ${hist.actionType == 'edited' ? 'badge-material' : 'badge-assignment'}">
																						<c:choose>
																							<c:when test="${hist.actionType == 'submitted'}">Original Submission</c:when>
																							<c:when test="${hist.actionType == 'resubmitted'}">Resubmitted</c:when>
																							<c:when test="${hist.details == 'Unsubmitted assignment to edit'}">Unsubmitted</c:when>
																							<c:otherwise>Edited</c:otherwise>
																						</c:choose>
																					</span>
																					<c:if test="${hist.actionType != 'edited'}">
																						<span class="badge badge-xs ${hist.isLate ? 'badge-danger' : 'badge-ontime'}">
																							${hist.isLate ? 'Late' : 'On Time'}
																						</span>
																					</c:if>
																					<span class="muted xsmall js-dt-sec">${hist.actionAt}</span>
																				</div>
																				<c:if test="${not empty hist.details}">
																					<div class="xsmall mt-4"><c:out value="${hist.details}" /></div>
																				</c:if>
																				<c:if test="${not empty hist.fileNames}">
																					<div class="muted xsmall mt-4">Files: <c:out value="${hist.fileNames}" /></div>
																				</c:if>
																				<c:if test="${not empty hist.commentSnapshot}">
																					<div class="history-comment-snippet xsmall mt-4">Note: "<c:out value="${hist.commentSnapshot}" />"</div>
																				</c:if>
																			</div>
																		</c:forEach>
																	</c:when>
																	<c:otherwise>
																		<div class="history-entry">
																			<div class="history-entry-header">
																				<span class="badge badge-xs badge-assignment">Original Submission</span>
																				<span class="badge badge-xs ${origWasLate ? 'badge-danger' : 'badge-ontime'}">${origWasLate ? 'Late' : 'On Time'}</span>
																				<span class="muted xsmall js-dt-sec">${origSubmittedAt}</span>
																			</div>
																		</div>
																	</c:otherwise>
																</c:choose>
															</div>
														</div>
													</div>

													<form
														action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${sub.id}"
														method="post" class="form-stack mt-16">
														<input type="hidden" name="redirectUrl"
															value="/courses/${course.id}/classwork/${cw.id}?view=work&status=${statusFilter}<c:if test='${not empty fromSource}'>&from=${fromSource}</c:if>">
														<div class="form-row-2">
															<input type="number" step="0.01" min="0"
																<c:if test="${not empty cw.totalMarks}">max="${cw.totalMarks}"</c:if>
																name="marks" value="${sub.marks}"
																placeholder="Marks<c:if test='${not empty cw.totalMarks}'> / ${cw.totalMarks}</c:if>"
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
														<button type="submit" class="btn btn-sm btn-primary">Save
															Grade</button>
													</form>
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
					<div class="detail-layout ${cw.type == 'material' ? 'detail-layout-full' : ''}">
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
							<c:if test="${isTeacher}">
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

						<c:if test="${isTeacher && cw.type == 'question'}">
							<div class="badge-inline-group mt-12">
								<span class="badge">${cw.peerReplyAllowed ? 'Students can reply to each other' : 'Peer replies disabled'}</span>
								<span class="badge">${cw.editAnswerAllowed ? 'Students can edit answer' : 'Answer editing disabled'}</span>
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
										<a href="${pageContext.request.contextPath}${f.fileUrl}"
											target="_blank" class="attachment-chip"><jsp:include page="fragments/file_icon.jsp" /> <c:out
												value="${f.fileName}" />
										</a>
									</c:forEach>
								</div>
							</div>
						</c:if>
					</div>

					<!-- Class Comments on Classwork -->
					<div class="card">
						<h4>Class Comments</h4>
						<c:choose>
							<c:when test="${!isTeacher && cw.type == 'question' && !cw.peerReplyAllowed}">
								<p class="muted small mt-8">Class replies are disabled by your teacher for this question.</p>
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
											<div>
												<strong><c:out value="${cmt.user.fullName}" /></strong> <span
													class="muted xsmall js-dt">${cmt.createdAt}</span>
												<div>
													<c:out value="${cmt.content}" />
												</div>
											</div>
										</div>
										<c:if
											test="${isTeacher || cmt.user.id == sessionScope.loggedInUser.id}">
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

								<c:if test="${!membership.isMuted}">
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
								</c:if>
							</c:otherwise>
						</c:choose>
					</div>
				</div>

				<!-- Right: Student Submission Box OR Teacher Grading Panel (omitted for Materials) -->
				<c:if test="${cw.type != 'material'}">
				<div class="detail-sidebar">
					<c:choose>

						<c:when test="${!isTeacher}">
							<c:set var="isSubmitted" value="${not empty mySubmission && mySubmission.status != 'draft'}" />
							<c:set var="isUnsubmittedState" value="${not empty mySubmission && mySubmission.status == 'draft' && not empty mySubmission.firstSubmittedAt}" />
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
									<div class="grade-box">
										Grade: <strong>${mySubmission.marks}</strong>
										<c:if test="${not empty cw.totalMarks}"> / ${cw.totalMarks}</c:if>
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
											<c:when test="${isLocked}">
												<div class="alert alert-error mt-12">
													Due date has passed and late submissions are not allowed, so this submission is locked.
												</div>
											</c:when>
											<c:when test="${cw.type == 'question' && !cw.editAnswerAllowed}">
												<p class="muted xsmall mt-12">Your answer has been submitted. Editing answers is disabled for this question.</p>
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
						</c:when>

						<c:otherwise>
							<div class="card">
								<div class="form-row-between">
									<h3>${cw.type == 'question' ? 'Student Responses' : 'Student Submissions'} (${submissions.size()})</h3>
									<a href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work<c:if test='${not empty fromSource}'>&from=${fromSource}</c:if><c:if test='${not empty param.topicId}'>&topicId=${param.topicId}</c:if>"
										class="small-link">Review Work</a>
								</div>
								<c:choose>
									<c:when test="${empty submissions}">
										<p class="muted small mt-8">No students have turned in work
											yet.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="sub" items="${submissions}">
											<c:set var="sideHistory" value="${submissionHistoryMap[sub.id]}" />
											<c:set var="sideOrigAt" value="${not empty sub.firstSubmittedAt ? sub.firstSubmittedAt : sub.submittedAt}" />
											<c:set var="sideOrigLate" value="${not empty sub.firstSubmittedAt ? sub.firstSubmittedLate : (sub.isLate || sub.status == 'late')}" />
											<c:set var="sideHasResub" value="${sub.submissionCount > 1 || (not empty sub.firstSubmittedAt && sub.submittedAt != sub.firstSubmittedAt)}" />
											<div class="submission-card">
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
														<strong><c:out value="${sub.student.fullName}" /></strong>
													</div>
													<div class="badge-inline-group">
														<span class="badge ${sub.status == 'late' ? 'badge-danger' : ''}">${sub.status}</span>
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
												<div class="submission-summary-meta mt-8">
													<div class="submission-meta-row">
														<span class="muted xsmall">Original:</span>
														<span class="xsmall js-dt-sec">${sideOrigAt}</span>
														<span class="badge badge-xs ${sideOrigLate ? 'badge-danger' : 'badge-ontime'}">${sideOrigLate ? 'Late' : 'On Time'}</span>
													</div>
													<c:if test="${sideHasResub}">
														<div class="submission-meta-row">
															<span class="muted xsmall">Resubmitted:</span>
															<span class="xsmall js-dt-sec">${sub.submittedAt}</span>
															<span class="badge badge-xs ${sub.isLate ? 'badge-danger' : 'badge-ontime'}">${sub.isLate ? 'Late' : 'On Time'}</span>
														</div>
													</c:if>
													<c:if test="${not empty sub.lastEditedAt}">
														<div class="submission-meta-row">
															<span class="muted xsmall">Last edited:</span>
															<span class="xsmall js-dt-sec">${sub.lastEditedAt}</span>
														</div>
													</c:if>
												</div>
												<c:if test="${not empty sub.comment}">
													<p class="small mt-4">
														<c:out value="${sub.comment}" />
													</p>
												</c:if>
												<c:forEach var="sf" items="${sub.files}">
													<a href="${pageContext.request.contextPath}${sf.fileUrl}"
														target="_blank" class="attachment-chip"><jsp:include page="fragments/file_icon.jsp" /> <c:out
															value="${sf.fileName}" />
													</a>
												</c:forEach>

												<div class="mt-8">
													<button type="button" class="btn btn-xs btn-outline"
														onclick="toggleElement('history-side-${sub.id}')">
														Submission &amp; Edit History (${not empty sideHistory ? sideHistory.size() : 1})
													</button>
													<div id="history-side-${sub.id}" class="history-panel hidden mt-8">
														<div class="history-timeline">
															<c:choose>
																<c:when test="${not empty sideHistory}">
																	<c:forEach var="sh" items="${sideHistory}">
																		<div class="history-entry">
																			<div class="history-entry-header">
																				<span class="badge badge-xs ${sh.actionType == 'edited' ? 'badge-material' : 'badge-assignment'}">
																					<c:choose>
																						<c:when test="${sh.actionType == 'submitted'}">Original Submission</c:when>
																						<c:when test="${sh.actionType == 'resubmitted'}">Resubmitted</c:when>
																						<c:when test="${sh.details == 'Unsubmitted assignment to edit'}">Unsubmitted</c:when>
																						<c:otherwise>Edited</c:otherwise>
																					</c:choose>
																				</span>
																				<c:if test="${sh.actionType != 'edited'}">
																					<span class="badge badge-xs ${sh.isLate ? 'badge-danger' : 'badge-ontime'}">
																						${sh.isLate ? 'Late' : 'On Time'}
																					</span>
																				</c:if>
																				<span class="muted xsmall js-dt-sec">${sh.actionAt}</span>
																			</div>
																			<c:if test="${not empty sh.details}">
																				<div class="xsmall mt-4"><c:out value="${sh.details}" /></div>
																			</c:if>
																			<c:if test="${not empty sh.fileNames}">
																				<div class="muted xsmall mt-4">Files: <c:out value="${sh.fileNames}" /></div>
																			</c:if>
																		</div>
																	</c:forEach>
																</c:when>
																<c:otherwise>
																	<div class="history-entry">
																		<div class="history-entry-header">
																			<span class="badge badge-xs badge-assignment">Original Submission</span>
																			<span class="badge badge-xs ${sideOrigLate ? 'badge-danger' : 'badge-ontime'}">${sideOrigLate ? 'Late' : 'On Time'}</span>
																			<span class="muted xsmall js-dt-sec">${sideOrigAt}</span>
																		</div>
																	</div>
																</c:otherwise>
															</c:choose>
														</div>
													</div>
												</div>

												<form
													action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${sub.id}"
													method="post" class="form-stack mt-12">
													<div class="form-row-2">
														<input type="number" step="0.01" min="0"
															<c:if test="${not empty cw.totalMarks}">max="${cw.totalMarks}"</c:if>
															name="marks" value="${sub.marks}"
															placeholder="Marks<c:if test='${not empty cw.totalMarks}'> / ${cw.totalMarks}</c:if>"
															required>
														<select name="status">
															<option value="graded"
																${sub.status == 'graded' ? 'selected' : ''}>Graded</option>
															<option value="returned"
																${sub.status == 'returned' ? 'selected' : ''}>Returned</option>
														</select>
													</div>
													<input type="text" name="feedback"
														value="<c:out value='${sub.feedback}'/>"
														placeholder="Feedback to student...">
													<button type="submit" class="btn btn-sm btn-primary">Save
														Grade</button>
												</form>
											</div>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</c:otherwise>
					</c:choose>
				</div>
				</c:if>
			</div>
				</c:otherwise>
			</c:choose>
		</main>
	</div>

	<!-- Student Unsubmit Confirmation Modal -->
	<c:if test="${!isTeacher && not empty mySubmission && mySubmission.status != 'draft' && !isLocked}">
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
	<c:if test="${isTeacher}">
		<div id="editCwModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Edit Classwork</h3>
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
						<div class="form-group">
							<label>Total Marks</label> <input type="number" step="0.01"
								name="totalMarks" value="${cw.totalMarks}">
						</div>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Due Date</label> <input type="datetime-local"
								name="dueDate" value="${cwDTO.dueDate}">
						</div>
						<div id="editLatePolicyGroup"
							class="form-group ${cw.type == 'material' ? 'hidden' : ''}">
							<label>Late Submissions</label> <select name="allowLateSubmission">
								<option value="true" ${cw.lateSubmissionAllowed ? 'selected' : ''}>Allow late submissions</option>
								<option value="false" ${!cw.lateSubmissionAllowed ? 'selected' : ''}>Do not allow late submissions</option>
							</select>
						</div>
					</div>
					<div class="form-group">
						<label>Add More Attachments</label> <input type="file"
							name="attachments" multiple>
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
						<div class="cw-q-side-checks">
							<label class="cw-q-check-row">
								<input type="checkbox" name="allowPeerReply" value="true"
									${cw.peerReplyAllowed ? 'checked' : ''}>
								<span class="small">Students can reply to each other</span>
							</label>
							<label class="cw-q-check-row">
								<input type="checkbox" name="allowEditAnswer" value="true"
									${cw.editAnswerAllowed ? 'checked' : ''}>
								<span class="small">Students can edit answer</span>
							</label>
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

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261207_3"></script>
</body>
</html>