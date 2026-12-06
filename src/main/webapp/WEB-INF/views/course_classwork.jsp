<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${course.courseName}" /> - Classwork</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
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

			<div class="toolbar">
				<h2>Classwork</h2>
				<c:if test="${isTeacher}">
					<div class="create-menu-wrap">
						<button type="button" id="createMenuBtn"
							class="btn btn-primary create-pill-btn"
							onclick="toggleCreateMenu(event)" aria-expanded="false">+
							Create</button>
						<div id="createDropdownMenu" class="create-dropdown hidden">
							<button type="button" class="create-dropdown-item"
								onclick="openClassworkFormModal('assignmentModal')">
								<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
									stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
									<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
									<line x1="8" y1="11" x2="16" y2="11"></line>
									<line x1="8" y1="15" x2="13" y2="15"></line>
								</svg>
								<span>Assignment</span>
							</button>
							<button type="button" class="create-dropdown-item"
								onclick="openClassworkFormModal('materialModal')">
								<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
									stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
									<path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
									<polyline points="12 2 12 9 14.5 7.5 17 9 17 2"></polyline>
								</svg>
								<span>Material</span>
							</button>
							<button type="button" class="create-dropdown-item"
								onclick="openClassworkFormModal('questionModal')">
								<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
									stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
									<path d="M9.5 9a2.5 2.5 0 0 1 5 0c0 1.5-2.5 2-2.5 3.5"></path>
									<line x1="12" y1="15.5" x2="12.01" y2="15.5"></line>
								</svg>
								<span>Question</span>
							</button>
							<button type="button" class="create-dropdown-item"
								onclick="openClassworkFormModal('reuseModal')">
								<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
									stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<polyline points="17 1 21 5 17 9"></polyline>
									<path d="M3 11V9a4 4 0 0 1 4-4h14"></path>
									<polyline points="7 23 3 19 7 15"></polyline>
									<path d="M21 13v2a4 4 0 0 1-4 4H3"></path>
								</svg>
								<span>Reuse post</span>
							</button>
							<div class="create-dropdown-divider"></div>
							<button type="button" class="create-dropdown-item"
								onclick="openTopicModal()">
								<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
									stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<rect x="3" y="4" width="18" height="16" rx="2"></rect>
									<line x1="7" y1="9" x2="7.01" y2="9"></line>
									<line x1="11" y1="9" x2="17" y2="9"></line>
									<line x1="7" y1="13" x2="7.01" y2="13"></line>
									<line x1="11" y1="13" x2="17" y2="13"></line>
									<line x1="7" y1="17" x2="7.01" y2="17"></line>
									<line x1="11" y1="17" x2="17" y2="17"></line>
								</svg>
								<span>Topic</span>
							</button>
						</div>
					</div>
				</c:if>
			</div>

			<c:set var="hasUntopicClasswork" value="false" />
			<c:forEach var="cwCheck" items="${classworkList}">
				<c:if test="${empty cwCheck.topic}">
					<c:set var="hasUntopicClasswork" value="true" />
				</c:if>
			</c:forEach>

			<div class="classwork-layout">
				<!-- Topics Sidebar (Most recent first) -->
				<div class="topics-sidebar card">
					<h4>Topics</h4>
					<ul class="clean-list">
						<li><a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork"
							class="${empty selectedTopicId ? 'fw-bold' : ''}">All Topics</a>
						</li>
						<c:forEach var="t" items="${topics}">
							<li class="topic-nav-row"><a
								href="${pageContext.request.contextPath}/courses/${course.id}/classwork?topicId=${t.id}"
								class="${selectedTopicId == t.id ? 'fw-bold' : ''}"> <c:out
										value="${empty t.name ? 'Untitled' : t.name}" />
							</a> <c:if test="${isTeacher}">
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/topics/${t.id}/delete"
										method="post"
										onsubmit="return confirm('Delete this topic? Classwork inside will become Untitled.');">
										<button type="submit" class="btn btn-xs btn-ghost">&times;</button>
									</form>
								</c:if></li>
						</c:forEach>
						<c:if test="${hasUntopicClasswork}">
							<li class="topic-nav-row"><a
								href="${pageContext.request.contextPath}/courses/${course.id}/classwork?topicId=-1"
								class="${selectedTopicId == -1 ? 'fw-bold' : ''}">Untitled</a></li>
						</c:if>
					</ul>
				</div>

				<!-- Classwork Items Grouped by Topic (Latest Topics First) -->
				<div class="classwork-main">
					<c:choose>
						<c:when test="${empty classworkList && empty topics}">
							<div class="empty-state">
								<h3>No classwork assigned yet</h3>
								<p>${isTeacher ? 'Click "+ Create" to post assignments, materials, questions, or topics for your students.' : 'Your teacher has not posted any classwork yet.'}</p>
							</div>
						</c:when>
						<c:otherwise>
							<!-- 1. Organized Topics (most recently created first) -->
							<c:forEach var="t" items="${topics}">
								<c:if test="${empty selectedTopicId || selectedTopicId == t.id}">
									<section class="topic-section mb-24">
										<div class="section-header-line topic-section-header">
											<h3>
												<c:out value="${empty t.name ? 'Untitled' : t.name}" />
											</h3>
											<c:if test="${isTeacher}">
												<form
													action="${pageContext.request.contextPath}/courses/${course.id}/topics/${t.id}/delete"
													method="post"
													onsubmit="return confirm('Delete this topic?');">
													<button type="submit" class="btn btn-xs btn-ghost"
														title="Delete topic">&times;</button>
												</form>
											</c:if>
										</div>

										<c:set var="topicItemCount" value="0" />
										<c:forEach var="cw" items="${classworkList}">
											<c:if test="${not empty cw.topic && cw.topic.id == t.id}">
												<c:set var="topicItemCount" value="${topicItemCount + 1}" />
												<div class="card mb-16 classwork-item">
													<div class="form-row-between">
														<div>
															<span class="badge badge-${cw.type}">${cw.type}</span>
															<c:if test="${isTeacher && cw.status != 'published'}">
																<span class="badge badge-danger">${cw.status}</span>
															</c:if>
															<a
																href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}<c:if test='${not empty selectedTopicId}'>?topicId=${selectedTopicId}</c:if>"
																class="cw-title-link"> <c:out value="${cw.title}" />
															</a>
														</div>
														<div class="muted small badge-inline-group">
															<span>
																<c:if test="${not empty cw.totalMarks}">${cw.totalMarks} pts • </c:if>
																<c:choose>
																	<c:when test="${not empty cw.dueDate}">Due <span class="js-dt">${cw.dueDate}</span><c:if test="${cw.type == 'assignment' && !cw.lateSubmissionAllowed}"> • <span class="badge badge-danger">No late submissions</span></c:if></c:when>
																	<c:otherwise>${cw.type == 'material' ? 'Posted' : 'No due date'}</c:otherwise>
																</c:choose>
															</span>
															<c:if test="${isTeacher && cw.type == 'assignment'}">
																<a href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work<c:if test='${not empty selectedTopicId}'>&topicId=${selectedTopicId}</c:if>"
																	class="btn btn-xs btn-outline">Review Work</a>
															</c:if>
														</div>
													</div>
													<c:if test="${not empty cw.description}">
														<p class="muted small mt-8 cw-desc-preview"><c:out value="${cw.description}" /></p>
													</c:if>
													<c:if test="${not empty cw.files}">
														<div class="attachment-list">
															<c:forEach var="f" items="${cw.files}">
																<a href="${pageContext.request.contextPath}${f.fileUrl}"
																	target="_blank" class="attachment-chip"> &#128206;
																	<c:out value="${f.fileName}" />
																</a>
															</c:forEach>
														</div>
													</c:if>
												</div>
											</c:if>
										</c:forEach>

										<c:if test="${topicItemCount == 0}">
											<p class="muted small">No classwork under this topic yet.</p>
										</c:if>
									</section>
								</c:if>
							</c:forEach>

							<!-- 2. Classwork without a topic -> displayed under "Untitled" -->
							<c:if
								test="${hasUntopicClasswork && (empty selectedTopicId || selectedTopicId == -1)}">
								<section class="topic-section mb-24">
									<div class="section-header-line topic-section-header">
										<h3>Untitled</h3>
									</div>
									<c:forEach var="cw" items="${classworkList}">
										<c:if test="${empty cw.topic}">
											<div class="card mb-16 classwork-item">
												<div class="form-row-between">
													<div>
														<span class="badge badge-${cw.type}">${cw.type}</span>
														<c:if test="${isTeacher && cw.status != 'published'}">
															<span class="badge badge-danger">${cw.status}</span>
														</c:if>
														<a
															href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}<c:if test='${not empty selectedTopicId}'>?topicId=${selectedTopicId}</c:if>"
															class="cw-title-link"> <c:out value="${cw.title}" />
														</a>
													</div>
													<div class="muted small badge-inline-group">
														<span>
															<c:if test="${not empty cw.totalMarks}">${cw.totalMarks} pts • </c:if>
															<c:choose>
																<c:when test="${not empty cw.dueDate}">Due <span class="js-dt">${cw.dueDate}</span><c:if test="${cw.type == 'assignment' && !cw.lateSubmissionAllowed}"> • <span class="badge badge-danger">No late submissions</span></c:if></c:when>
																<c:otherwise>${cw.type == 'material' ? 'Posted' : 'No due date'}</c:otherwise>
															</c:choose>
														</span>
														<c:if test="${isTeacher && cw.type == 'assignment'}">
															<a href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?view=work<c:if test='${not empty selectedTopicId}'>&topicId=${selectedTopicId}</c:if>"
																class="btn btn-xs btn-outline">Review Work</a>
														</c:if>
													</div>
												</div>
												<c:if test="${not empty cw.description}">
													<p class="muted small mt-8 cw-desc-preview"><c:out value="${cw.description}" /></p>
												</c:if>
												<c:if test="${not empty cw.files}">
													<div class="attachment-list">
														<c:forEach var="f" items="${cw.files}">
															<a href="${pageContext.request.contextPath}${f.fileUrl}"
																target="_blank" class="attachment-chip"> &#128206;
																<c:out value="${f.fileName}" />
															</a>
														</c:forEach>
													</div>
												</c:if>
											</div>
										</c:if>
									</c:forEach>
								</section>
							</c:if>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</main>
	</div>

	<!-- Teacher-only Modals -->
	<c:if test="${isTeacher}">
		<!-- Topic Modal -->
		<div id="topicModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Add Topic</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('topicModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/topics/create"
					method="post" class="form-stack">
					<div class="form-group">
						<label>Topic Name</label> <input type="text" name="name"
							placeholder="e.g., Week 1: Spring MVC (leave blank for Untitled)">
					</div>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('topicModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Add Topic</button>
					</div>
				</form>
			</div>
		</div>

		<!-- 1. Assignment Form Modal -->
		<div id="assignmentModal" class="modal hidden">
			<div class="modal-content announce-modal-content">
				<div class="modal-header">
					<h3>Create Assignment</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('assignmentModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/create"
					method="post" enctype="multipart/form-data" class="form-stack">
					<input type="hidden" name="type" value="assignment">
					<div class="form-group">
						<label>Assignment Title *</label> <input type="text" name="title"
							required placeholder="e.g., Assignment 1: Hibernate Mapping">
					</div>
					<div class="form-group">
						<label>Instructions (optional)</label>
						<textarea name="description" rows="4"
							placeholder="Instructions for your students..."></textarea>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Topic</label> <select name="topicId">
								<option value="">Untitled (No Topic)</option>
								<c:forEach var="t" items="${topics}">
									<option value="${t.id}"><c:out
											value="${empty t.name ? 'Untitled' : t.name}" /></option>
								</c:forEach>
							</select>
						</div>
						<div class="form-group">
							<label>Total Marks / Points</label> <input type="number"
								step="0.01" name="totalMarks" placeholder="100">
						</div>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Due Date &amp; Time (optional)</label> <input
								type="datetime-local" name="dueDate">
						</div>
						<div class="form-group">
							<label>Late Submissions</label> <select name="allowLateSubmission">
								<option value="true" selected>Allow late submissions</option>
								<option value="false">Do not allow late submissions</option>
							</select>
						</div>
					</div>
					<div class="form-group">
						<label>Upload Files</label> <input type="file" name="attachments"
							multiple>
					</div>
					<c:if test="${not empty reusableClasswork}">
						<div class="reuse-files-box">
							<label class="audience-label">Reuse files/lessons from
								your other courses (optional)</label>
							<div class="reuse-files-scroll">
								<c:set var="hasReusableFilesA" value="false" />
								<c:forEach var="rc" items="${reusableClasswork}">
									<c:forEach var="rf" items="${rc.files}">
										<c:set var="hasReusableFilesA" value="true" />
										<label class="audience-member-row"> <input
											type="checkbox" name="reusedFileIds" value="${rf.id}">
											<span><c:out value="${rf.fileName}" /></span> <span
											class="muted xsmall">(<c:out
													value="${rc.course.courseName}" /> • <c:out
													value="${rc.title}" />)
										</span>
										</label>
									</c:forEach>
								</c:forEach>
								<c:if test="${!hasReusableFilesA}">
									<p class="muted xsmall">No uploaded files found in your
										other courses.</p>
								</c:if>
							</div>
						</div>
					</c:if>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('assignmentModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Assign</button>
					</div>
				</form>
			</div>
		</div>

		<!-- 2. Material Form Modal -->
		<div id="materialModal" class="modal hidden">
			<div class="modal-content announce-modal-content">
				<div class="modal-header">
					<h3>Create Material</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('materialModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/create"
					method="post" enctype="multipart/form-data" class="form-stack">
					<input type="hidden" name="type" value="material">
					<div class="form-group">
						<label>Material Title *</label> <input type="text" name="title"
							required placeholder="e.g., Week 1 Lesson Slides & Notes">
					</div>
					<div class="form-group">
						<label>Description (optional)</label>
						<textarea name="description" rows="4"
							placeholder="Describe this lesson or study material..."></textarea>
					</div>
					<div class="form-group">
						<label>Topic</label> <select name="topicId">
							<option value="">Untitled (No Topic)</option>
							<c:forEach var="t" items="${topics}">
								<option value="${t.id}"><c:out
										value="${empty t.name ? 'Untitled' : t.name}" /></option>
							</c:forEach>
						</select>
					</div>
					<div class="form-group">
						<label>Upload Lesson Files / Attachments</label> <input
							type="file" name="attachments" multiple>
					</div>
					<c:if test="${not empty reusableClasswork}">
						<div class="reuse-files-box">
							<label class="audience-label">Reuse files/lessons from
								your other courses (optional)</label>
							<div class="reuse-files-scroll">
								<c:set var="hasReusableFilesM" value="false" />
								<c:forEach var="rc" items="${reusableClasswork}">
									<c:forEach var="rf" items="${rc.files}">
										<c:set var="hasReusableFilesM" value="true" />
										<label class="audience-member-row"> <input
											type="checkbox" name="reusedFileIds" value="${rf.id}">
											<span><c:out value="${rf.fileName}" /></span> <span
											class="muted xsmall">(<c:out
													value="${rc.course.courseName}" /> • <c:out
													value="${rc.title}" />)
										</span>
										</label>
									</c:forEach>
								</c:forEach>
								<c:if test="${!hasReusableFilesM}">
									<p class="muted xsmall">No uploaded files found in your
										other courses.</p>
								</c:if>
							</div>
						</div>
					</c:if>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('materialModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Post Material</button>
					</div>
				</form>
			</div>
		</div>

		<!-- 3. Question Form Modal -->
		<div id="questionModal" class="modal hidden">
			<div class="modal-content announce-modal-content">
				<div class="modal-header">
					<h3>Create Question</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('questionModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/create"
					method="post" enctype="multipart/form-data" class="form-stack">
					<input type="hidden" name="type" value="question">
					<div class="form-group">
						<label>Question *</label> <input type="text" name="title" required
							placeholder="Ask a question for your class...">
					</div>
					<div class="form-group">
						<label>Instructions / Details (optional)</label>
						<textarea name="description" rows="4"
							placeholder="Provide extra context or guidelines..."></textarea>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Topic</label> <select name="topicId">
								<option value="">Untitled (No Topic)</option>
								<c:forEach var="t" items="${topics}">
									<option value="${t.id}"><c:out
											value="${empty t.name ? 'Untitled' : t.name}" /></option>
								</c:forEach>
							</select>
						</div>
						<div class="form-group">
							<label>Points (optional)</label> <input type="number" step="0.01"
								name="totalMarks" placeholder="Ungraded">
						</div>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Due Date &amp; Time (optional)</label> <input
								type="datetime-local" name="dueDate">
						</div>
						<div class="form-group">
							<label>Late Submissions</label> <select name="allowLateSubmission">
								<option value="true" selected>Allow late submissions</option>
								<option value="false">Do not allow late submissions</option>
							</select>
						</div>
					</div>
					<div class="form-group">
						<label>Attachments (optional)</label> <input type="file"
							name="attachments" multiple>
					</div>
					<c:if test="${not empty reusableClasswork}">
						<div class="reuse-files-box">
							<label class="audience-label">Reuse files/lessons from
								your other courses (optional)</label>
							<div class="reuse-files-scroll">
								<c:set var="hasReusableFilesQ" value="false" />
								<c:forEach var="rc" items="${reusableClasswork}">
									<c:forEach var="rf" items="${rc.files}">
										<c:set var="hasReusableFilesQ" value="true" />
										<label class="audience-member-row"> <input
											type="checkbox" name="reusedFileIds" value="${rf.id}">
											<span><c:out value="${rf.fileName}" /></span> <span
											class="muted xsmall">(<c:out
													value="${rc.course.courseName}" /> • <c:out
													value="${rc.title}" />)
										</span>
										</label>
									</c:forEach>
								</c:forEach>
								<c:if test="${!hasReusableFilesQ}">
									<p class="muted xsmall">No uploaded files found in your
										other courses.</p>
								</c:if>
							</div>
						</div>
					</c:if>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('questionModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Ask Question</button>
					</div>
				</form>
			</div>
		</div>

		<!-- 4. Reuse Classwork Modal -->
		<div id="reuseModal" class="modal hidden">
			<div class="modal-content announce-modal-content">
				<div class="modal-header">
					<h3>Reuse Classwork from Other Courses</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('reuseModal')">&times;</button>
				</div>
				<c:choose>
					<c:when test="${empty reusableClasswork}">
						<div class="empty-state">
							<h4>No classwork from other courses yet</h4>
							<p class="muted small">Create assignments, materials, or
								questions in another class you teach to reuse them here.</p>
						</div>
						<div class="modal-actions mt-12">
							<button type="button" class="btn btn-ghost"
								onclick="toggleModal('reuseModal')">Close</button>
						</div>
					</c:when>
					<c:otherwise>
						<form
							action="${pageContext.request.contextPath}/courses/${course.id}/classwork/reuse"
							method="post" enctype="multipart/form-data" class="form-stack">
							<div class="form-group">
								<label>Select Classwork / Lesson to Reuse *</label>
								<div class="reuse-post-list">
									<c:forEach var="rc" items="${reusableClasswork}">
										<div class="reuse-post-item">
											<label class="reuse-post-radio-row"> <input
												type="radio" name="sourceClassworkId" value="${rc.id}"
												required onchange="onSelectReusePost(${rc.id})">
												<div class="reuse-post-meta">
													<div class="reuse-post-top">
														<span class="badge badge-${rc.type}">${rc.type}</span> <strong><c:out
																value="${rc.title}" /></strong>
													</div>
													<div class="muted xsmall">
														From:
														<c:out value="${rc.course.courseName}" />
														<c:if test="${not empty rc.topic}"> • Topic: <c:out
																value="${empty rc.topic.name ? 'Untitled' : rc.topic.name}" />
														</c:if>
														<c:if test="${not empty rc.files}"> • ${rc.files.size()} file(s)</c:if>
													</div>
												</div>
											</label>
											<c:if test="${not empty rc.files}">
												<div id="reuse-files-${rc.id}"
													class="reuse-item-files hidden">
													<div class="muted xsmall mb-4">Included files
														(uncheck any you don't want to copy):</div>
													<c:forEach var="rf" items="${rc.files}">
														<label class="audience-member-row"> <input
															type="checkbox" name="reusedFileIds" value="${rf.id}"
															disabled checked> <span>&#128206; <c:out
																	value="${rf.fileName}" /></span>
														</label>
													</c:forEach>
												</div>
											</c:if>
										</div>
									</c:forEach>
								</div>
							</div>

							<div class="form-group">
								<label>Target Topic in This Class</label> <select
									name="targetTopicId">
									<option value="">Untitled (No Topic)</option>
									<option value="-1">Match Original Topic (create if
										missing)</option>
									<c:forEach var="t" items="${topics}">
										<option value="${t.id}"><c:out
												value="${empty t.name ? 'Untitled' : t.name}" /></option>
									</c:forEach>
								</select>
							</div>

							<div class="form-group">
								<label>Upload Additional Files (optional)</label> <input
									type="file" name="attachments" multiple>
							</div>

							<div class="modal-actions">
								<button type="button" class="btn btn-ghost"
									onclick="toggleModal('reuseModal')">Cancel</button>
								<button type="submit" class="btn btn-primary">Reuse
									&amp; Post</button>
							</div>
						</form>
					</c:otherwise>
				</c:choose>
			</div>
		</div>
	</c:if>

	<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
