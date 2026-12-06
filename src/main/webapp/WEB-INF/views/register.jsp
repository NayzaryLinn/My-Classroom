<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Create Account - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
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
				<label>Username / Full Name</label> <input type="text"
					name="fullName" required placeholder="e.g., Aung Ko Ko">
			</div>
			<div class="form-group">
				<label>Email Address</label> <input type="email" name="email"
					required placeholder="you@example.com">
			</div>
			<div class="form-group">
				<label>Password (min. 6 characters)</label> <input type="password"
					name="password" required minlength="6">
			</div>
			<div class="form-group">
				<label>Confirm Password</label> <input type="password"
					name="confirmPassword" required minlength="6">
			</div>
			<button type="submit" class="btn btn-primary btn-block">Create
				Account</button>
		</form>

		<div class="auth-footer">
			<a href="${pageContext.request.contextPath}/login">Already have
				an account? Sign in</a>
		</div>
	</div>
</body>
</html>