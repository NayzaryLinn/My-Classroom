package com.spring.repository;

import com.spring.entity.CourseEntity;
import com.spring.entity.CourseMemberEntity;
import com.spring.entity.InvitationEntity;

import java.util.List;

public interface CourseRepository {
	public void save(CourseEntity course);

	public void update(CourseEntity course);

	public void delete(CourseEntity course);

	public CourseEntity findById(Integer id);

	public CourseEntity findByCourseCode(String courseCode);

	public List<CourseEntity> findActiveCoursesByUserId(Integer userId);

	public List<CourseEntity> findArchivedCoursesByUserId(Integer userId);

	public List<CourseMemberEntity> findActiveMembershipsByUserId(Integer userId);

	public void saveOrUpdateMember(CourseMemberEntity member);

	public CourseMemberEntity findMember(Integer courseId, Integer userId);

	public CourseMemberEntity findMemberById(Integer memberId);

	public List<CourseMemberEntity> findActiveMembersByCourse(Integer courseId);

	public void saveOrUpdateInvitation(InvitationEntity invitation);

	public InvitationEntity findInvitationById(Integer id);

	public List<InvitationEntity> findPendingInvitationsByEmail(String email);

	public List<InvitationEntity> findPendingInvitationsByCourse(Integer courseId);
}