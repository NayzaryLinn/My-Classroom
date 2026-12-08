<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Profile Settings - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261208_7">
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

				<h2 class="page-heading mb-16">Profile</h2>

				<!-- Top Profile Summary Card with Edit Pencil Button on Avatar -->
				<div class="card profile-hero-card mb-20">
					<div class="avatar-edit-container"
						onclick="document.getElementById('profileImageFile').click()"
						title="Edit profile picture">
						<c:choose>
							<c:when test="${not empty user.profileImage}">
								<img id="profilePreviewImg"
									src="${pageContext.request.contextPath}${user.profileImage}"
									alt="Profile Picture" class="profile-preview-lg">
							</c:when>
							<c:otherwise>
								<div id="profilePreviewPlaceholder"
									class="profile-preview-placeholder">
									${user.fullName.substring(0,1).toUpperCase()}</div>
								<img id="profilePreviewImg" src="" alt="Profile Picture"
									class="profile-preview-lg hidden">
							</c:otherwise>
						</c:choose>
						<button type="button" class="avatar-edit-badge"
							onclick="event.stopPropagation(); document.getElementById('profileImageFile').click()"
							aria-label="Edit profile picture" title="Edit profile picture">
							<svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
								<path d="M12 20h9"></path>
								<path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path>
							</svg>
						</button>
					</div>

					<form id="profilePhotoForm"
						action="${pageContext.request.contextPath}/profile" method="post"
						enctype="multipart/form-data" class="hidden">
						<input type="hidden" name="section" value="photo">
						<input type="file" id="profileImageFile" name="profileImageFile"
							accept="image/png,image/jpeg,image/gif,image/webp"
							onchange="handleProfilePhotoChange(this)">
					</form>

					<div class="profile-hero-info">
						<h3 class="profile-hero-name">
							<c:out value="${user.fullName}" />
						</h3>
						<div class="muted small">
							<c:out value="${user.email}" />
						</div>
						<div class="muted xsmall mt-4">Click the edit button on your
							avatar to update your profile picture.</div>
						<span id="fileErrorMsg" class="field-error hidden"></span>
					</div>
				</div>

				<!-- Account Section -->
				<div class="profile-group-label">Account</div>
				<div class="card profile-menu-card mb-20">
					<!-- Row 1: Manage Profile -->
					<button type="button" id="manageProfileBtn" class="profile-menu-row"
						aria-expanded="${activeSection == 'profile' ? 'true' : 'false'}"
						onclick="toggleProfileSection('manageProfilePanel', this)">
						<span class="profile-menu-left"> <span
							class="profile-menu-icon" aria-hidden="true">
								<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
									<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
									<circle cx="12" cy="7" r="4"></circle>
								</svg>
							</span> <span>Manage Profile</span>
						</span> <span class="profile-menu-arrow">&rsaquo;</span>
					</button>

					<div id="manageProfilePanel"
						class="profile-panel ${activeSection == 'profile' ? '' : 'hidden'}">
						<form id="profileManageForm"
							action="${pageContext.request.contextPath}/profile" method="post"
							class="form-stack" novalidate>
							<input type="hidden" name="section" value="profile">

							<div class="form-group">
								<label for="fullName">Username / Display Name *</label> <input
									type="text" id="fullName" name="fullName" required
									minlength="2" maxlength="100"
									value="<c:out value='${user.fullName}'/>"
									placeholder="Enter your username"> <span
									id="nameErrorMsg" class="field-error hidden"></span>
							</div>

							<div class="form-group">
								<label for="profileEmail">Email Address</label> <input id="profileEmail" type="email"
									value="<c:out value='${user.email}'/>" disabled>
							</div>

							<div class="form-row-between">
								<span class="muted xsmall">Changes appear immediately
									across all classes.</span>
								<button type="submit" class="btn btn-primary">Save
									Profile</button>
							</div>
						</form>
					</div>

					<hr class="divider divider-flush">

					<!-- Row 2: Password & Security -->
					<button type="button" id="passwordSecurityBtn" class="profile-menu-row"
						aria-expanded="${activeSection == 'security' ? 'true' : 'false'}"
						onclick="toggleProfileSection('passwordSecurityPanel', this)">
						<span class="profile-menu-left"> <span
							class="profile-menu-icon" aria-hidden="true">
								<svg viewBox="0 0 24 24" width="17" height="17" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
									<rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
									<path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
								</svg>
							</span> <span>Password &amp; Security</span>
						</span> <span class="profile-menu-arrow">&rsaquo;</span>
					</button>

					<div id="passwordSecurityPanel"
						class="profile-panel ${activeSection == 'security' ? '' : 'hidden'}">
						<form id="profilePasswordForm"
							action="${pageContext.request.contextPath}/profile" method="post"
							class="form-stack" novalidate>
							<input type="hidden" name="section" value="security">

							<div class="form-group">
								<label for="currentPassword">Current Password *</label> <input
									type="password" id="currentPassword" name="currentPassword"
									autocomplete="current-password"
									placeholder="Enter your current password">
							</div>

							<div class="form-row-2">
								<div class="form-group">
									<label for="newPassword">New Password (min. 6 chars) *</label>
									<input type="password" id="newPassword" name="newPassword"
										autocomplete="new-password"
										placeholder="Enter new password">
								</div>
								<div class="form-group">
									<label for="confirmPassword">Confirm New Password *</label> <input
										type="password" id="confirmPassword" name="confirmPassword"
										autocomplete="new-password"
										placeholder="Confirm new password">
								</div>
							</div>
							<span id="passwordErrorMsg" class="field-error hidden"></span>

							<div class="form-row-between">
								<span class="muted xsmall">Use at least 6 characters.</span>
								<button type="submit" class="btn btn-primary">Update
									Password</button>
							</div>
						</form>
					</div>
				</div>
			</div>
		</main>
	</div>

	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>