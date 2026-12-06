<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Sign In - MyClassroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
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
				<label>Email Address</label> <input type="email" name="email"
					required placeholder="you@example.com">
			</div>
			<div class="form-group">
				<label>Password</label> <input type="password" name="password"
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
</body>
</html>