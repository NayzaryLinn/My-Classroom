<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<div class="audience-box">
	<label class="audience-label">Who can see this announcement</label>
	<div class="audience-options">
		<label class="audience-radio">
			<input type="radio" name="visibility" value="all"
				<c:if test="${!audienceRestricted}">checked</c:if>
				onchange="toggleAudiencePicker(false, '${audiencePickerId}')">
			Everyone in class
		</label>
		<label class="audience-radio">
			<input type="radio" name="visibility" value="selected"
				<c:if test="${audienceRestricted}">checked</c:if>
				onchange="toggleAudiencePicker(true, '${audiencePickerId}')">
			Select specific people
		</label>
	</div>
	<div id="${audiencePickerId}"
		class="audience-picker ${audienceRestricted ? '' : 'hidden'}">
		<div class="audience-picker-actions">
			<span class="muted xsmall">Checked people can see this announcement; unchecked cannot.</span>
			<div class="btn-group">
				<button type="button" class="btn btn-xs btn-ghost"
					onclick="setAllAudienceCheckboxes(true, '${audiencePickerId}')">Select All</button>
				<button type="button" class="btn btn-xs btn-ghost"
					onclick="setAllAudienceCheckboxes(false, '${audiencePickerId}')">Clear All</button>
			</div>
		</div>
		<div class="audience-list">
			<c:set var="hasOtherMembers" value="false" />
			<c:forEach var="m" items="${courseMembers}">
				<c:if test="${m.user.id != sessionScope.loggedInUser.id}">
					<c:set var="hasOtherMembers" value="true" />
					<c:set var="isMemberChecked" value="${!audienceRestricted}" />
					<c:if test="${audienceRestricted && not empty audienceAllowedUserIds}">
						<c:forEach var="allowedUid" items="${audienceAllowedUserIds}">
							<c:if test="${allowedUid == m.user.id}">
								<c:set var="isMemberChecked" value="true" />
							</c:if>
						</c:forEach>
					</c:if>
					<label class="audience-member-row">
						<input type="checkbox" name="allowedUserIds" value="${m.user.id}"
							<c:if test="${isMemberChecked}">checked</c:if>>
						<span><c:out value="${m.user.fullName}" /></span>
						<span class="badge">${m.memberRole}</span>
					</label>
				</c:if>
			</c:forEach>
			<c:if test="${!hasOtherMembers}">
				<p class="muted xsmall">No other members in this class yet.</p>
			</c:if>
		</div>
	</div>
</div>
