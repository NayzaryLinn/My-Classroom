<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<div class="form-group cw-attach-group">
	<label>Attach</label>
	<input type="file" id="${attachPrefix}AttachPicker"
		class="cw-sr-file-input" multiple tabindex="-1"
		onchange="addClassworkStagedFiles('${attachPrefix}', this)">
	<input type="file" id="${attachPrefix}AttachFiles" name="attachments"
		class="cw-sr-file-input" multiple tabindex="-1">
	<div class="cw-q-attach-tools">
		<label for="${attachPrefix}AttachPicker" class="cw-q-attach-btn"
			role="button" tabindex="0"
			onkeydown="if(event.key==='Enter'||event.key===' '){event.preventDefault();openClassworkAttachPicker('${attachPrefix}');}">
			<span class="cw-q-attach-circle" aria-hidden="true">
				<svg viewBox="0 0 24 24" width="20" height="20" fill="none"
					stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
					stroke-linejoin="round">
					<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
					<polyline points="17 8 12 3 7 8"></polyline>
					<line x1="12" y1="3" x2="12" y2="15"></line>
				</svg>
			</span>
			<span class="cw-q-attach-label">Upload</span>
		</label>
		<button type="button" id="${attachPrefix}ReuseBtn" class="cw-q-attach-btn"
			aria-expanded="false"
			onclick="toggleClassworkReusePicker('${attachPrefix}', this)">
			<span class="cw-q-attach-circle" aria-hidden="true">
				<svg viewBox="0 0 24 24" width="20" height="20" fill="none"
					stroke="currentColor" stroke-width="1.8" stroke-linecap="round"
					stroke-linejoin="round">
					<polyline points="17 1 21 5 17 9"></polyline>
					<path d="M3 11V9a4 4 0 0 1 4-4h14"></path>
					<polyline points="7 23 3 19 7 15"></polyline>
					<path d="M21 13v2a4 4 0 0 1-4 4H3"></path>
				</svg>
			</span>
			<span class="cw-q-attach-label">Reuse</span>
		</button>
	</div>
	<div id="${attachPrefix}AttachedList" class="selected-files-list hidden"></div>
</div>

<div id="${attachPrefix}ReusePicker" class="reuse-files-box hidden">
	<!-- Step 1: Course Selection List -->
	<div id="${attachPrefix}ReuseCoursesView">
		<div class="cw-reuse-picker-head">
			<label class="audience-label">Select a taught course to reuse files</label>
			<button type="button" class="btn btn-xs btn-ghost"
				onclick="toggleClassworkReusePicker('${attachPrefix}', document.getElementById('${attachPrefix}ReuseBtn'))">Done</button>
		</div>
		<div class="reuse-files-scroll">
			<c:choose>
				<c:when test="${empty reusableCourseGroups}">
					<p class="muted xsmall">No taught courses available.</p>
				</c:when>
				<c:otherwise>
					<c:forEach var="grp" items="${reusableCourseGroups}">
						<button type="button" class="cw-reuse-course-row"
							onclick="openReuseCourseBrowser('${attachPrefix}', ${grp.course.id})">
							<div class="cw-reuse-course-meta">
								<span class="cw-reuse-course-name"><c:out value="${grp.course.courseName}" /></span>
								<span class="muted xsmall">
									<c:if test="${not empty grp.course.section}"><c:out value="${grp.course.section}" /> &bull; </c:if>
									<c:choose>
										<c:when test="${grp.currentCourse}">Current class</c:when>
										<c:when test="${grp.course.classStatus == 'archived'}">Archived</c:when>
										<c:otherwise>Previously taught</c:otherwise>
									</c:choose>
									&bull; ${grp.fileCount} ${grp.fileCount == 1 ? 'file' : 'files'}
								</span>
							</div>
							<span class="cw-reuse-chevron" aria-hidden="true">&rsaquo;</span>
						</button>
					</c:forEach>
				</c:otherwise>
			</c:choose>
		</div>
	</div>

	<!-- Step 2: File Browser Per Selected Course -->
	<c:forEach var="grp" items="${reusableCourseGroups}">
		<div id="${attachPrefix}ReuseCoursePanel-${grp.course.id}"
			class="cw-reuse-course-panel hidden">
			<div class="cw-reuse-picker-head">
				<button type="button" class="btn btn-xs btn-ghost"
					onclick="backToReuseCourses('${attachPrefix}')">&larr; All courses</button>
				<span class="cw-reuse-active-course xsmall"><c:out value="${grp.course.courseName}" /></span>
				<button type="button" class="btn btn-xs btn-primary"
					onclick="toggleClassworkReusePicker('${attachPrefix}', document.getElementById('${attachPrefix}ReuseBtn'))">Done</button>
			</div>
			<div class="reuse-files-scroll">
				<c:choose>
					<c:when test="${grp.fileCount == 0 && grp.lessonCount == 0}">
						<p class="muted xsmall">No uploaded files or lessons found in this course.</p>
					</c:when>
					<c:otherwise>
						<c:if test="${grp.fileCount > 0}">
							<div class="cw-reuse-group-label muted xsmall">Course files</div>
							<c:forEach var="rc" items="${grp.items}">
								<c:forEach var="rf" items="${rc.files}">
									<label class="audience-member-row">
										<input type="checkbox" name="reusedFileIds" value="${rf.id}"
											data-reuse-kind="file"
											onchange="renderClassworkAttachedItems('${attachPrefix}')">
										<span class="js-reuse-label"><c:out value="${rf.fileName}" /></span>
										<span class="muted xsmall js-reuse-meta">(<c:out value="${grp.course.courseName}" /> &bull; <c:out value="${rc.title}" />)</span>
									</label>
								</c:forEach>
							</c:forEach>
						</c:if>
						<c:if test="${grp.lessonCount > 0}">
							<div class="cw-reuse-group-label muted xsmall">Lessons</div>
							<c:forEach var="rc" items="${grp.items}">
								<c:if test="${rc.type == 'material'}">
									<c:set var="rcFileCount" value="${fn:length(rc.files)}" />
									<label class="audience-member-row">
										<input type="checkbox" name="reusedLessonIds" value="${rc.id}"
											data-reuse-kind="lesson"
											onchange="renderClassworkAttachedItems('${attachPrefix}')">
										<span class="js-reuse-label"><c:out value="${rc.title}" /></span>
										<span class="muted xsmall js-reuse-meta">(<c:out value="${grp.course.courseName}" /> &bull; Lesson, ${rcFileCount} ${rcFileCount == 1 ? 'file' : 'files'})</span>
									</label>
								</c:if>
							</c:forEach>
						</c:if>
					</c:otherwise>
				</c:choose>
			</div>
		</div>
	</c:forEach>
</div>
