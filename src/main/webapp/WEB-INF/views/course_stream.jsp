<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${course.courseName}" /> - MyClassroom</title>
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

			<!-- Archived Status Banner -->
			<c:if test="${course.classStatus == 'archived'}">
				<div class="archived-notice-bar mb-20">
					<div>
						<strong>This class is archived.</strong> <span class="small">All
							students, announcements, classwork, and grades are preserved.</span>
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
			<div class="stream-banner"
				<c:if test="${not empty course.classImage}">
                 style="background-image: linear-gradient(rgba(78, 58, 54, 0.56), rgba(78, 58, 54, 0.74)), url('${pageContext.request.contextPath}${course.classImage}'); background-size: cover; background-position: center;"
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
							<button type="submit" class="btn btn-sm btn-light">
								${course.classStatus == 'active' ? 'Archive Class' : 'Restore Class'}
							</button>
						</form>
						<button type="button" class="btn btn-sm btn-light"
							onclick="toggleModal('editCourseModal')">&#9881; Class
							Settings</button>
					</div>
				</c:if>
			</div>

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
						<c:if test="${!membership.isMuted}">
							<button type="button" id="newAnnouncementBtn"
								class="btn btn-primary" onclick="openAnnouncementModal()">+
								New Announcement</button>
						</c:if>
					</div>

					<c:if test="${membership.isMuted}">
						<div class="alert alert-error mb-20">You have been muted by
							your teacher and cannot publish announcements or comments.</div>
					</c:if>

					<c:choose>
						<c:when test="${empty announcements}">
							<div class="empty-state">
								<h3>No announcements yet</h3>
								<p>Be the first to publish an announcement to the class
									stream.</p>
							</div>
						</c:when>
						<c:otherwise>
							<c:forEach var="ann" items="${announcements}">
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
														<c:if test="${isTeacher && ann.restricted}">
															<span class="badge">Restricted
																(${ann.allowedUserIds.size()})</span>
														</c:if>
													</div>
													<div class="muted xsmall js-dt">${ann.createdAt}</div>
												</div>
											</div>
											<c:if
												test="${isTeacher || ann.postedBy.id == sessionScope.loggedInUser.id}">
												<div class="ann-menu-wrap">
													<button type="button" class="kebab-btn ann-kebab-btn"
														onclick="toggleAnnMenu(event, ${ann.id})"
														title="Announcement options"
														aria-label="Announcement options">&#8942;</button>
													<div id="annMenu-${ann.id}"
														class="class-dropdown ann-dropdown hidden">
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
														<a href="${pageContext.request.contextPath}${f.fileUrl}"
															target="_blank" class="attachment-chip"> &#128206; <c:out
																value="${f.fileName}" />
														</a>
													</c:forEach>
												</div>
											</c:if>
										</div>

										<form id="edit-ann-${ann.id}"
											action="${pageContext.request.contextPath}/courses/${course.id}/announcements/${ann.id}/edit"
											method="post" class="form-stack hidden mt-12">
											<input type="text" name="title"
												value="<c:out value='${ann.title}'/>" required>
											<textarea name="content" rows="3" required><c:out
													value="${ann.content}" /></textarea>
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
											<span>${annCommentCount} class ${annCommentCount == 1 ? 'comment' : 'comments'}</span>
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
																	class="js-dt">${cmt.createdAt}</span></span>
															</div>
															<div class="comment-text">
																<c:out value="${cmt.content}" />
															</div>
														</div>
													</div>
													<c:if
														test="${isTeacher || cmt.user.id == sessionScope.loggedInUser.id}">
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

										<c:if test="${!membership.isMuted}">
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
										</c:if>
									</div>
								</div>
							</c:forEach>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</main>
	</div>

	<!-- New Announcement Modal (Post) -->
	<c:if test="${!membership.isMuted}">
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
						<div class="audience-box">
							<label class="audience-label">Who can see this
								announcement</label>
							<div class="audience-options">
								<label class="audience-radio"> <input type="radio"
									name="visibility" value="all" checked
									onchange="toggleAudiencePicker(false)"> Everyone in
									class
								</label> <label class="audience-radio"> <input type="radio"
									name="visibility" value="selected"
									onchange="toggleAudiencePicker(true)"> Select specific
									people
								</label>
							</div>
							<div id="announcementAudiencePicker"
								class="audience-picker hidden">
								<div class="audience-picker-actions">
									<span class="muted xsmall">Checked people can see this
										announcement; unchecked cannot.</span>
									<div class="btn-group">
										<button type="button" class="btn btn-xs btn-ghost"
											onclick="setAllAudienceCheckboxes(true)">Select All</button>
										<button type="button" class="btn btn-xs btn-ghost"
											onclick="setAllAudienceCheckboxes(false)">Clear All</button>
									</div>
								</div>
								<div class="audience-list">
									<c:set var="hasOtherMembers" value="false" />
									<c:forEach var="m" items="${courseMembers}">
										<c:if test="${m.user.id != sessionScope.loggedInUser.id}">
											<c:set var="hasOtherMembers" value="true" />
											<label class="audience-member-row"> <input
												type="checkbox" name="allowedUserIds" value="${m.user.id}"
												checked> <span><c:out
														value="${m.user.fullName}" /></span> <span class="badge">${m.memberRole}</span>
											</label>
										</c:if>
									</c:forEach>
									<c:if test="${!hasOtherMembers}">
										<p class="muted xsmall">No other members in this class
											yet.</p>
									</c:if>
								</div>
							</div>
						</div>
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
	<c:if test="${isTeacher}">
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

				<hr class="divider">
				<div class="form-stack">
					<form
						action="${pageContext.request.contextPath}/courses/${course.id}/archive"
						method="post">
						<button type="submit" class="btn btn-outline btn-block">
							${course.classStatus == 'active' ? 'Archive Class' : 'Restore Class to Active'}
						</button>
					</form>

					<c:if test="${membership.isOwner}">
						<form
							action="${pageContext.request.contextPath}/courses/${course.id}/delete"
							method="post"
							onsubmit="return confirm('Delete this class and all data permanently?');">
							<button type="submit" class="btn btn-danger btn-block">Delete
								Class Permanently</button>
						</form>
					</c:if>
				</div>
			</div>
		</div>
	</c:if>

	<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>