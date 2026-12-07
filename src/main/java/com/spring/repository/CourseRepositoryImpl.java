package com.spring.repository;

import com.spring.entity.CourseEntity;
import com.spring.entity.CourseMemberEntity;
import com.spring.entity.InvitationEntity;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class CourseRepositoryImpl implements CourseRepository {

	@Autowired
	private SessionFactory sessionFactory;

	private Session currentSession() {
		return sessionFactory.getCurrentSession();
	}

	@Override
	public void save(CourseEntity course) {
		currentSession().save(course);
	}

	@Override
	public void update(CourseEntity course) {
		currentSession().update(course);
	}

	@Override
	public void delete(CourseEntity course) {
		currentSession().delete(course);
	}

	@Override
	public CourseEntity findById(Integer id) {
		return currentSession().get(CourseEntity.class, id);
	}

	@Override
	public CourseEntity findByCourseCode(String courseCode) {
		return currentSession().createQuery("FROM CourseEntity c WHERE upper(c.courseCode) = :code", CourseEntity.class)
				.setParameter("code", courseCode.toUpperCase().trim()).uniqueResult();
	}

	@Override
	public List<CourseEntity> findActiveCoursesByUserId(Integer userId) {
		return currentSession().createQuery(
				"SELECT cm.course FROM CourseMemberEntity cm WHERE cm.user.id = :userId AND cm.status = :mStatus AND cm.course.classStatus = :cStatus ORDER BY cm.course.createdAt DESC",
				CourseEntity.class).setParameter("userId", userId)
				.setParameter("mStatus", CourseMemberEntity.MemberStatus.active)
				.setParameter("cStatus", CourseEntity.ClassStatus.active).getResultList();
	}

	@Override
	public List<CourseEntity> findArchivedCoursesByUserId(Integer userId) {
		return currentSession().createQuery(
				"SELECT cm.course FROM CourseMemberEntity cm WHERE cm.user.id = :userId AND cm.status = :mStatus AND cm.course.classStatus = :cStatus ORDER BY cm.course.updatedAt DESC",
				CourseEntity.class).setParameter("userId", userId)
				.setParameter("mStatus", CourseMemberEntity.MemberStatus.active)
				.setParameter("cStatus", CourseEntity.ClassStatus.archived).getResultList();
	}

	@Override
	public List<CourseMemberEntity> findActiveMembershipsByUserId(Integer userId) {
		return currentSession()
				.createQuery("FROM CourseMemberEntity cm WHERE cm.user.id = :userId AND cm.status = :status",
						CourseMemberEntity.class)
				.setParameter("userId", userId).setParameter("status", CourseMemberEntity.MemberStatus.active)
				.getResultList();
	}

	@Override
	public void saveOrUpdateMember(CourseMemberEntity member) {
		currentSession().saveOrUpdate(member);
	}

	@Override
	public CourseMemberEntity findMember(Integer courseId, Integer userId) {
		return currentSession()
				.createQuery("FROM CourseMemberEntity cm WHERE cm.course.id = :courseId AND cm.user.id = :userId",
						CourseMemberEntity.class)
				.setParameter("courseId", courseId).setParameter("userId", userId).uniqueResult();
	}

	@Override
	public CourseMemberEntity findMemberById(Integer memberId) {
		return currentSession().get(CourseMemberEntity.class, memberId);
	}

	@Override
	public List<CourseMemberEntity> findActiveMembersByCourse(Integer courseId) {
		return currentSession().createQuery(
				"FROM CourseMemberEntity cm WHERE cm.course.id = :courseId AND cm.status = :status ORDER BY cm.isOwner DESC, cm.joinedAt ASC",
				CourseMemberEntity.class).setParameter("courseId", courseId)
				.setParameter("status", CourseMemberEntity.MemberStatus.active).getResultList();
	}

	@Override
	public void saveOrUpdateInvitation(InvitationEntity invitation) {
		currentSession().saveOrUpdate(invitation);
	}

	@Override
	public InvitationEntity findInvitationById(Integer id) {
		return currentSession().get(InvitationEntity.class, id);
	}

	@Override
	public List<InvitationEntity> findPendingInvitationsByEmail(String email) {
		if (email == null || email.isBlank()) {
			return java.util.Collections.emptyList();
		}
		return currentSession().createQuery(
				"FROM InvitationEntity i WHERE lower(i.invitedEmail) = :email AND i.status = :status ORDER BY i.invitedAt DESC",
				InvitationEntity.class).setParameter("email", email.toLowerCase().trim())
				.setParameter("status", InvitationEntity.InvitationStatus.pending).getResultList();
	}

	@Override
	public List<InvitationEntity> findPendingInvitationsByCourse(Integer courseId) {
		return currentSession().createQuery(
				"FROM InvitationEntity i WHERE i.course.id = :courseId AND i.status = :status ORDER BY i.invitedAt DESC",
				InvitationEntity.class).setParameter("courseId", courseId)
				.setParameter("status", InvitationEntity.InvitationStatus.pending).getResultList();
	}
}