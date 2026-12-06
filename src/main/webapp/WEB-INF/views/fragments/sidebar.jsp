<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<div id="sidebarBackdrop" class="sidebar-backdrop hidden"
	onclick="toggleSidebar()"></div>

<aside id="dashboardSidebar" class="sidebar">
	<!-- Primary Navigation: Home & Calendar -->
	<div class="sidebar-section">
		<a href="${pageContext.request.contextPath}/dashboard"
			class="sidebar-link ${empty course && activeNav == 'home' && (empty filterMode || filterMode == 'all') ? 'active' : ''}">
			<span class="sidebar-icon" aria-hidden="true">
				<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
					<path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
					<polyline points="9 22 9 12 15 12 15 22"></polyline>
				</svg>
			</span> <span class="sidebar-text">Home</span>
		</a> <a href="${pageContext.request.contextPath}/calendar"
			class="sidebar-link ${empty course && activeNav == 'calendar' ? 'active' : ''}">
			<span class="sidebar-icon" aria-hidden="true">
				<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
					<rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
					<line x1="16" y1="2" x2="16" y2="6"></line>
					<line x1="8" y1="2" x2="8" y2="6"></line>
					<line x1="3" y1="10" x2="21" y2="10"></line>
				</svg>
			</span> <span class="sidebar-text">Calendar</span>
		</a>
	</div>

	<hr class="sidebar-divider">

	<!-- Active & Archived Course Sections -->
	<div class="sidebar-section sidebar-scroll">
		<!-- Teaching Accordion (Active Classes Only) -->
		<div class="sidebar-group">
			<button type="button" class="sidebar-link sidebar-accordion-btn"
				onclick="toggleSidebarGroup('teachingMenu', this)">
				<span class="sidebar-icon" aria-hidden="true">
					<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
						<path d="M22 10v6M2 10l10-5 10 5-10 5z"></path>
						<path d="M6 12v5c3 3 9 3 12 0v-5"></path>
					</svg>
				</span> <span class="sidebar-text">Teaching</span> <span
					class="sidebar-chevron">&#9662;</span>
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
						<span class="sidebar-todo-icon" aria-hidden="true">
							<svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
								<path d="M9 11l3 3L22 4"></path>
								<path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path>
							</svg>
						</span> <span>To review</span>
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
				<span class="sidebar-icon" aria-hidden="true">
					<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
						<path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path>
						<path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path>
					</svg>
				</span> <span class="sidebar-text">Enrolled</span>
				<span class="sidebar-chevron">&#9662;</span>
			</button>
			<div id="enrolledMenu" class="sidebar-submenu">
				<a href="${pageContext.request.contextPath}/todo"
					class="sidebar-sublink ${empty course && activeNav == 'todo' ? 'active' : ''}">
					<span class="sidebar-todo-icon" aria-hidden="true">
						<svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
							<polyline points="9 11 12 14 22 4"></polyline>
							<path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path>
						</svg>
					</span> <span>To-do</span>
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
				<span class="sidebar-icon" aria-hidden="true">
					<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
						<polyline points="21 8 21 21 3 21 3 8"></polyline>
						<rect x="1" y="3" width="22" height="5"></rect>
						<line x1="10" y1="12" x2="14" y2="12"></line>
					</svg>
				</span> <span class="sidebar-text">Archived Classes</span>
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
				class="sidebar-link"> <span class="sidebar-icon" aria-hidden="true">
					<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
						<path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path>
						<polyline points="22,6 12,13 2,6"></polyline>
					</svg>
				</span> <span class="sidebar-text">Invitations</span> <span
				class="sidebar-badge badge-alert">${invitations.size()}</span>
			</a>
		</c:if>
	</div>

	<!-- Bottom Profile Settings & Log out -->
	<div class="sidebar-footer">
		<hr class="sidebar-divider">
		<a href="${pageContext.request.contextPath}/profile"
			class="sidebar-link ${activeNav == 'profile' ? 'active' : ''}"> <span
			class="sidebar-icon" aria-hidden="true">
				<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
					<circle cx="12" cy="12" r="3"></circle>
					<path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
				</svg>
			</span> <span class="sidebar-text">Settings</span>
		</a> <a href="${pageContext.request.contextPath}/logout"
			class="sidebar-link sidebar-logout"> <span class="sidebar-icon" aria-hidden="true">
				<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
					<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
					<polyline points="16 17 21 12 16 7"></polyline>
					<line x1="21" y1="12" x2="9" y2="12"></line>
				</svg>
			</span> <span class="sidebar-text">Log out</span>
		</a>
	</div>
</aside>
