<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${course.courseName}" /> - MyClassroom</title>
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

			<!-- Archived Status Banner -->
			<c:if test="${course.classStatus == 'archived'}">
				<div class="archived-notice-bar mb-20">
					<div>
						<strong>This class is archived.</strong> <span class="small">This
							class is read-only. All students, announcements, classwork, comments, and grades are preserved.</span>
					</div>
					<c:if test="${isTeacher}">
						<form
							action="${pageContext.request.contextPath}/courses/${course.id}/archive"
							method="post">
							<input type="hidden" name="redirectTo"
								value="/courses/${course.id}/stream">
							<button type="submit" class="btn btn-sm btn-primary">Restore
								Class</button>
						</form>
					</c:if>
				</div>
			</c:if>

			<!-- Course Hero Banner -->
			<div class="stream-banner ${course.classStatus == 'archived' ? 'banner-archived' : ''}"
				<c:if test="${not empty course.classImage}">
                 style="background-image: linear-gradient(rgba(15, 23, 42, 0.56), rgba(15, 23, 42, 0.76)), url('${pageContext.request.contextPath}${course.classImage}'); background-size: cover; background-position: center;"
             </c:if>>
				<div>
					<h1>
						<c:out value="${course.courseName}" />
					</h1>
					<p>
						<c:out value="${course.section}" />
						<c:if test="${not empty course.subject}">• <c:out
								value="${course.subject}" />
						</c:if>
					</p>
					<p class="small">
						<c:out value="${course.description}" />
					</p>
				</div>
				<c:if test="${isTeacher}">
					<div class="btn-group">
						<form
							action="${pageContext.request.contextPath}/courses/${course.id}/archive"
							method="post"
							onsubmit="return confirm('${course.classStatus == 'active' ? 'Archive this class and move it to Archived Classes?' : 'Restore this class to active classes?'}');">
							<input type="hidden" name="redirectTo" value="/courses/${course.id}/stream">
							<button type="submit" class="btn btn-sm btn-light">
								${course.classStatus == 'active' ? 'Archive Class' : 'Restore Class'}
							</button>
						</form>
						<c:if test="${course.classStatus != 'archived'}">
							<button type="button" class="btn btn-sm btn-light"
								onclick="toggleModal('editCourseModal')">
								<svg viewBox="0 0 24 24" width="14" height="14" fill="none"
									stroke="currentColor" stroke-width="2" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<circle cx="12" cy="12" r="3"></circle>
									<path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
								</svg>
								Class Settings
							</button>
						</c:if>
					</div>
				</c:if>
			</div>

			<c:choose>
				<c:when test="${isMutedStudent || (!isTeacher && membership.isMuted)}">
					<div class="empty-state mt-16">
						<h3>Access Restricted</h3>
						<p>You have been muted by your teacher. You can no longer view course activities or perform actions in this class.</p>
						<div class="mt-16">
							<a href="${pageContext.request.contextPath}/dashboard" class="btn btn-sm btn-primary">Back to Classes</a>
						</div>
					</div>
				</c:when>
				<c:otherwise>
					<div class="stream-layout">
				<!-- Left Sidebar -->
				<div class="stream-sidebar">
					<c:if test="${isTeacher}">
						<c:set var="codeEnabled"
							value="${course.codeEnabled == null || course.codeEnabled}" />
						<div class="card mb-16 class-code-card">
							<div class="form-row-between">
								<span class="muted small">Class Code</span>
								<div class="class-menu-wrap">
									<button type="button" class="kebab-btn" id="classCodeMenuBtn"
										onclick="toggleClassCodeMenu(event)"
										title="Class management options"
										aria-label="Class management options" aria-expanded="false">&#8942;</button>
									<div id="classCodeDropdown" class="class-dropdown hidden">
										<button type="button" class="class-dropdown-item"
											<c:if test="${!codeEnabled}">disabled</c:if>
											onclick="copyInviteLink('${pageContext.request.contextPath}/courses/join?code=${course.courseCode}')">
											Copy Class Invite Link</button>
										<button type="button" class="class-dropdown-item"
											<c:if test="${!codeEnabled}">disabled</c:if>
											onclick="copyClassCode('${course.courseCode}')">Copy
											Class Code</button>
										<c:if test="${course.classStatus != 'archived'}">
											<form
												action="${pageContext.request.contextPath}/courses/${course.id}/regenerate-code"
												method="post"
												onsubmit="return confirm('Reset class code? The old code will stop working.');">
												<button type="submit" class="class-dropdown-item">Reset
													Class Code</button>
											</form>
											<form
												action="${pageContext.request.contextPath}/courses/${course.id}/toggle-code"
												method="post">
												<button type="submit"
													class="class-dropdown-item ${codeEnabled ? 'danger-item' : ''}">
													${codeEnabled ? 'Turn Off Class Code' : 'Turn On Class Code'}
												</button>
											</form>
										</c:if>
									</div>
								</div>
							</div>
							<c:choose>
								<c:when test="${codeEnabled}">
									<div class="class-code-display">
										<c:out value="${course.courseCode}" />
									</div>
								</c:when>
								<c:otherwise>
									<div class="class-code-disabled muted small mt-8">Class
										code is turned off</div>
								</c:otherwise>
							</c:choose>
							<div id="classCodeFeedback" class="muted xsmall mt-4 hidden"></div>
						</div>
					</c:if>

					<div class="card">
						<h4>Upcoming Classwork</h4>
						<c:choose>
							<c:when test="${empty upcomingClasswork}">
								<p class="muted small">Woohoo, no work due soon!</p>
							</c:when>
							<c:otherwise>
								<ul class="clean-list">
									<c:forEach var="cw" items="${upcomingClasswork}" end="4">
										<li><c:choose>
												<c:when test="${isTeacher}">
													<a
														href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?from=stream">
														<c:out value="${cw.title}" />
													</a>
												</c:when>
												<c:otherwise>
													<a
														href="${pageContext.request.contextPath}/todo?courseId=${course.id}&assignmentId=${cw.id}">
														<c:out value="${cw.title}" />
													</a>
												</c:otherwise>
											</c:choose>
											<div class="muted xsmall">
												<c:out value="${cw.type}" />
												<c:if test="${not empty cw.dueDate}"> • Due: <span class="js-dt">${cw.dueDate}</span></c:if>
											</div></li>
									</c:forEach>
								</ul>
							</c:otherwise>
						</c:choose>
						<c:choose>
							<c:when test="${isTeacher}">
								<a
									href="${pageContext.request.contextPath}/courses/${course.id}/classwork"
									class="small-link">View all</a>
							</c:when>
							<c:otherwise>
								<a
									href="${pageContext.request.contextPath}/todo?courseId=${course.id}"
									class="small-link">View all</a>
							</c:otherwise>
						</c:choose>
					</div>
				</div>

				<!-- Main Stream Feed -->
				<div class="stream-main">
					<div class="announcements-header mb-16">
						<h1></h1>
						<c:if test="${!membership.isMuted && course.classStatus != 'archived'}">
							<button type="button" id="newAnnouncementBtn"
								class="btn btn-primary" onclick="openAnnouncementModal()">+
								New Announcement</button>
						</c:if>
					</div>

					<c:if test="${membership.isMuted}">
						<div class="alert alert-error mb-20">You have been muted by
							your teacher and cannot submit assignments, publish announcements, or post comments.</div>
					</c:if>

					<c:choose>
						<c:when test="${empty streamFeed}">
							<div class="empty-state">
								<h3>No posts in stream yet</h3>
								<p>Announcements, assignments, and materials posted by your
									teacher will appear here.</p>
							</div>
						</c:when>
						<c:otherwise>
							<c:forEach var="item" items="${streamFeed}" varStatus="feedStatus">
								<c:choose>
									<c:when test="${item.announcementItem}">
										<c:set var="ann" value="${item.announcement}" />
										<c:set var="annCommentCount" value="0" />
										<c:forEach var="cmt" items="${allComments}">
											<c:if
												test="${cmt.targetType == 'announcement' && cmt.targetId == ann.id}">
												<c:set var="annCommentCount" value="${annCommentCount + 1}" />
											</c:if>
										</c:forEach>

										<div class="card announcement-card mb-20">
											<div class="announcement-card-top">
												<div class="post-header">
													<div class="post-author">
														<c:choose>
															<c:when test="${not empty ann.postedBy.profileImage}">
																<img
																	src="${pageContext.request.contextPath}${ann.postedBy.profileImage}"
																	alt="${ann.postedBy.fullName}" class="avatar-img">
															</c:when>
															<c:otherwise>
																<span class="avatar-circle">${ann.postedBy.fullName.substring(0,1).toUpperCase()}</span>
															</c:otherwise>
														</c:choose>
														<div>
															<div class="post-author-name-row">
																<strong><c:out value="${ann.postedBy.fullName}" /></strong>
																<c:if test="${isTeacher}">
																	<c:choose>
																		<c:when test="${ann.restricted}">
																			<span class="badge">Restricted (${fn:length(ann.allowedUserIds)})</span>
																		</c:when>
																		<c:otherwise>
																			<span class="badge">Everyone</span>
																		</c:otherwise>
																	</c:choose>
																</c:if>
															</div>
															<div class="muted xsmall">
																<span class="js-dt-stream">${ann.createdAt}</span>
																<c:if test="${not empty ann.updatedAt && ann.updatedAt != ann.createdAt}">
																	<span>(Edited <span class="js-dt-stream">${ann.updatedAt}</span>)</span>
																</c:if>
															</div>
														</div>
													</div>
													<c:if
														test="${course.classStatus != 'archived' && (isTeacher || ann.postedBy.id == sessionScope.loggedInUser.id)}">
														<div class="ann-menu-wrap">
															<button type="button" class="kebab-btn ann-kebab-btn stream-kebab-btn"
																onclick="toggleAnnMenu(event, ${ann.id})"
																title="Announcement options"
																aria-label="Announcement options">&#8942;</button>
															<div id="annMenu-${ann.id}"
																class="class-dropdown ann-dropdown hidden">
																<c:if test="${isTeacher}">
																	<form
																		action="${pageContext.request.contextPath}/courses/${course.id}/announcements/${ann.id}/move-to-top"
																		method="post">
																		<button type="submit" class="class-dropdown-item"
																			${feedStatus.first ? 'disabled' : ''}>Move to top</button>
																	</form>
																</c:if>
																<button type="button" class="class-dropdown-item"
																	onclick="openEditAnnouncement(${ann.id})">Edit</button>
																<form
																	action="${pageContext.request.contextPath}/courses/${course.id}/announcements/${ann.id}/delete"
																	method="post"
																	onsubmit="return confirm('Delete this announcement?');">
																	<button type="submit"
																		class="class-dropdown-item danger-item">Delete</button>
																</form>
															</div>
														</div>
													</c:if>
												</div>

												<div id="view-ann-${ann.id}" class="post-body">
													<c:if
														test="${not empty ann.title && ann.title != 'Class Announcement'}">
														<h4 class="announcement-title">
															<c:out value="${ann.title}" />
														</h4>
													</c:if>
													<p class="announcement-text"><c:out value="${ann.content}" /></p>
													<c:if test="${not empty ann.files}">
														<div class="attachment-list">
															<c:forEach var="f" items="${ann.files}">
																<c:choose>
																	<c:when test="${course.classStatus == 'archived'}">
																		<span class="attachment-chip is-disabled"
																			aria-disabled="true"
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
												</div>

												<form id="edit-ann-${ann.id}"
													action="${pageContext.request.contextPath}/courses/${course.id}/announcements/${ann.id}/edit"
													method="post" class="form-stack hidden mt-12">
													<c:if test="${isTeacher}">
														<c:set var="audiencePickerId" value="editAnnAudiencePicker-${ann.id}" scope="request" />
														<c:set var="audienceRestricted" value="${ann.restricted}" scope="request" />
														<c:set var="audienceAllowedUserIds" value="${ann.allowedUserIds}" scope="request" />
														<jsp:include page="fragments/announcement_audience_box.jsp" />
													</c:if>
													<div class="form-group">
														<label for="editAnnTitle-${ann.id}">Title</label>
														<input type="text" id="editAnnTitle-${ann.id}" name="title"
															value="<c:out value='${ann.title}'/>" required>
													</div>
													<div class="form-group">
														<label for="editAnnContent-${ann.id}">Content *</label>
														<textarea id="editAnnContent-${ann.id}" name="content" rows="3" required><c:out
																value="${ann.content}" /></textarea>
													</div>
													<div class="btn-group">
														<button type="submit" class="btn btn-sm btn-primary">Save</button>
														<button type="button" class="btn btn-sm btn-ghost"
															onclick="toggleElement('edit-ann-${ann.id}')">Cancel</button>
													</div>
												</form>
											</div>

											<div class="announcement-comments-area">
												<div class="comment-count-row">
													<svg class="comment-count-icon" viewBox="0 0 24 24"
														width="18" height="18" fill="none" stroke="currentColor"
														stroke-width="2" stroke-linecap="round"
														stroke-linejoin="round" aria-hidden="true">
														<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
														<circle cx="9" cy="7" r="4"></circle>
														<path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
														<path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
													</svg>
													<span>
														<c:choose>
															<c:when test="${annCommentCount == 0}">Add class comment</c:when>
															<c:when test="${annCommentCount == 1}">1 class comment</c:when>
															<c:otherwise>${annCommentCount} class comments</c:otherwise>
														</c:choose>
													</span>
												</div>

												<c:forEach var="cmt" items="${allComments}">
													<c:if
														test="${cmt.targetType == 'announcement' && cmt.targetId == ann.id}">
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
																	<div class="comment-meta-line">
																		<strong><c:out value="${cmt.user.fullName}" /></strong>
																		<span class="muted xsmall">&bull; <span
																			class="js-dt-stream">${cmt.createdAt}</span></span>
																	</div>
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
																	<button type="submit" class="btn btn-xs btn-ghost"
																		title="Delete comment">&times;</button>
																</form>
															</c:if>
														</div>
													</c:if>
												</c:forEach>

												<c:choose>
													<c:when test="${course.classStatus == 'archived'}">
														<p class="muted xsmall mt-8">Comments are disabled because this class is archived.</p>
													</c:when>
													<c:when test="${membership.isMuted}">
														<p class="muted xsmall mt-8">You are muted and cannot post comments.</p>
													</c:when>
													<c:otherwise>
														<form
															action="${pageContext.request.contextPath}/courses/${course.id}/comments/add"
															method="post" class="comment-form-pill">
														<input type="hidden" name="targetType" value="announcement">
														<input type="hidden" name="targetId" value="${ann.id}">
														<c:choose>
															<c:when
																test="${not empty sessionScope.loggedInUser.profileImage}">
																<img
																	src="${pageContext.request.contextPath}${sessionScope.loggedInUser.profileImage}"
																	alt="${sessionScope.loggedInUser.fullName}"
																	class="avatar-img sm">
															</c:when>
															<c:otherwise>
																<span class="avatar-circle sm">${sessionScope.loggedInUser.fullName.substring(0,1).toUpperCase()}</span>
															</c:otherwise>
														</c:choose>
														<input type="text" name="content" required
															class="comment-pill-input"
															placeholder="Add class comment...">
														<button type="submit" class="comment-send-btn"
															title="Send comment" aria-label="Send comment">
															<svg viewBox="0 0 24 24" width="20" height="20" fill="none"
																stroke="currentColor" stroke-width="1.8"
																stroke-linecap="round" stroke-linejoin="round"
																aria-hidden="true">
																<line x1="22" y1="2" x2="11" y2="13"></line>
																<polygon points="22 2 15 22 11 13 2 9 22 2"></polygon>
															</svg>
														</button>
													</form>
													</c:otherwise>
												</c:choose>
											</div>
										</div>
									</c:when>

									<c:otherwise>
										<!-- Assignment / Material / Question Card (Reference Image 1 layout) -->
										<c:set var="cw" value="${item.classwork}" />
										<c:set var="cwCommentCount" value="0" />
										<c:forEach var="cmt" items="${allComments}">
											<c:if
												test="${cmt.targetType == 'classwork' && cmt.targetId == cw.id}">
												<c:set var="cwCommentCount" value="${cwCommentCount + 1}" />
											</c:if>
										</c:forEach>

										<div class="card announcement-card stream-cw-card mb-16">
											<div class="stream-cw-row">
												<div class="stream-cw-header">
													<c:set var="materialArchivedLocked"
														value="${course.classStatus == 'archived' && cw.type == 'material'}" />
													<c:set var="cwStreamHref"
														value="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?from=stream" />
													<a
														href="${materialArchivedLocked ? '#archived-readonly' : cwStreamHref}"
														class="stream-cw-main-link ${materialArchivedLocked ? 'is-disabled' : ''}"
														<c:if test="${materialArchivedLocked}">tabindex="-1" aria-disabled="true" title="Material interaction is disabled while this class is archived" onclick="return false;"</c:if>>
														<span class="stream-cw-icon stream-cw-icon-${cw.type}" aria-hidden="true">
															<c:choose>
																<c:when test="${cw.type == 'material'}">
																	<svg viewBox="0 0 24 24" width="19" height="19" fill="none"
																		stroke="currentColor" stroke-width="1.9"
																		stroke-linecap="round" stroke-linejoin="round">
																		<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
																		<path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
																		<polyline points="12 2 12 9 14.5 7.5 17 9 17 2"></polyline>
																	</svg>
																</c:when>
																<c:when test="${cw.type == 'question'}">
																	<svg viewBox="0 0 24 24" width="19" height="19" fill="none"
																		stroke="currentColor" stroke-width="1.9"
																		stroke-linecap="round" stroke-linejoin="round">
																		<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
																		<path d="M9.5 9a2.5 2.5 0 0 1 5 0c0 1.5-2.5 2-2.5 3.5"></path>
																		<line x1="12" y1="15.5" x2="12.01" y2="15.5"></line>
																	</svg>
																</c:when>
																<c:otherwise>
																	<svg viewBox="0 0 24 24" width="19" height="19" fill="none"
																		stroke="currentColor" stroke-width="1.9"
																		stroke-linecap="round" stroke-linejoin="round">
																		<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
																		<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
																		<line x1="8" y1="11" x2="16" y2="11"></line>
																		<line x1="8" y1="15" x2="13" y2="15"></line>
																	</svg>
																</c:otherwise>
															</c:choose>
														</span>
														<span class="stream-cw-meta">
															<span class="stream-cw-headline">
																<c:choose>
																	<c:when test="${cw.type == 'material'}">
																		<c:out value="${cw.createdBy.fullName}" /> posted a new material: <c:out value="${cw.title}" />
																	</c:when>
																	<c:when test="${cw.type == 'question'}">
																		<c:out value="${cw.createdBy.fullName}" /> posted a new question: <c:out value="${cw.title}" />
																	</c:when>
																	<c:otherwise>
																		<c:out value="${cw.createdBy.fullName}" /> posted a new assignment: <c:out value="${cw.title}" />
																	</c:otherwise>
																</c:choose>
															</span>
															<span class="muted xsmall stream-cw-submeta">
																<span class="js-dt-stream">${cw.createdAt}</span>
																<c:if test="${cw.type == 'assignment' && not empty cw.dueDate}">
																	&bull; Due <span class="js-dt-stream">${cw.dueDate}</span>
																</c:if>
															</span>
														</span>
													</a>

													<div class="ann-menu-wrap">
														<button type="button" class="kebab-btn ann-kebab-btn stream-kebab-btn"
															onclick="toggleStreamMenu(event, 'cwMenu-${cw.id}')"
															title="Post options" aria-label="Post options">&#8942;</button>
														<div id="cwMenu-${cw.id}"
															class="class-dropdown ann-dropdown stream-cw-dropdown hidden">
															<c:if test="${isTeacher && course.classStatus != 'archived'}">
																<form
																	action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/move-to-top"
																	method="post">
																	<button type="submit" class="class-dropdown-item"
																		${feedStatus.first ? 'disabled' : ''}>Move to top</button>
																</form>
																<a
																	href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}?edit=true&from=stream"
																	class="class-dropdown-item">Edit</a>
															</c:if>
															<button type="button" class="class-dropdown-item"
																onclick="copyStreamItemLink('${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}', 'cwMenu-${cw.id}')">Copy link</button>
														</div>
													</div>
												</div>
												<c:if test="${not empty cw.files}">
													<div class="stream-cw-files">
														<c:forEach var="f" items="${cw.files}">
															<c:choose>
																<c:when test="${course.classStatus == 'archived'}">
																	<span class="attachment-chip is-disabled"
																		aria-disabled="true"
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
											</div>

											<c:if test="${cwCommentCount > 0 || cw.type == 'question'}">
												<div class="announcement-comments-area stream-cw-comments-area">
													<button type="button" class="comment-count-toggle"
														onclick="toggleElement('cw-comments-box-${cw.id}')">
														<svg class="comment-count-icon" viewBox="0 0 24 24"
															width="17" height="17" fill="none" stroke="currentColor"
															stroke-width="2" stroke-linecap="round"
															stroke-linejoin="round" aria-hidden="true">
															<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
														</svg>
														<span>
															<c:choose>
																<c:when test="${cwCommentCount == 0}">Add class comment</c:when>
																<c:when test="${cwCommentCount == 1}">1 class comment</c:when>
																<c:otherwise>${cwCommentCount} class comments</c:otherwise>
															</c:choose>
														</span>
													</button>

													<div id="cw-comments-box-${cw.id}"
														class="stream-cw-comments-box hidden">
														<c:forEach var="cmt" items="${allComments}">
															<c:if
																test="${cmt.targetType == 'classwork' && cmt.targetId == cw.id}">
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
																			<div class="comment-meta-line">
																				<strong><c:out value="${cmt.user.fullName}" /></strong>
																				<span class="muted xsmall">&bull; <span
																					class="js-dt-stream">${cmt.createdAt}</span></span>
																			</div>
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
																				value="/courses/${course.id}/stream">
																			<button type="submit" class="btn btn-xs btn-ghost"
																				title="Delete comment">&times;</button>
																		</form>
																	</c:if>
																</div>
															</c:if>
														</c:forEach>

														<c:choose>
															<c:when test="${course.classStatus == 'archived'}">
																<p class="muted xsmall mt-8">Comments are disabled because this class is archived.</p>
															</c:when>
															<c:when test="${membership.isMuted}">
																<p class="muted xsmall mt-8">You are muted and cannot post comments.</p>
															</c:when>
															<c:otherwise>
																<form
																	action="${pageContext.request.contextPath}/courses/${course.id}/comments/add"
																	method="post" class="comment-form-pill">
																	<input type="hidden" name="targetType" value="classwork">
																	<input type="hidden" name="targetId" value="${cw.id}">
																	<input type="hidden" name="redirectUrl"
																		value="/courses/${course.id}/stream">
																	<c:choose>
																		<c:when
																			test="${not empty sessionScope.loggedInUser.profileImage}">
																			<img
																				src="${pageContext.request.contextPath}${sessionScope.loggedInUser.profileImage}"
																				alt="${sessionScope.loggedInUser.fullName}"
																				class="avatar-img sm">
																		</c:when>
																		<c:otherwise>
																			<span class="avatar-circle sm">${sessionScope.loggedInUser.fullName.substring(0,1).toUpperCase()}</span>
																		</c:otherwise>
																	</c:choose>
																	<input type="text" name="content" required
																		class="comment-pill-input"
																		placeholder="Add class comment...">
																	<button type="submit" class="comment-send-btn"
																		title="Send comment" aria-label="Send comment">
																		<svg viewBox="0 0 24 24" width="20" height="20" fill="none"
																			stroke="currentColor" stroke-width="1.8"
																			stroke-linecap="round" stroke-linejoin="round"
																			aria-hidden="true">
																			<line x1="22" y1="2" x2="11" y2="13"></line>
																			<polygon points="22 2 15 22 11 13 2 9 22 2"></polygon>
																		</svg>
																	</button>
																</form>
															</c:otherwise>
														</c:choose>
													</div>
												</div>
											</c:if>
										</div>
									</c:otherwise>
								</c:choose>
							</c:forEach>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
				</c:otherwise>
			</c:choose>
		</main>
	</div>

	<!-- New Announcement Modal (Post) -->
	<c:if test="${!membership.isMuted && course.classStatus != 'archived'}">
		<div id="newAnnouncementModal" class="modal hidden">
			<div class="modal-content announce-modal-content">
				<div class="modal-header">
					<h3>Post</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('newAnnouncementModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/announcements/create"
					method="post" enctype="multipart/form-data" class="form-stack">
					<c:if test="${isTeacher}">
						<c:set var="audiencePickerId" value="announcementAudiencePicker" scope="request" />
						<c:set var="audienceRestricted" value="${false}" scope="request" />
						<c:set var="audienceAllowedUserIds" value="${null}" scope="request" />
						<jsp:include page="fragments/announcement_audience_box.jsp" />
					</c:if>

					<div class="announce-compose-box">
						<label class="announce-compose-label" for="newAnnouncementContent">Announce
							something to your class</label> <input type="text"
							id="newAnnouncementTitle" name="title"
							class="announce-title-input"
							placeholder="Announcement title (optional)">
						<textarea id="newAnnouncementContent" name="content" rows="4"
							required class="announce-textarea"
							placeholder="Write your announcement..."></textarea>
					</div>

					<input id="annFileInput" type="file" name="attachments" multiple
						class="hidden"
						onchange="updateSelectedFileNames(this, 'annSelectedFiles')">
					<div id="annSelectedFiles" class="muted xsmall hidden"></div>

					<div class="announce-modal-footer">
						<div class="announce-attach-actions">
							<label for="annFileInput" class="attach-circle-btn"
								title="Upload file attachment"
								aria-label="Upload file attachment"> <svg
									viewBox="0 0 24 24" width="18" height="18" fill="none"
									stroke="currentColor" stroke-width="2" stroke-linecap="round"
									stroke-linejoin="round" aria-hidden="true">
									<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
									<polyline points="17 8 12 3 7 8"></polyline>
									<line x1="12" y1="3" x2="12" y2="15"></line>
								</svg>
							</label>
						</div>
						<div class="btn-group">
							<button type="button" class="btn btn-ghost"
								onclick="toggleModal('newAnnouncementModal')">Cancel</button>
							<button type="submit" class="btn btn-primary announce-post-btn">Post</button>
						</div>
					</div>
				</form>
			</div>
		</div>
	</c:if>

	<!-- Class Settings Modal -->
	<c:if test="${isTeacher && course.classStatus != 'archived'}">
		<div id="editCourseModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Class Settings</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('editCourseModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/edit"
					method="post" enctype="multipart/form-data" class="form-stack">
					<div class="form-group">
						<label>Class Name *</label> <input type="text" name="courseName"
							required value="<c:out value='${course.courseName}'/>">
					</div>
					<div class="form-group">
						<label>Section</label> <input type="text" name="section"
							value="<c:out value='${course.section}'/>">
					</div>
					<div class="form-group">
						<label>Subject</label> <input type="text" name="subject"
							value="<c:out value='${course.subject}'/>">
					</div>
					<div class="form-group">
						<label>Description</label>
						<textarea name="description" rows="3"><c:out
								value="${course.description}" /></textarea>
					</div>
					<div class="form-group">
						<label>Class Banner Image (Upload from Device)</label>
						<c:if test="${not empty course.classImage}">
							<img id="classBannerPreview"
								src="${pageContext.request.contextPath}${course.classImage}"
								alt="Current Class Banner" class="class-banner-preview">
						</c:if>
						<c:if test="${empty course.classImage}">
							<img id="classBannerPreview" src="" alt="Preview"
								class="class-banner-preview hidden">
						</c:if>
						<input type="file" name="classImageFile" accept="image/*"
							onchange="previewBannerImage(this, 'classBannerPreview')">
					</div>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('editCourseModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Save
							Settings</button>
					</div>
				</form>
			</div>
		</div>
	</c:if>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>