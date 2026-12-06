<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<div id="sidebarBackdrop" class="sidebar-backdrop hidden"
	onclick="toggleSidebar()"></div>

<aside id="dashboardSidebar" class="sidebar">
	<!-- Primary Navigation: Home & Calendar -->
	<div class="sidebar-section">
		<a href="${pageContext.request.contextPath}/dashboard"
			class="sidebar-link ${empty course && activeNav == 'home' && (empty filterMode || filterMode == 'all') ? 'active' : ''}">
			<span class="sidebar-icon">&#127968;</span> <span
			class="sidebar-text">Home</span>
		</a> <a href="${pageContext.request.contextPath}/calendar"
			class="sidebar-link ${empty course && activeNav == 'calendar' ? 'active' : ''}">
			<span class="sidebar-icon">&#128197;</span> <span
			class="sidebar-text">Calendar</span>
		</a>
	</div>

	<hr class="sidebar-divider">

	<!-- Active & Archived Course Sections -->
	<div class="sidebar-section sidebar-scroll">
		<!-- Teaching Accordion (Active Classes Only) -->
		<div class="sidebar-group">
			<button type="button" class="sidebar-link sidebar-accordion-btn"
				onclick="toggleSidebarGroup('teachingMenu', this)">
				<span class="sidebar-icon">&#127891;</span> <span
					class="sidebar-text">Teaching</span> <span class="sidebar-chevron">&#9662;</span>
			</button>
			<div id="teachingMenu" class="sidebar-submenu">
				<c:set var="hasTeachingCourse" value="false" />
				<c:forEach var="tcCheck" items="${activeCourses}">
					<c:if test="${courseRoleMap[tcCheck.id] == 'teacher'}">
						<c:set var="hasTeachingCourse" value="true" />
					</c:if>
				</c:forEach>
				<c:if test="${hasTeachingCourse}">
					<a href="${pageContext.request.contextPath}/to-review"
						class="sidebar-sublink ${empty course && activeNav == 'toReview' ? 'active' : ''}">
						<span class="sidebar-todo-icon" aria-hidden="true">&#128221;</span>
						<span>To review</span>
					</a>
				</c:if>
				<a
					href="${pageContext.request.contextPath}/dashboard?filter=teaching"
					class="sidebar-sublink ${empty course && filterMode == 'teaching' ? 'active' : ''}">
					Teaching Classes </a>
				<c:forEach var="c" items="${activeCourses}">
					<c:if test="${courseRoleMap[c.id] == 'teacher'}">
						<a
							href="${pageContext.request.contextPath}/courses/${c.id}/stream"
							class="sidebar-sublink ${not empty course && course.id == c.id ? 'active' : ''}"
							title="<c:out value='${c.courseName}'/>"> <span
							class="sidebar-dot"></span> <span class="truncate"><c:out
									value="${c.courseName}" /></span>
						</a>
					</c:if>
				</c:forEach>
			</div>
		</div>

		<!-- Enrolled Accordion (Active Classes Only) -->
		<div class="sidebar-group">
			<button type="button" class="sidebar-link sidebar-accordion-btn"
				onclick="toggleSidebarGroup('enrolledMenu', this)">
				<span class="sidebar-icon">&#9745;</span> <span class="sidebar-text">Enrolled</span>
				<span class="sidebar-chevron">&#9662;</span>
			</button>
			<div id="enrolledMenu" class="sidebar-submenu">
				<a href="${pageContext.request.contextPath}/todo"
					class="sidebar-sublink ${empty course && activeNav == 'todo' ? 'active' : ''}">
					<span class="sidebar-todo-icon" aria-hidden="true">&#9745;</span>
					<span>To-do</span>
				</a> <a
					href="${pageContext.request.contextPath}/dashboard?filter=enrolled"
					class="sidebar-sublink ${empty course && filterMode == 'enrolled' ? 'active' : ''}">
					Enrolled Classes </a>
				<c:forEach var="c" items="${activeCourses}">
					<c:if test="${courseRoleMap[c.id] == 'student'}">
						<a
							href="${pageContext.request.contextPath}/courses/${c.id}/stream"
							class="sidebar-sublink ${not empty course && course.id == c.id ? 'active' : ''}"
							title="<c:out value='${c.courseName}'/>"> <span
							class="sidebar-dot"></span> <span class="truncate"><c:out
									value="${c.courseName}" /></span>
						</a>
					</c:if>
				</c:forEach>
			</div>
		</div>

		<!-- Archived Classes Accordion (Separate from Active Classes) -->
		<div class="sidebar-group">
			<button type="button"
				class="sidebar-link sidebar-accordion-btn ${not empty course && course.classStatus == 'archived' ? 'open' : ''}"
				onclick="toggleSidebarGroup('archivedMenu', this)">
				<span class="sidebar-icon">&#128230;</span> <span
					class="sidebar-text">Archived Classes</span>
				<c:if test="${not empty archivedCourses}">
					<span class="sidebar-badge">${archivedCourses.size()}</span>
				</c:if>
				<span class="sidebar-chevron">&#9662;</span>
			</button>
			<div id="archivedMenu"
				class="sidebar-submenu ${filterMode == 'archived' || (not empty course && course.classStatus == 'archived') ? '' : 'hidden'}">
				<a
					href="${pageContext.request.contextPath}/dashboard?filter=archived"
					class="sidebar-sublink ${empty course && filterMode == 'archived' ? 'active' : ''}">
					All Archived (${archivedCourses.size()}) </a>
				<c:forEach var="ac" items="${archivedCourses}">
					<a
						href="${pageContext.request.contextPath}/courses/${ac.id}/stream"
						class="sidebar-sublink ${not empty course && course.id == ac.id ? 'active' : ''}"
						title="<c:out value='${ac.courseName}'/>"> <span
						class="sidebar-dot"></span> <span class="truncate"><c:out
								value="${ac.courseName}" /></span>
					</a>
				</c:forEach>
			</div>
		</div>

		<c:if test="${not empty invitations}">
			<a
				href="${pageContext.request.contextPath}/dashboard#invitationsSection"
				class="sidebar-link"> <span class="sidebar-icon">&#9993;</span>
				<span class="sidebar-text">Invitations</span> <span
				class="sidebar-badge badge-alert">${invitations.size()}</span>
			</a>
		</c:if>
	</div>

	<!-- Bottom Profile Settings & Log out -->
	<div class="sidebar-footer">
		<hr class="sidebar-divider">
		<a href="${pageContext.request.contextPath}/profile"
			class="sidebar-link ${activeNav == 'profile' ? 'active' : ''}"> <span
			class="sidebar-icon">&#9881;</span> <span class="sidebar-text">Setting</span>
		</a> <a href="${pageContext.request.contextPath}/logout"
			class="sidebar-link sidebar-logout"> <span class="sidebar-icon">&#10162;</span>
			<span class="sidebar-text">Log out</span>
		</a>
	</div>
</aside>