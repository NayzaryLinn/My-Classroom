<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${course.courseName}" /> - People</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261207_12">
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

				<c:if test="${course.classStatus == 'archived'}">
					<div class="archived-notice-bar mb-20">
						<div>
							<strong>This class is archived.</strong> <span class="small">Member management is disabled until restored.</span>
						</div>
						<c:if test="${isTeacher}">
							<form action="${pageContext.request.contextPath}/courses/${course.id}/archive" method="post">
								<input type="hidden" name="redirectTo" value="/courses/${course.id}/people">
								<button type="submit" class="btn btn-sm btn-primary">Restore Class</button>
							</form>
						</c:if>
					</div>
				</c:if>

				<!-- Invite Form for Teachers Only -->
				<c:if test="${isTeacher && course.classStatus != 'archived'}">
					<div class="card mb-20">
						<h3>Invite People</h3>
						<form
							action="${pageContext.request.contextPath}/courses/${course.id}/invite"
							method="post" class="invite-form-row">
							<input type="email" name="invitedEmail" required
								placeholder="Enter student or co-teacher email..."> <select
								name="invitedRole">
								<option value="student">Student</option>
								<option value="teacher">Co-Teacher</option>
							</select>
							<button type="submit" class="btn btn-primary">Send
								Invite</button>
						</form>

						<c:if test="${not empty pendingInvitations}">
							<h4 class="mt-16">Pending Invitations</h4>
							<c:forEach var="inv" items="${pendingInvitations}">
								<div class="person-row">
									<div>
										<c:if test="${not empty inv.invitedUser}">
											<strong><c:out value="${inv.invitedUser.fullName}" /></strong>
										</c:if>
										<span><c:out value="${inv.invitedEmail}" /></span>
										<span class="badge ${inv.invitedRole == 'teacher' ? 'badge-assignment' : ''}">
											${inv.invitedRole == 'teacher' ? 'Co-Teacher' : 'Student'}
										</span>
										<span class="muted xsmall">&bull; Sent <span class="js-dt-stream">${inv.invitedAt}</span></span>
									</div>
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/invitations/${inv.id}/cancel"
										method="post">
										<button type="submit" class="btn btn-xs btn-ghost">Cancel</button>
									</form>
								</div>
							</c:forEach>
						</c:if>
					</div>
				</c:if>

				<!-- Teachers Section -->
				<div class="card mb-20">
					<div class="section-header-line">
						<h2>Teachers</h2>
						<span class="muted">${teachers.size()}</span>
					</div>
					<c:forEach var="t" items="${teachers}">
						<div class="person-row">
							<div class="post-author">
								<c:choose>
									<c:when test="${not empty t.user.profileImage}">
										<img
											src="${pageContext.request.contextPath}${t.user.profileImage}"
											alt="${t.user.fullName}" class="avatar-img">
									</c:when>
									<c:otherwise>
										<span class="avatar-circle">${t.user.fullName.substring(0,1).toUpperCase()}</span>
									</c:otherwise>
								</c:choose>
								<div>
									<strong><c:out value="${t.user.fullName}" /></strong>
									<div class="muted xsmall">
										<c:out value="${t.user.email}" />
									</div>
								</div>
							</div>
							<c:choose>
								<c:when test="${t.isOwner}">
									<span class="badge">Owner</span>
								</c:when>
								<c:otherwise>
									<span class="badge badge-assignment">Co-Teacher</span>
								</c:otherwise>
							</c:choose>
						</div>
					</c:forEach>
				</div>

				<!-- Students Section -->
				<div class="card">
					<div class="section-header-line">
						<h2>Classmates</h2>
						<span class="muted">${students.size()} students</span>
					</div>
					<c:choose>
						<c:when test="${empty students}">
							<p class="muted">
								No students enrolled yet.
								<c:if test="${isTeacher}">
									<c:choose>
										<c:when test="${course.codeEnabled == null || course.codeEnabled}">
											Share class code <strong>${course.courseCode}</strong> or invite students above.
										</c:when>
										<c:otherwise>
											Class code is turned off. Turn it on from Stream or invite students above.
										</c:otherwise>
									</c:choose>
								</c:if>
							</p>
						</c:when>
						<c:otherwise>
							<c:forEach var="s" items="${students}">
								<div class="person-row">
									<div class="post-author">
										<c:choose>
											<c:when test="${not empty s.user.profileImage}">
												<img
													src="${pageContext.request.contextPath}${s.user.profileImage}"
													alt="${s.user.fullName}" class="avatar-img">
											</c:when>
											<c:otherwise>
												<span class="avatar-circle">${s.user.fullName.substring(0,1).toUpperCase()}</span>
											</c:otherwise>
										</c:choose>
										<div>
											<strong><c:out value="${s.user.fullName}" /></strong>
											<c:if test="${s.isMuted}">
												<span class="badge badge-danger">Muted</span>
											</c:if>
											<div class="muted xsmall">
												<c:out value="${s.user.email}" />
											</div>
										</div>
									</div>
									<c:if test="${isTeacher && course.classStatus != 'archived'}">
										<div class="btn-group">
											<form
												action="${pageContext.request.contextPath}/courses/${course.id}/members/${s.id}/mute"
												method="post">
												<button type="submit" class="btn btn-xs btn-outline">
													${s.isMuted ? 'Unmute' : 'Mute'}</button>
											</form>
											<form
												action="${pageContext.request.contextPath}/courses/${course.id}/members/${s.id}/remove"
												method="post"
												onsubmit="return confirm('Remove student from class?');">
												<button type="submit" class="btn btn-xs btn-danger">Remove</button>
											</form>
										</div>
									</c:if>
								</div>
							</c:forEach>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261207_12"></script>
</body>
</html>