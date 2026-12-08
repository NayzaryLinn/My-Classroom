<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Reset Password - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261208_7">
</head>
<body class="auth-body">
	<div class="auth-card">
		<div class="auth-header">
			<div class="auth-logo-wrap">
				<jsp:include page="fragments/logo.jsp" />
			</div>
			<h1>Account Recovery</h1>
			<p class="muted">Request a 6-digit password reset code</p>
		</div>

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

		<form action="${pageContext.request.contextPath}/forgot-password"
			method="post" class="form-stack">
			<div class="form-group">
				<label for="forgotEmail">Registered Email</label> <input
					id="forgotEmail" type="email" name="email" autocomplete="email"
					required value="<c:out value='${resetEmail}'/>"
					placeholder="you@example.com">
			</div>
			<button type="submit" class="btn btn-outline btn-block">Send
				Reset Code</button>
		</form>

		<hr class="divider">

		<form action="${pageContext.request.contextPath}/reset-password"
			method="post" class="form-stack">
			<div class="form-group">
				<label for="resetEmailInput">Email</label> <input
					id="resetEmailInput" type="email" name="email" autocomplete="email"
					required value="<c:out value='${resetEmail}'/>">
			</div>
			<div class="form-group">
				<label for="resetCode">6-Digit Verification Code</label> <input
					id="resetCode" type="text" name="code"
					autocomplete="one-time-code" required maxlength="6"
					placeholder="123456">
			</div>
			<div class="form-group">
				<label for="resetNewPassword">New Password</label> <input
					id="resetNewPassword" type="password" name="newPassword"
					autocomplete="new-password" required minlength="6">
			</div>
			<button type="submit" class="btn btn-primary btn-block">Reset
				Password</button>
		</form>

		<div class="auth-footer">
			<a href="${pageContext.request.contextPath}/login">Back to Sign
				In</a>
		</div>
	</div>
	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261208_7"></script>
</body>
</html>