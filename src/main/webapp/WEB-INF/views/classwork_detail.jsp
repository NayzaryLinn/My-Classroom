<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="hasSidebar" value="true" scope="request" />
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title><c:out value="${cw.title}" /> - Classwork</title>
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

			<div class="detail-layout">
				<!-- Left: Classwork Instructions & Class Comments -->
				<div class="detail-main">
					<div class="card mb-20">
						<div class="form-row-between">
							<div>
								<span class="badge badge-${cw.type}">${cw.type}</span>
								<c:if test="${not empty cw.topic}">
									<span class="badge"><c:out value="${cw.topic.name}" /></span>
								</c:if>
							</div>
							<c:if test="${isTeacher}">
								<div class="btn-group">
									<button type="button" class="btn btn-sm btn-outline"
										onclick="toggleModal('editCwModal')">Edit</button>
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/delete"
										method="post"
										onsubmit="return confirm('Delete this classwork?');">
										<button type="submit" class="btn btn-sm btn-danger">Delete</button>
									</form>
								</div>
							</c:if>
						</div>

						<h1 class="mt-12">
							<c:out value="${cw.title}" />
						</h1>
						<div class="post-author mt-12 mb-16">
							<c:choose>
								<c:when test="${not empty cw.createdBy.profileImage}">
									<img
										src="${pageContext.request.contextPath}${cw.createdBy.profileImage}"
										alt="${cw.createdBy.fullName}" class="avatar-img sm">
								</c:when>
								<c:otherwise>
									<span class="avatar-circle sm">${cw.createdBy.fullName.substring(0,1).toUpperCase()}</span>
								</c:otherwise>
							</c:choose>
							<div class="muted small">
								Posted by <strong><c:out
										value="${cw.createdBy.fullName}" /></strong>
								<c:if test="${not empty cw.totalMarks}"> • <strong>${cw.totalMarks}
										points</strong>
								</c:if>
								<c:if test="${not empty cw.dueDate}"> • Due: ${cw.dueDate}</c:if>
							</div>
						</div>

						<hr class="divider">
						<p class="pre-wrap">
							<c:out value="${cw.description}" />
						</p>

						<c:if test="${not empty cw.files}">
							<div class="attachment-list mt-16">
								<c:forEach var="f" items="${cw.files}">
									<a href="${pageContext.request.contextPath}${f.fileUrl}"
										target="_blank" class="attachment-chip"> &#128206; <c:out
											value="${f.fileName}" />
									</a>
								</c:forEach>
							</div>
						</c:if>
					</div>

					<!-- Class Comments on Classwork -->
					<div class="card">
						<h4>Class Comments</h4>
						<c:forEach var="cmt" items="${comments}">
							<div class="comment-item">
								<div class="comment-author-wrap">
									<c:choose>
										<c:when test="${not empty cmt.user.profileImage}">
											<img
												src="${pageContext.request.contextPath}${cmt.user.profileImage}"
												alt="${cmt.user.fullName}" class="avatar-img sm">
										</c:when>
										<c:otherwise>
											<span class="avatar-circle sm">${cmt.user.fullName.substring(0,1).toUpperCase()}</span>
										</c:otherwise>
									</c:choose>
									<div>
										<strong><c:out value="${cmt.user.fullName}" /></strong> <span
											class="muted xsmall">${cmt.createdAt}</span>
										<div>
											<c:out value="${cmt.content}" />
										</div>
									</div>
								</div>
								<c:if
									test="${isTeacher || cmt.user.id == sessionScope.loggedInUser.id}">
									<form
										action="${pageContext.request.contextPath}/courses/${course.id}/comments/${cmt.id}/delete"
										method="post">
										<input type="hidden" name="redirectUrl"
											value="/courses/${course.id}/classwork/${cw.id}">
										<button type="submit" class="btn btn-xs btn-ghost">&times;</button>
									</form>
								</c:if>
							</div>
						</c:forEach>

						<c:if test="${!membership.isMuted}">
							<form
								action="${pageContext.request.contextPath}/courses/${course.id}/comments/add"
								method="post" class="comment-form mt-12">
								<input type="hidden" name="targetType" value="classwork">
								<input type="hidden" name="targetId" value="${cw.id}"> <input
									type="hidden" name="redirectUrl"
									value="/courses/${course.id}/classwork/${cw.id}"> <input
									type="text" name="content" required
									placeholder="Add a class comment...">
								<button type="submit" class="btn btn-sm btn-primary">Post</button>
							</form>
						</c:if>
					</div>
				</div>

				<!-- Right: Student Submission Box OR Teacher Grading Panel -->
				<div class="detail-sidebar">
					<c:choose>
						<c:when test="${!isTeacher}">
							<div class="card">
								<div class="form-row-between">
									<h3>Your Work</h3>
									<span class="badge"> <c:choose>
											<c:when test="${not empty mySubmission}">${mySubmission.status}</c:when>
											<c:otherwise>Assigned</c:otherwise>
										</c:choose>
									</span>
								</div>

								<c:if
									test="${not empty mySubmission && not empty mySubmission.marks}">
									<div class="grade-box">
										Grade: <strong>${mySubmission.marks}</strong>
										<c:if test="${not empty cw.totalMarks}"> / ${cw.totalMarks}</c:if>
										<c:if test="${not empty mySubmission.feedback}">
											<div class="small mt-4">
												Feedback:
												<c:out value="${mySubmission.feedback}" />
											</div>
										</c:if>
									</div>
								</c:if>

								<c:if
									test="${not empty mySubmission && not empty mySubmission.files}">
									<div class="attachment-list mb-16">
										<c:forEach var="sf" items="${mySubmission.files}">
											<a href="${pageContext.request.contextPath}${sf.fileUrl}"
												target="_blank" class="attachment-chip"> &#128196; <c:out
													value="${sf.fileName}" />
											</a>
										</c:forEach>
									</div>
								</c:if>

								<form
									action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/submit"
									method="post" enctype="multipart/form-data"
									class="form-stack mt-12">
									<div class="form-group">
										<label>Upload Files</label> <input type="file"
											name="attachments" multiple>
									</div>
									<div class="form-group">
										<label>Private Note / Answer</label>
										<textarea name="comment" rows="3"
											placeholder="Add your answer or private comment..."><c:out
												value="${mySubmission.comment}" /></textarea>
									</div>
									<button type="submit" class="btn btn-primary btn-block">
										${not empty mySubmission ? 'Resubmit Work' : 'Turn In'}</button>
								</form>
							</div>
						</c:when>

						<c:otherwise>
							<div class="card">
								<h3>Student Submissions (${submissions.size()})</h3>
								<c:choose>
									<c:when test="${empty submissions}">
										<p class="muted small">No students have turned in work
											yet.</p>
									</c:when>
									<c:otherwise>
										<c:forEach var="sub" items="${submissions}">
											<div class="submission-card">
												<div class="form-row-between">
													<div class="post-author">
														<c:choose>
															<c:when test="${not empty sub.student.profileImage}">
																<img
																	src="${pageContext.request.contextPath}${sub.student.profileImage}"
																	alt="${sub.student.fullName}" class="avatar-img sm">
															</c:when>
															<c:otherwise>
																<span class="avatar-circle sm">${sub.student.fullName.substring(0,1).toUpperCase()}</span>
															</c:otherwise>
														</c:choose>
														<strong><c:out value="${sub.student.fullName}" /></strong>
													</div>
													<span class="badge">${sub.status}</span>
												</div>
												<div class="muted xsmall mt-4">Submitted:
													${sub.submittedAt}</div>
												<c:if test="${not empty sub.comment}">
													<p class="small mt-4">
														<c:out value="${sub.comment}" />
													</p>
												</c:if>
												<c:forEach var="sf" items="${sub.files}">
													<a href="${pageContext.request.contextPath}${sf.fileUrl}"
														target="_blank" class="attachment-chip"> &#128196; <c:out
															value="${sf.fileName}" />
													</a>
												</c:forEach>

												<form
													action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/grade/${sub.id}"
													method="post" class="form-stack mt-12">
													<div class="form-row-2">
														<input type="number" step="0.01" name="marks"
															value="${sub.marks}" placeholder="Marks" required>
														<select name="status">
															<option value="graded"
																${sub.status == 'graded' ? 'selected' : ''}>Graded</option>
															<option value="returned"
																${sub.status == 'returned' ? 'selected' : ''}>Returned</option>
														</select>
													</div>
													<input type="text" name="feedback"
														value="<c:out value='${sub.feedback}'/>"
														placeholder="Feedback to student...">
													<button type="submit" class="btn btn-sm btn-primary">Save
														Grade</button>
												</form>
											</div>
										</c:forEach>
									</c:otherwise>
								</c:choose>
							</div>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</main>
	</div>

	<!-- Edit Classwork Modal -->
	<c:if test="${isTeacher}">
		<div id="editCwModal" class="modal hidden">
			<div class="modal-content">
				<div class="modal-header">
					<h3>Edit Classwork</h3>
					<button type="button" class="close-btn"
						onclick="toggleModal('editCwModal')">&times;</button>
				</div>
				<form
					action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cw.id}/edit"
					method="post" enctype="multipart/form-data" class="form-stack">
					<div class="form-group">
						<label>Type</label> <select name="type">
							<option value="assignment"
								${cw.type == 'assignment' ? 'selected' : ''}>Assignment</option>
							<option value="material"
								${cw.type == 'material' ? 'selected' : ''}>Material</option>
							<option value="question"
								${cw.type == 'question' ? 'selected' : ''}>Question</option>
						</select>
					</div>
					<div class="form-group">
						<label>Title *</label> <input type="text" name="title" required
							value="<c:out value='${cw.title}'/>">
					</div>
					<div class="form-group">
						<label>Description</label>
						<textarea name="description" rows="4"><c:out
								value="${cw.description}" /></textarea>
					</div>
					<div class="form-row-2">
						<div class="form-group">
							<label>Topic</label> <select name="topicId">
								<option value="">No Topic</option>
								<c:forEach var="t" items="${topics}">
									<option value="${t.id}"
										${not empty cw.topic && cw.topic.id == t.id ? 'selected' : ''}>
										<c:out value="${t.name}" />
									</option>
								</c:forEach>
							</select>
						</div>
						<div class="form-group">
							<label>Total Marks</label> <input type="number" step="0.01"
								name="totalMarks" value="${cw.totalMarks}">
						</div>
					</div>
					<div class="form-group">
						<label>Due Date</label> <input type="datetime-local"
							name="dueDate" value="${cwDTO.dueDate}">
					</div>
					<div class="form-group">
						<label>Add More Attachments</label> <input type="file"
							name="attachments" multiple>
					</div>
					<div class="modal-actions">
						<button type="button" class="btn btn-ghost"
							onclick="toggleModal('editCwModal')">Cancel</button>
						<button type="submit" class="btn btn-primary">Save
							Changes</button>
					</div>
				</form>
			</div>
		</div>
	</c:if>

	<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>