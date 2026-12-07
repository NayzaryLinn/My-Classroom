<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<c:set var="cwStats" value="${cwStatsMap[cwItem.id]}" />

<div id="cw-card-${cwItem.id}" class="card cw-type-card cw-accordion-open mb-16">
	<!-- Clickable Card Header Bar -->
	<div class="cw-type-header" onclick="toggleClassworkCard(${cwItem.id}, event)">
		<div class="cw-type-header-left">
			<span class="stream-cw-icon stream-cw-icon-${cwItem.type}" aria-hidden="true">
				<c:choose>
					<c:when test="${cwItem.type == 'material'}">
						<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
							stroke="currentColor" stroke-width="1.9" stroke-linecap="round"
							stroke-linejoin="round">
							<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
							<path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
							<polyline points="12 2 12 9 14.5 7.5 17 9 17 2"></polyline>
						</svg>
					</c:when>
					<c:when test="${cwItem.type == 'question'}">
						<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
							stroke="currentColor" stroke-width="1.9" stroke-linecap="round"
							stroke-linejoin="round">
							<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
							<path d="M9.5 9a2.5 2.5 0 0 1 5 0c0 1.5-2.5 2-2.5 3.5"></path>
							<line x1="12" y1="15.5" x2="12.01" y2="15.5"></line>
						</svg>
					</c:when>
					<c:otherwise>
						<svg viewBox="0 0 24 24" width="18" height="18" fill="none"
							stroke="currentColor" stroke-width="1.9" stroke-linecap="round"
							stroke-linejoin="round">
							<path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path>
							<rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect>
							<line x1="8" y1="11" x2="16" y2="11"></line>
							<line x1="8" y1="15" x2="13" y2="15"></line>
						</svg>
					</c:otherwise>
				</c:choose>
			</span>
			<span class="cw-type-title">
				<span class="badge badge-xs badge-${cwItem.type} cw-kind-badge">${cwItem.type == 'material' ? 'Material' : (cwItem.type == 'question' ? 'Question' : 'Assignment')}</span>
				<span><c:out value="${cwItem.title}" /></span>
				<c:if test="${isTeacher && cwItem.status != 'published'}">
					<span class="badge badge-danger badge-xs">${cwItem.status}</span>
				</c:if>
			</span>
		</div>

		<div class="cw-type-header-right">
			<span class="muted xsmall cw-type-header-date" id="cw-meta-${cwItem.id}">
				<c:choose>
					<c:when test="${cwItem.type == 'assignment'}">
						<c:choose>
							<c:when test="${not empty cwItem.dueDate}">
								Due <span class="js-dt-stream">${cwItem.dueDate}</span>
							</c:when>
							<c:otherwise>No due date</c:otherwise>
						</c:choose>
					</c:when>
					<c:otherwise>
						Posted <span class="js-dt-stream">${cwItem.createdAt}</span>
					</c:otherwise>
				</c:choose>
			</span>
			<div class="ann-menu-wrap">
				<button type="button" class="kebab-btn ann-kebab-btn stream-kebab-btn"
					onclick="toggleStreamMenu(event, 'cwCardMenu-${cwItem.id}')"
					title="Options" aria-label="Options">&#8942;</button>
				<div id="cwCardMenu-${cwItem.id}"
					class="class-dropdown ann-dropdown stream-cw-dropdown hidden">
					<c:if test="${isTeacher}">
						<a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}?edit=true<c:if test='${not empty selectedTopicId}'>&topicId=${selectedTopicId}</c:if>"
							class="class-dropdown-item">Edit</a>
					</c:if>
					<button type="button" class="class-dropdown-item"
						onclick="copyClassworkLink('${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}', 'cwCardMenu-${cwItem.id}', 'cw-meta-${cwItem.id}')">Copy
						link</button>
					<c:if test="${isTeacher}">
						<form
							action="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}/delete"
							method="post"
							onsubmit="return confirm('Delete this ${cwItem.type}?');">
							<button type="submit" class="class-dropdown-item danger-item">Delete</button>
						</form>
					</c:if>
				</div>
			</div>
		</div>
	</div>

	<!-- Expandable Body + Footer tailored per Classwork Type -->
	<div id="cw-body-${cwItem.id}" class="cw-type-drawer">
		<c:choose>
			<c:when test="${cwItem.type == 'material'}">
				<!-- Material Body -->
				<div class="cw-type-body">
					<c:if test="${not empty cwItem.description}">
						<p class="cw-type-desc"><c:out value="${cwItem.description}" /></p>
					</c:if>
					<c:if test="${not empty cwItem.files}">
						<div class="attachment-list ${not empty cwItem.description ? 'mt-12' : ''}">
							<c:forEach var="f" items="${cwItem.files}">
								<a href="${pageContext.request.contextPath}${f.fileUrl}"
									target="_blank" class="attachment-chip"><jsp:include page="file_icon.jsp" /> <c:out
										value="${f.fileName}" />
								</a>
							</c:forEach>
						</div>
					</c:if>
				</div>
				<div class="cw-type-footer">
					<a
						href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}<c:if test='${not empty selectedTopicId}'>?topicId=${selectedTopicId}</c:if>"
						class="cw-type-footer-link">View material</a>
				</div>
			</c:when>

			<c:when test="${cwItem.type == 'question'}">
				<!-- Question Body -->
				<div class="cw-type-body cw-type-body-split">
					<div class="cw-type-body-left">
						<div class="cw-type-subline muted xsmall badge-inline-group">
							<span>
								<c:choose>
									<c:when test="${not empty cwItem.dueDate}">
										Due <span class="js-dt-stream">${cwItem.dueDate}</span>
									</c:when>
									<c:otherwise>No due date</c:otherwise>
								</c:choose>
								<c:if test="${not empty cwItem.totalMarks}"> &bull; ${cwItem.totalMarks} pts</c:if>
							</span>
							<span class="badge badge-question badge-xs">${cwItem.questionType == 'multiple_choice' ? 'Multiple choice' : 'Short answer'}</span>
						</div>
						<c:if test="${not empty cwItem.description}">
							<p class="cw-type-desc mt-12"><c:out value="${cwItem.description}" /></p>
						</c:if>
						<c:if test="${cwItem.questionType == 'multiple_choice' && not empty cwItem.optionList}">
							<ul class="cw-q-view-options mt-12">
								<c:forEach var="opt" items="${cwItem.optionList}">
									<li class="cw-q-view-option-row">
										<span class="cw-q-mc-radio" aria-hidden="true"></span>
										<span class="small"><c:out value="${opt}" /></span>
									</li>
								</c:forEach>
							</ul>
						</c:if>
						<c:if test="${not empty cwItem.files}">
							<div class="attachment-list mt-12">
								<c:forEach var="f" items="${cwItem.files}">
									<a href="${pageContext.request.contextPath}${f.fileUrl}"
										target="_blank" class="attachment-chip"><jsp:include page="file_icon.jsp" /> <c:out
											value="${f.fileName}" />
									</a>
								</c:forEach>
							</div>
						</c:if>
					</div>

					<c:if test="${isTeacher}">
						<div class="cw-type-stats">
							<div class="cw-type-stat-col">
								<span class="cw-type-stat-num">${not empty cwStats ? cwStats.toReview : 0}</span>
								<span class="cw-type-stat-label muted xsmall">To review</span>
							</div>
							<div class="cw-type-stat-col">
								<span class="cw-type-stat-num">${not empty cwStats ? cwStats.assigned : 0}</span>
								<span class="cw-type-stat-label muted xsmall">Assigned</span>
							</div>
						</div>
					</c:if>
				</div>
				<div class="cw-type-footer">
					<a
						href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}<c:if test='${not empty selectedTopicId}'>?topicId=${selectedTopicId}</c:if>"
						class="cw-type-footer-link">View question</a>
					<c:if test="${isTeacher}">
						<a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}?view=work<c:if test='${not empty selectedTopicId}'>&topicId=${selectedTopicId}</c:if>"
							class="cw-type-pill-btn">View responses</a>
					</c:if>
				</div>
			</c:when>

			<c:otherwise>
				<!-- Assignment Body -->
				<div class="cw-type-body cw-type-body-split">
					<div class="cw-type-body-left">
						<div class="cw-type-subline muted xsmall">
							Posted <span class="js-dt-stream">${cwItem.createdAt}</span>
							<c:if test="${not empty cwItem.totalMarks}"> &bull; ${cwItem.totalMarks} pts</c:if>
							<c:if test="${not empty cwItem.dueDate && !cwItem.lateSubmissionAllowed}">
								&bull; <span class="badge badge-danger badge-xs">No late submissions</span>
							</c:if>
						</div>
						<c:if test="${not empty cwItem.description}">
							<p class="cw-type-desc mt-12"><c:out value="${cwItem.description}" /></p>
						</c:if>
						<c:if test="${not empty cwItem.files}">
							<div class="attachment-list mt-12">
								<c:forEach var="f" items="${cwItem.files}">
									<a href="${pageContext.request.contextPath}${f.fileUrl}"
										target="_blank" class="attachment-chip"><jsp:include page="file_icon.jsp" /> <c:out
											value="${f.fileName}" />
									</a>
								</c:forEach>
							</div>
						</c:if>
					</div>

					<c:if test="${isTeacher}">
						<div class="cw-type-stats">
							<div class="cw-type-stat-col">
								<span class="cw-type-stat-num">${not empty cwStats ? cwStats.toReview : 0}</span>
								<span class="cw-type-stat-label muted xsmall">To review</span>
							</div>
							<div class="cw-type-stat-col">
								<span class="cw-type-stat-num">${not empty cwStats ? cwStats.assigned : 0}</span>
								<span class="cw-type-stat-label muted xsmall">Assigned</span>
							</div>
						</div>
					</c:if>
				</div>
				<div class="cw-type-footer">
					<a
						href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}<c:if test='${not empty selectedTopicId}'>?topicId=${selectedTopicId}</c:if>"
						class="cw-type-footer-link">View instructions</a>
					<c:if test="${isTeacher}">
						<a
							href="${pageContext.request.contextPath}/courses/${course.id}/classwork/${cwItem.id}?view=work<c:if test='${not empty selectedTopicId}'>&topicId=${selectedTopicId}</c:if>"
							class="cw-type-pill-btn">Review work</a>
					</c:if>
				</div>
			</c:otherwise>
		</c:choose>
	</div>
</div>
