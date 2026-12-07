<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Sign In - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css?v=20261207_6">
</head>
<body class="auth-body">
	<div class="auth-card">
		<div class="auth-header">
			<div class="auth-logo-wrap">
				<jsp:include page="fragments/logo.jsp" />
			</div>
			<h1>MyClassroom</h1>
			<p class="muted">Sign in to your classroom workspace</p>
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

		<form action="${pageContext.request.contextPath}/login" method="post"
			class="form-stack">
			<div class="form-group">
				<label for="loginEmail">Email Address</label> <input id="loginEmail"
					type="email" name="email" autocomplete="email" required
					placeholder="you@example.com">
			</div>
			<div class="form-group">
				<label for="loginPassword">Password</label> <input id="loginPassword"
					type="password" name="password" autocomplete="current-password"
					required placeholder="Enter your password">
			</div>
			<button type="submit" class="btn btn-primary btn-block">Sign
				In</button>
		</form>

		<div class="auth-footer">
			<a href="${pageContext.request.contextPath}/forgot-password">Forgot
				password?</a> <span>•</span> <a
				href="${pageContext.request.contextPath}/register">Create
				account</a>
		</div>
	</div>
	<script src="${pageContext.request.contextPath}/resources/js/app.js?v=20261207_7"></script>
</body>
</html>