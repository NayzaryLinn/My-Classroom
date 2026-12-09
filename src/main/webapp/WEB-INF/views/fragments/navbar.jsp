<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<nav class="navbar">
	<div class="navbar-left">
		<c:if test="${hasSidebar}">
			<button type="button" class="icon-btn" id="sidebarToggleBtn"
				onclick="toggleSidebar()" title="Toggle Sidebar"
				aria-label="Toggle Sidebar">&#9776;</button>
		</c:if>

		<a href="${pageContext.request.contextPath}/dashboard" class="brand">
			<span class="brand-logo-wrap"> <jsp:include page="logo.jsp" />
		</span> <span class="brand-name">MyClassroom</span>
		</a>

		<c:if test="${not empty course}">
			<span class="nav-sep">/</span>
			<a
				href="${pageContext.request.contextPath}/courses/${course.id}/stream"
				class="nav-course-title"> <c:out value="${course.courseName}" />
			</a>
		</c:if>
	</div>

	<c:if test="${not empty course && (isTeacher || empty membership || !membership.isMuted)}">
		<div class="navbar-tabs">
			<a
				href="${pageContext.request.contextPath}/courses/${course.id}/stream"
				class="tab-link ${activeTab == 'stream' ? 'active' : ''}">Stream</a>
			<a
				href="${pageContext.request.contextPath}/courses/${course.id}/classwork"
				class="tab-link ${activeTab == 'classwork' ? 'active' : ''}">Classwork</a>
			<a
				href="${pageContext.request.contextPath}/courses/${course.id}/people"
				class="tab-link ${activeTab == 'people' ? 'active' : ''}">People</a>
			<c:if test="${isTeacher}">
				<a
					href="${pageContext.request.contextPath}/courses/${course.id}/grades"
					class="tab-link ${activeTab == 'grades' ? 'active' : ''}">Grades</a>
			</c:if>
		</div>
	</c:if>

	<div class="navbar-right">
		<c:if test="${empty course && activeNav == 'home'}">
			<!-- "+" Icon Menu next to User Profile (Dashboard Only) -->
			<div class="plus-menu-wrap">
				<button type="button" class="plus-icon-btn" id="plusMenuBtn"
					onclick="togglePlusMenu(event)" title="Create or join a class"
					aria-label="Create or join a class" aria-expanded="false">+</button>
				<div id="plusDropdownMenu" class="plus-dropdown hidden">
					<button type="button" class="plus-dropdown-item"
						onclick="openClassModal('joinModal')">
						<span class="plus-item-icon" aria-hidden="true">
							<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
								<path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"></path>
								<path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"></path>
							</svg>
						</span> <span>Join Class</span>
					</button>
					<button type="button" class="plus-dropdown-item"
						onclick="openClassModal('createModal')">
						<span class="plus-item-icon" aria-hidden="true">
							<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
								<line x1="12" y1="5" x2="12" y2="19"></line>
								<line x1="5" y1="12" x2="19" y2="12"></line>
							</svg>
						</span> <span>Create Class</span>
					</button>
				</div>
			</div>
		</c:if>

		<!-- Invitation Notifications Bell -->
		<div class="notif-menu-wrap">
			<button type="button" class="icon-btn notif-bell-btn" id="notifMenuBtn"
				onclick="toggleNotifMenu(event)" title="Notifications"
				aria-label="Notifications" aria-expanded="false">
				<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
					stroke="currentColor" stroke-width="1.9" stroke-linecap="round"
					stroke-linejoin="round" aria-hidden="true">
					<path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"></path>
					<path d="M13.73 21a2 2 0 0 1-3.46 0"></path>
				</svg>
				<c:if test="${not empty invitations}">
					<span class="notif-count-badge">${invitations.size()}</span>
				</c:if>
			</button>
			<div id="notifDropdownMenu" class="notif-dropdown hidden">
				<div class="notif-dropdown-header">
					<strong>Notifications</strong>
					<c:if test="${not empty invitations}">
						<span class="badge badge-xs">${invitations.size()}</span>
					</c:if>
				</div>
				<c:choose>
					<c:when test="${empty invitations}">
						<p class="muted xsmall notif-empty">No pending invitations.</p>
					</c:when>
					<c:otherwise>
						<div class="notif-list">
							<c:forEach var="inv" items="${invitations}">
								<div class="notif-item">
									<div class="notif-item-top">
										<span class="badge badge-xs ${inv.invitedRole == 'teacher' ? 'badge-assignment' : ''}">
											${inv.invitedRole == 'teacher' ? 'Co-Teacher Invitation' : 'Student Invitation'}
										</span>
										<span class="muted xsmall js-dt-stream">${inv.invitedAt}</span>
									</div>
									<div class="notif-course-name">
										<c:out value="${inv.course.courseName}" />
									</div>
									<c:if test="${not empty inv.course.section || not empty inv.course.subject}">
										<div class="muted xsmall">
											<c:out value="${inv.course.section}" />
											<c:if test="${not empty inv.course.section && not empty inv.course.subject}"> &bull; </c:if>
											<c:out value="${inv.course.subject}" />
										</div>
									</c:if>
									<div class="muted xsmall mt-4">
										Invited by <strong><c:out value="${inv.teacher.fullName}" /></strong>
									</div>
									<div class="notif-actions mt-8">
										<form
											action="${pageContext.request.contextPath}/invitations/${inv.id}/accept"
											method="post">
											<button type="submit" class="btn btn-xs btn-primary">Accept</button>
										</form>
										<form
											action="${pageContext.request.contextPath}/invitations/${inv.id}/reject"
											method="post">
											<button type="submit" class="btn btn-xs btn-outline">Decline</button>
										</form>
									</div>
								</div>
							</c:forEach>
						</div>
					</c:otherwise>
				</c:choose>
			</div>
		</div>

		<a href="${pageContext.request.contextPath}/profile"
			class="profile-pill" title="Profile Settings"> <c:choose>
				<c:when test="${not empty sessionScope.loggedInUser.profileImage}">
					<img
						src="${pageContext.request.contextPath}${sessionScope.loggedInUser.profileImage}"
						alt="Profile" class="avatar-img">
				</c:when>
				<c:otherwise>
					<span class="avatar-circle">${sessionScope.loggedInUser.fullName.substring(0,1).toUpperCase()}</span>
				</c:otherwise>
			</c:choose> <span class="profile-label"><c:out
					value="${sessionScope.loggedInUser.fullName}" /></span>
		</a>
	</div>
