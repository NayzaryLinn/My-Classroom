<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title><c:out value="${course.courseName}" /> - Classwork</title>
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>
	<jsp:include page="fragments/navbar.jsp" />

	<div class="app-shell">
		<jsp:include page="fragments/sidebar.jsp" />

		<main class="dashboard-main">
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

			<div class="toolbar">
				<h2>Classwork</h2>
				<c:if test="${isTeacher}">
					<div class="btn-group">
						<button type="button" class="btn btn-outline"
							onclick="toggleModal('topicModal')">+ Create Topic</button>
						<button type="button" class="btn btn-primary"
							onclick="toggleModal('classworkModal')">+ Create
							Assignment / Material</button>
					</div>
				</c:if>
			</div>

			<div class="classwork-layout">
				<!-- Topics Sidebar -->
				<div class="topics-sidebar card">
					<h4>Topics</h4>
					<ul class="clean-list">
						<li><a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork"
							class="${empty selectedTopicId ? 'fw-bold' : ''}">All Topics</a>
						</li>
						<c:forEach var="t" items="${topics}">
							<li class="topic-nav-row"><a
								href="${pageContext.request.contextPath}/courses/${course.id}/classwork?topicId=${t.id}"
								class="${selectedTopicId == t.id ? 'fw-bold' : ''}"> <c:out
										value="${t.name}" />
							</a> <c:if test="${isTeacher}">
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/topics/${t.id}/delete"
										method="post">
										<button type="submit" class="btn btn-xs btn-ghost">&times;</button>
									</form>
								</c:if></li>
						</c:forEach>
					</ul>
				</div>

				<!-- Classwork Items -->
				<div class="classwork-main">
					<c:choose>
						<c:when test="${empty classworkList}">
							<div class="empty-state">
								<h3>No classwork assigned yet</h3>
								<p>${isTeacher ? 'Click "+ Create Assignment / Material" to post work for your students.' : 'Your teacher has not posted any classwork yet.'}</p>
							</div>
						</c:when>
						<c:otherwise>
							<c:forEach var="cw" items="${classworkList}">
								<c:if
									test="${empty selectedTopicId || (not empty cw.topic && cw.topic.id == selectedTopicId)}">
									<div class="card mb-16 classwork-item">
										<div class="form-row-between">
											<div>
												<span class="badge badge-${cw.type}">${cw.type}</span>
												<c:if test="${isTeacher && cw.status != 'published'}">
													<span class="badge badge-danger">${cw.status}</span>
												</c:if>
												<c:if test="${not empty cw.topic}">
													<span class="badge"><c:out value="${cw.topic.name}" /></span>
												</c:if>
												<a
													href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}"
													class="cw-title-link"> <c:out value="${cw.title}" />
												</a>
											</div>
											<div class="muted small">
												<c:if test="${not empty cw.totalMarks}">${cw.totalMarks} pts • </c:if>
												<c:choose>
													<c:when test="${not empty cw.dueDate}">Due ${cw.dueDate}</c:when>
													<c:otherwise>No due date</c:otherwise>
												</c:choose>
											</div>
										</div>
									</div>
								</c:if>
							</c:forEach>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</main>
	</div>

	<!-- Teacher-only Modals -->
	<c:if test="${isTeacher}">
		<div id="topicModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Add Topic</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('topicModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/topics/create"
					method="post" class="form-stack">
					<div class="form-group">
						<label>Topic Name *</label> <input type="text" name="name"
							required placeholder="e.g., Week 1: Spring MVC Fundamentals">
					</div>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('topicModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Add Topic</button>
					</div>
				</form>
			</div>
		</div>

		<div id="classworkModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Create Classwork</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('classworkModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/create"
					method="post" enctype="multipart/form-data" class="form-stack">
					<div class="form-group">
						<label>Type *</label> <select name="type" required>
							<option value="assignment">Assignment</option>
							<option value="material">Material</option>
							<option value="question">Question</option>
						</select>
					</div>
					<div class="form-group">
						<label>Title *</label> <input type="text" name="title" required
							placeholder="e.g., Lab 1: Hibernate Entity Mapping">
					</div>
					<div class="form-group">
						<label>Instructions / Description</label>
						<textarea name="description" rows="4"
							placeholder="Detailed instructions..."></textarea>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Topic</label> <select name="topicId">
								<option value="">No Topic</option>
								<c:forEach var="t" items="${topics}">
									<option value="${t.id}"><c:out value="${t.name}" /></option>
								</c:forEach>
							</select>
						</div>
						<div class="form-group">
							<label>Total Marks</label> <input type="number" step="0.01"
								name="totalMarks" placeholder="100">
						</div>
					</div>
					<div class="form-group">
						<label>Due Date & Time (optional)</label> <input
							type="datetime-local" name="dueDate">
					</div>
					<div class="form-group">
						<label>Attachments</label> <input type="file" name="attachments"
							multiple>
					</div>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('classworkModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Assign /
							Publish</button>
					</div>
				</form>
			</div>
		</div>
	</c:if>

	<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>