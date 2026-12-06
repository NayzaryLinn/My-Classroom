<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Reset Password - Google Classroom</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body class="auth-body">
	<div class="auth-card">
		<div class="auth-header">
			<h1>Account Recovery</h1>
			<p>Request a 6-digit password reset code</p>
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
				<label>Registered Email</label> <input type="email" name="email"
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
				<label>Email</label> <input type="email" name="email" required
					value="<c:out value='${resetEmail}'/>">
			</div>
			<div class="form-group">
				<label>6-Digit Verification Code</label> <input type="text"
					name="code" required maxlength="6" placeholder="123456">
			</div>
			<div class="form-group">
				<label>New Password</label> <input type="password"
					name="newPassword" required minlength="6">
			</div>
			<button type="submit" class="btn btn-primary btn-block">Reset
				Password</button>
		</form>

		<div class="auth-footer">
			<a href="${pageContext.request.contextPath}/login">Back to Sign
				In</a>
		</div>
	</div>
</body>
</html>