</nav>

<c:if test="${empty course && activeNav == 'home'}">
	<!-- Dashboard-Only Create Class Modal -->
	<div id="createModal" class="modal hidden">
		<div class="modal-content">
			<div class="modal-header">
				<h3>Create Class</h3>
				<button type="button" class="close-btn" aria-label="Close modal"
					onclick="toggleModal('createModal')">&times;</button>
			</div>
			<form action="${pageContext.request.contextPath}/courses/create"
				method="post" enctype="multipart/form-data" class="form-stack">
				<div class="form-group">
					<label for="createCourseName">Class Name *</label> <input id="createCourseName" type="text" name="courseName"
						required placeholder="e.g., Enterprise Java Development">
				</div>
				<div class="form-group">
					<label for="createCourseSection">Section</label> <input id="createCourseSection" type="text" name="section"
						placeholder="e.g., Batch 23 - Section A">
				</div>
				<div class="form-group">
					<label for="createCourseSubject">Subject</label> <input id="createCourseSubject" type="text" name="subject"
						placeholder="e.g., Software Engineering">
				</div>
				<div class="form-group">
					<label for="createCourseDesc">Description</label>
					<textarea id="createCourseDesc" name="description" rows="3"
						placeholder="Course syllabus overview..."></textarea>
				</div>
				<div class="form-group">
					<label for="createCourseBanner">Class Banner Image (optional)</label> <input id="createCourseBanner" type="file"
						name="classImageFile" accept="image/*">
				</div>
				<div class="modal-actions">
					<button type="button" class="btn btn-ghost"
						onclick="toggleModal('createModal')">Cancel</button>
					<button type="submit" class="btn btn-primary">Create</button>
				</div>
			</form>
		</div>
	</div>

	<!-- Dashboard-Only Join Class Modal -->
	<div id="joinModal" class="modal hidden">
		<div class="modal-content">
			<div class="modal-header">
				<h3>Join Class</h3>
				<button type="button" class="close-btn" aria-label="Close modal"
					onclick="toggleModal('joinModal')">&times;</button>
			</div>
			<form action="${pageContext.request.contextPath}/courses/join"
				method="post" class="form-stack">
				<div class="form-group">
					<label for="joinCourseCode">Class Code</label> <input id="joinCourseCode" type="text" name="courseCode"
						required placeholder="Ask your teacher for the class code">
				</div>
				<div class="modal-actions">
					<button type="button" class="btn btn-ghost"
						onclick="toggleModal('joinModal')">Cancel</button>
					<button type="submit" class="btn btn-primary">Join</button>
				</div>
			</form>
		</div>
	</div>
</c:if>

<c:if test="${!hasSidebar}">
	<div class="container">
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
	</div>
</c:if>