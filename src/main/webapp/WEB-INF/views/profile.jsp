<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Profile Settings - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
	<jsp:include page="fragments/navbar.jsp" />

	<div class="app-shell">
		<jsp:include page="fragments/sidebar.jsp" />

		<main class="dashboard-main">
			<div class="container narrow" style="margin-top: 0;">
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

				<!-- Top Profile Summary Card with Edit Pencil Badge on Avatar -->
				<div class="card profile-hero-card mb-20">
					<div class="avatar-edit-container"
						onclick="document.getElementById('profileImageFile').click()"
						title="Click to change profile photo">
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
						<span class="avatar-edit-badge" aria-hidden="true">&#9998;</span>
					</div>

					<div class="profile-hero-info">
						<h3 class="profile-hero-name">
							<c:out value="${user.fullName}" />
						</h3>
						<div class="muted small">
							<c:out value="${user.email}" />
						</div>
						<div class="muted xsmall mt-4">Click the avatar or Manage
							Profile below to update your photo and details.</div>
					</div>
				</div>

				<!-- Account Section -->
				<div class="profile-group-label">Account</div>
				<div class="card profile-menu-card mb-20">
					<!-- Row 1: Manage Profile -->
					<button type="button" class="profile-menu-row"
						onclick="toggleProfileSection('manageProfilePanel', this)">
						<span class="profile-menu-left"> <span
							class="profile-menu-icon">&#128100;</span> <span>Manage
								Profile</span>
						</span> <span class="profile-menu-arrow">&rarr;</span>
					</button>

					<div id="manageProfilePanel"
						class="profile-panel ${activeSection == 'security' ? 'hidden' : ''}">
						<form id="profileManageForm"
							action="${pageContext.request.contextPath}/profile" method="post"
							enctype="multipart/form-data" class="form-stack" novalidate>
							<input type="hidden" name="section" value="profile">

							<div class="form-group">
								<label for="profileImageFile">Profile Picture (Choose
									Local File)</label> <input type="file" id="profileImageFile"
									name="profileImageFile"
									accept="image/png,image/jpeg,image/gif,image/webp"
									onchange="previewProfilePicture(this)"> <span
									class="muted xsmall">PNG, JPG, GIF, or WebP up to 5 MB.</span>
								<span id="fileErrorMsg" class="field-error hidden"></span>
							</div>

							<div class="form-group">
								<label for="fullName">Username / Display Name *</label> <input
									type="text" id="fullName" name="fullName" required
									minlength="2" maxlength="100"
									value="<c:out value='${user.fullName}'/>"
									placeholder="Enter your username"> <span
									id="nameErrorMsg" class="field-error hidden"></span>
							</div>

							<div class="form-group">
								<label>Email Address</label> <input type="email"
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

					<hr class="divider" style="margin: 0;">

					<!-- Row 2: Password & Security -->
					<button type="button" class="profile-menu-row"
						onclick="toggleProfileSection('passwordSecurityPanel', this)">
						<span class="profile-menu-left"> <span
							class="profile-menu-icon">&#128274;</span> <span>Password
								&amp; Security</span>
						</span> <span class="profile-menu-arrow">&rarr;</span>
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
									placeholder="Enter your current password">
							</div>

							<div class="form-row-2">
								<div class="form-group">
									<label for="newPassword">New Password (min. 6 chars) *</label>
									<input type="password" id="newPassword" name="newPassword"
										placeholder="Enter new password">
								</div>
								<div class="form-group">
									<label for="confirmPassword">Confirm New Password *</label> <input
										type="password" id="confirmPassword" name="confirmPassword"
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

	<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>