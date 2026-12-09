package com.spring.service;

import com.spring.dto.CourseDTO;
import com.spring.dto.InvitationDTO;
import com.spring.entity.CourseEntity;
import com.spring.entity.CourseMemberEntity;
import com.spring.entity.InvitationEntity;
import com.spring.entity.UserEntity;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.Set;

public interface CourseService {
	CourseEntity createCourse(CourseDTO dto, MultipartFile classImageFile, UserEntity creator) throws IOException;

	CourseEntity updateCourse(Integer courseId, CourseDTO dto, MultipartFile classImageFile, UserEntity currentUser)
			throws IOException;

	CourseEntity regenerateCourseCode(Integer courseId, UserEntity currentUser);

	CourseEntity toggleCourseCodeEnabled(Integer courseId, UserEntity currentUser);

	void toggleArchiveCourse(Integer courseId, UserEntity currentUser);

	void deleteCourse(Integer courseId, UserEntity currentUser);

	CourseEntity joinCourseByCode(String courseCode, UserEntity student);

	CourseEntity findById(Integer id);

	List<CourseEntity> getActiveCourses(Integer userId);

	List<CourseEntity> getArchivedCourses(Integer userId);

	Map<Integer, String> getUserCourseRoleMap(Integer userId);

	Set<Integer> getMutedCourseIds(Integer userId);

	CourseMemberEntity getActiveMembership(Integer courseId, Integer userId);

	List<CourseMemberEntity> getCourseMembers(Integer courseId);

	void inviteMember(InvitationDTO dto, UserEntity teacher);

	List<InvitationEntity> getPendingInvitationsForUser(String email);

	List<InvitationEntity> getPendingInvitationsForCourse(Integer courseId);

	InvitationEntity acceptInvitation(Integer invitationId, UserEntity user);

	void rejectInvitation(Integer invitationId, UserEntity user);

	Map<Integer, String> getCourseTeachersDisplayMap(List<CourseEntity> courses);

	String getCourseTeachersDisplay(Integer courseId);

	void cancelInvitation(Integer invitationId, UserEntity teacher);

	void removeMember(Integer courseId, Integer memberId, UserEntity teacher);

	void toggleMuteStudent(Integer courseId, Integer memberId, UserEntity teacher);
}