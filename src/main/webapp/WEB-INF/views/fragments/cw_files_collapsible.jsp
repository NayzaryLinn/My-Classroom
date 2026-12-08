<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<c:if test="${not empty cwItem.files}">
	<div class="cw-files-section ${cwFilesSpacingClass}">
		<div class="cw-files-bar">
			<button type="button" class="cw-files-toggle-btn"
				onclick="toggleCardFilesGroup(this)" aria-expanded="false">
				<span class="cw-chevron" aria-hidden="true">&#9662;</span>
				<span>Files (${fn:length(cwItem.files)})</span>
			</button>
		</div>
		<div class="cw-collapse-panel cw-files-body is-collapsed">
			<div class="cw-collapse-inner">
				<div class="cw-file-items-list">
					<c:forEach var="f" items="${cwItem.files}">
						<div class="cw-file-item">
							<div class="cw-file-item-bar">
								<button type="button" class="cw-file-item-toggle"
									onclick="toggleSingleClassworkFile(this)" aria-expanded="true"
									title="Collapse or expand file">
									<jsp:include page="file_icon.jsp" />
									<span class="cw-file-item-name"><c:out value="${f.fileName}" /></span>
									<span class="cw-chevron" aria-hidden="true">&#9662;</span>
								</button>
							</div>
							<div class="cw-collapse-panel cw-file-body">
								<div class="cw-collapse-inner">
									<div class="cw-file-body-actions">
										<c:choose>
											<c:when test="${course.classStatus == 'archived'}">
												<span class="attachment-chip cw-file-open-link is-disabled"
													aria-disabled="true"
													title="File access is disabled while this class is archived">
													<jsp:include page="file_icon.jsp" />
													<span><c:out value="${f.fileName}" /> (Archived)</span>
												</span>
											</c:when>
											<c:otherwise>
												<a href="${pageContext.request.contextPath}${f.fileUrl}"
													target="_blank" class="attachment-chip cw-file-open-link">
													<jsp:include page="file_icon.jsp" />
													<span>Open <c:out value="${f.fileName}" /></span>
												</a>
											</c:otherwise>
										</c:choose>
									</div>
								</div>
							</div>
						</div>
					</c:forEach>
				</div>
			</div>
		</div>
	</div>
</c:if>
