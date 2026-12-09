<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>All Class - MyClassroom</title>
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

			<div class="toolbar">
				<div>
					<h2 class="page-heading">
						<c:choose>
							<c:when test="${filterMode == 'teaching'}">Teaching</c:when>
							<c:when test="${filterMode == 'enrolled'}">Enrolled</c:when>
							<c:when test="${filterMode == 'archived'}">Archived Classes</c:when>
							<c:otherwise>All Class</c:otherwise>
						</c:choose>
					</h2>
					<p class="muted small">
						<c:choose>
							<c:when test="${filterMode == 'archived'}">
                            Archived classes are kept separate from active classes. Teachers can open or restore them anytime.
                        </c:when>
							<c:otherwise>
                            Select a class to view announcements, classwork, and people.
                        </c:otherwise>
						</c:choose>
					</p>
				</div>
				<div class="dashboard-toolbar-actions">
					<c:if test="${filterMode != 'archived'}">
						<div class="dashboard-filter-tabs">
							<a href="${pageContext.request.contextPath}/dashboard"
								class="dashboard-filter-btn ${empty filterMode || filterMode == 'all' ? 'active' : ''}">All
								Class</a> <a
								href="${pageContext.request.contextPath}/dashboard?filter=teaching"
								class="dashboard-filter-btn ${filterMode == 'teaching' ? 'active' : ''}">Teaching</a>
							<a
								href="${pageContext.request.contextPath}/dashboard?filter=enrolled"
								class="dashboard-filter-btn ${filterMode == 'enrolled' ? 'active' : ''}">Enrolled</a>
						</div>
					</c:if>
				</div>
			</div>

			<!-- Pending Invitations -->
			<c:if test="${not empty invitations && filterMode != 'archived'}">
				<div id="invitationsSection" class="card mb-20">
					<h3>Pending Class Invitations</h3>
					<div class="invite-list">
						<c:forEach var="inv" items="${invitations}">
							<div class="invite-row">
								<div>
									<strong><c:out value="${inv.course.courseName}" /></strong>
									<span class="badge ${inv.invitedRole == 'teacher' ? 'badge-assignment' : ''}">
										${inv.invitedRole == 'teacher' ? 'Co-Teacher Invitation' : 'Student Invitation'}
									</span>
									<c:if test="${not empty inv.course.section || not empty inv.course.subject}">
										<div class="muted xsmall mt-4">
											<c:out value="${inv.course.section}" />
											<c:if test="${not empty inv.course.section && not empty inv.course.subject}"> &bull; </c:if>
											<c:out value="${inv.course.subject}" />
										</div>
									</c:if>
									<div class="muted small mt-4">
										Invited by <strong><c:out value="${inv.teacher.fullName}" /></strong>
										(<c:out value="${inv.teacher.email}" />)
										&bull; <span class="js-dt">${inv.invitedAt}</span>
									</div>
								</div>
								<div class="btn-group">
									<form
										action="${pageContext.request.contextPath}/invitations/${inv.id}/accept"
										method="post">
										<button type="submit" class="btn btn-sm btn-primary">Accept</button>
									</form>
									<form
										action="${pageContext.request.contextPath}/invitations/${inv.id}/reject"
										method="post">
										<button type="submit" class="btn btn-sm btn-outline">Decline</button>
									</form>
								</div>
							</div>
						</c:forEach>
					</div>
				</div>
			</c:if>

			<!-- Courses Grid: Strictly separates Archived Classes from Active Classes -->
			<c:set var="displayCourses"
				value="${filterMode == 'archived' ? archivedCourses : activeCourses}" />
			<c:set var="matchingCount" value="0" />
			<c:forEach var="cc" items="${displayCourses}">
				<c:set var="ccTeacher" value="${courseRoleMap[cc.id] == 'teacher'}" />
				<c:if
					test="${filterMode == 'all' || empty filterMode || filterMode == 'archived'
                           || (filterMode == 'teaching' && ccTeacher)
                           || (filterMode == 'enrolled' && !ccTeacher)}">
					<c:set var="matchingCount" value="${matchingCount + 1}" />
				</c:if>
			</c:forEach>
			<c:choose>
				<c:when test="${matchingCount == 0}">
					<div class="empty-state">
						<c:choose>
							<c:when test="${filterMode == 'archived'}">
								<h3>No archived classes</h3>
								<p>When a teacher archives a class, it moves here and is
									removed from active classes.</p>
							</c:when>
							<c:when test="${filterMode == 'teaching'}">
								<h3>No teaching classes yet</h3>
								<p>Click <strong>+ Create Class</strong> to start teaching a new class.</p>
							</c:when>
							<c:when test="${filterMode == 'enrolled'}">
								<h3>No enrolled classes yet</h3>
								<p>Click <strong>Join Class</strong> and enter a class code from your teacher.</p>
							</c:when>
							<c:otherwise>
								<h3>No active classes yet</h3>
								<p>Click <strong>Join Class</strong> or <strong>+ Create Class</strong> above to get started.</p>
							</c:otherwise>
						</c:choose>
					</div>
				</c:when>
				<c:otherwise>
					<div class="course-grid">
						<c:forEach var="c" items="${displayCourses}">
							<c:set var="isCourseTeacher"
								value="${courseRoleMap[c.id] == 'teacher'}" />
							<c:set var="matchesFilter"
								value="${filterMode == 'all' || filterMode == 'archived'
                                       || (filterMode == 'teaching' && isCourseTeacher)
                                       || (filterMode == 'enrolled' && !isCourseTeacher)}" />

							<c:if test="${matchesFilter}">
								<div class="course-card">
									<div
										class="course-card-banner ${c.classStatus == 'archived' ? 'banner-archived' : (isCourseTeacher ? 'banner-teaching' : 'banner-enrolled')}"
										<c:if test="${not empty c.classImage}">
                                         style="background-image: linear-gradient(rgba(15, 23, 42, 0.56), rgba(15, 23, 42, 0.76)), url('${pageContext.request.contextPath}${c.classImage}'); background-size: cover; background-position: center;"
                                     </c:if>>
										<div class="course-card-header-top">
											<div>
												<a
													href="${pageContext.request.contextPath}/courses/${c.id}/stream"
													class="course-card-title"> <c:out
														value="${c.courseName}" />
												</a>
												<div class="course-card-sub">
													<c:out value="${c.section}" />
													<c:if test="${not empty c.subject}"> • <c:out
															value="${c.subject}" />
													</c:if>
												</div>
											</div>

											<c:choose>
												<c:when test="${not empty c.createdBy.profileImage}">
													<img
														src="${pageContext.request.contextPath}${c.createdBy.profileImage}"
														alt="${c.createdBy.fullName}"
														title="Teacher: ${c.createdBy.fullName}"
														class="teacher-avatar-img">
												</c:when>
												<c:otherwise>
													<span class="teacher-avatar-badge"
														title="Teacher: ${c.createdBy.fullName}">
														${c.createdBy.fullName.substring(0,1).toUpperCase()} </span>
												</c:otherwise>
											</c:choose>
										</div>
										<c:set var="teachersDisplay" value="${courseTeachersMap[c.id]}" />
										<div class="course-card-teacher">
											<c:choose>
												<c:when test="${not empty teachersDisplay}">
													Teacher<c:if test="${teachersDisplay.contains(',')}">s</c:if>:
													<c:out value="${teachersDisplay}" />
												</c:when>
												<c:otherwise>
													Teacher:
													<c:out value="${c.createdBy.fullName}" />
												</c:otherwise>
											</c:choose>
										</div>
									</div>

									<%-- <div class="course-card-body">
										<p class="muted small">
											<c:out value="${c.description}" />
										</p>
										<c:if test="${c.classStatus == 'archived'}">
											<span class="badge mt-12">Archived</span>
										</c:if>
										<c:if test="${isCourseTeacher && c.classStatus == 'active'}">
											<div class="code-pill">
												<c:choose>
													<c:when test="${c.codeEnabled == null || c.codeEnabled}">
														Class Code: <strong><c:out value="${c.courseCode}" /></strong>
													</c:when>
													<c:otherwise>
														Class Code: <strong>Off</strong>
													</c:otherwise>
												</c:choose>
											</div>
										</c:if>
									</div> --%>

									<div class="course-card-footer">
										<a
											href="${pageContext.request.contextPath}/courses/${c.id}/stream"
											class="btn btn-sm btn-primary"> Open Class </a>
										<c:if test="${!isCourseTeacher && mutedCourseIds.contains(c.id)}">
											<span class="badge badge-danger">Muted</span>
										</c:if>
										<c:if test="${isCourseTeacher}">
											<form
												action="${pageContext.request.contextPath}/courses/${c.id}/archive"
												method="post"
												onsubmit="return confirm('${c.classStatus == 'active' ? 'Archive this class? It will move to Archived Classes.' : 'Restore this class to active classes?'}');">
												<button type="submit" class="btn btn-sm btn-outline">
													${c.classStatus == 'active' ? 'Archive' : 'Restore'}</button>
											</form>
										</c:if>
									</div>
								</div>
							</c:if>
						</c:forEach>
					</div>
				</c:otherwise>
			</c:choose>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>