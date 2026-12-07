<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Create Account - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261207_6">
</head>
<body class="auth-body">
	<div class="auth-card">
		<div class="auth-header">
			<div class="auth-logo-wrap">
				<jsp:include page="fragments/logo.jsp" />
			</div>
			<h1>Join MyClassroom</h1>
			<p class="muted">Create your teacher or student account</p>
		</div>

		<c:if test="${not empty errorMessage}">
			<div class="alert alert-error">
				<c:out value="${errorMessage}" />
			</div>
		</c:if>

		<form action="${pageContext.request.contextPath}/register"
			method="post" class="form-stack">
			<div class="form-group">
				<label for="regFullName">Username / Full Name</label> <input
					id="regFullName" type="text" name="fullName" autocomplete="name"
					required placeholder="e.g., Aung Ko Ko">
			</div>
			<div class="form-group">
				<label for="regEmail">Email Address</label> <input id="regEmail"
					type="email" name="email" autocomplete="email" required
					placeholder="you@example.com">
			</div>
			<div class="form-group">
				<label for="regPassword">Password (min. 6 characters)</label> <input
					id="regPassword" type="password" name="password"
					autocomplete="new-password" required minlength="6">
			</div>
			<div class="form-group">
				<label for="regConfirmPassword">Confirm Password</label> <input
					id="regConfirmPassword" type="password" name="confirmPassword"
					autocomplete="new-password" required minlength="6">
			</div>
			<button type="submit" class="btn btn-primary btn-block">Create
				Account</button>
		</form>

		<div class="auth-footer">
			<a href="${pageContext.request.contextPath}/login">Already have
				an account? Sign in</a>
		</div>
	</div>
	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261207_7"></script>
</body>
</html>