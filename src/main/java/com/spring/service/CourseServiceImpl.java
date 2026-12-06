package com.spring.service;

import com.spring.dto.CourseDTO;
import com.spring.dto.InvitationDTO;
import com.spring.entity.CourseEntity;
import com.spring.entity.CourseMemberEntity;
import com.spring.entity.InvitationEntity;
import com.spring.entity.UserEntity;
import com.spring.mapper.EntityMapper;
import com.spring.repository.CourseRepository;
import com.spring.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@Transactional
public class CourseServiceImpl implements CourseService {

	private static final String CODE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

	@Autowired
	private CourseRepository courseRepository;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private EntityMapper entityMapper;

	@Autowired
	private FileStorageHelper fileStorageHelper;

	private String generateUniqueCourseCode() {
		SecureRandom random = new SecureRandom();
		String code;
		do {
			StringBuilder sb = new StringBuilder(7);
			for (int i = 0; i < 7; i++) {
				sb.append(CODE_CHARS.charAt(random.nextInt(CODE_CHARS.length())));
			}
			code = sb.toString();
		} while (courseRepository.findByCourseCode(code) != null);
		return code;
	}

	private String storeCourseImageIfPresent(MultipartFile file) throws IOException {
		if (file == null || file.isEmpty()) {
			return null;
		}
		String contentType = file.getContentType();
		if (contentType == null || !contentType.startsWith("image/")) {
			throw new IllegalArgumentException("Class image must be a valid image file (PNG, JPG, GIF, or WebP).");
		}
		FileStorageHelper.StoredFile stored = fileStorageHelper.storeFile(file, "courses");
		return stored != null ? stored.fileUrl : null;
	}

	@Override
	public CourseEntity createCourse(CourseDTO dto, MultipartFile classImageFile, UserEntity creator)
			throws IOException {
		CourseEntity course = entityMapper.toCourseEntity(dto);
		course.setCourseCode(generateUniqueCourseCode());
		course.setCodeEnabled(true);
		course.setClassStatus(CourseEntity.ClassStatus.active);
		course.setCreatedBy(creator);

		String uploadedImageUrl = storeCourseImageIfPresent(classImageFile);
		if (uploadedImageUrl != null) {
			course.setClassImage(uploadedImageUrl);
		}

		courseRepository.save(course);

		CourseMemberEntity ownerMember = new CourseMemberEntity();
		ownerMember.setCourse(course);
		ownerMember.setUser(creator);
		ownerMember.setMemberRole(CourseMemberEntity.MemberRole.teacher);
		ownerMember.setIsOwner(true);
		ownerMember.setStatus(CourseMemberEntity.MemberStatus.active);
		ownerMember.setIsMuted(false);
		courseRepository.saveOrUpdateMember(ownerMember);

		return course;
	}

	@Override
	public CourseEntity updateCourse(Integer courseId, CourseDTO dto, MultipartFile classImageFile,
			UserEntity currentUser) throws IOException {
		CourseMemberEntity member = getActiveMembership(courseId, currentUser.getId());
		if (member == null || member.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only course teachers can update course details.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		course.setCourseName(dto.getCourseName().trim());
		course.setSection(dto.getSection());
		course.setSubject(dto.getSubject());
		course.setDescription(dto.getDescription());

		String uploadedImageUrl = storeCourseImageIfPresent(classImageFile);
		if (uploadedImageUrl != null) {
			course.setClassImage(uploadedImageUrl);
		}

		courseRepository.update(course);
		return course;
	}

	@Override
	public CourseEntity regenerateCourseCode(Integer courseId, UserEntity currentUser) {
		CourseMemberEntity member = getActiveMembership(courseId, currentUser.getId());
		if (member == null || member.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only teachers can manage or reset the course code.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		course.setCourseCode(generateUniqueCourseCode());
		course.setCodeEnabled(true);
		courseRepository.update(course);
		return course;
	}

	@Override
	public CourseEntity toggleCourseCodeEnabled(Integer courseId, UserEntity currentUser) {
		CourseMemberEntity member = getActiveMembership(courseId, currentUser.getId());
		if (member == null || member.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only teachers can manage the course code.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		boolean currentlyEnabled = !Boolean.FALSE.equals(course.getCodeEnabled());
		course.setCodeEnabled(!currentlyEnabled);
		courseRepository.update(course);
		return course;
	}

	@Override
	public void toggleArchiveCourse(Integer courseId, UserEntity currentUser) {
		CourseMemberEntity member = getActiveMembership(courseId, currentUser.getId());
		if (member == null || member.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only course teachers can archive or restore courses.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		course.setClassStatus(
				course.getClassStatus() == CourseEntity.ClassStatus.active ? CourseEntity.ClassStatus.archived
						: CourseEntity.ClassStatus.active);
		courseRepository.update(course);
	}

	@Override
	public void deleteCourse(Integer courseId, UserEntity currentUser) {
		CourseMemberEntity member = getActiveMembership(courseId, currentUser.getId());
		if (member == null || !Boolean.TRUE.equals(member.getIsOwner())) {
			throw new SecurityException("Only the course owner can permanently delete this class.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		courseRepository.delete(course);
	}

	@Override
	public CourseEntity joinCourseByCode(String courseCode, UserEntity student) {
		if (courseCode == null || courseCode.isBlank()) {
			throw new IllegalArgumentException("Please enter a class code.");
		}
		CourseEntity course = courseRepository.findByCourseCode(courseCode);
		if (course == null || course.getClassStatus() != CourseEntity.ClassStatus.active) {
			throw new IllegalArgumentException("Invalid or archived class code.");
		}
		if (Boolean.FALSE.equals(course.getCodeEnabled())) {
			throw new IllegalArgumentException("Class code is turned off for this class.");
		}
		CourseMemberEntity existing = courseRepository.findMember(course.getId(), student.getId());
		if (existing != null) {
			if (existing.getStatus() == CourseMemberEntity.MemberStatus.active) {
				throw new IllegalArgumentException("You are already enrolled in this class.");
			}
			existing.setStatus(CourseMemberEntity.MemberStatus.active);
			existing.setRemovedAt(null);
			existing.setJoinedAt(LocalDateTime.now());
			courseRepository.saveOrUpdateMember(existing);
			return course;
		}

		CourseMemberEntity newMember = new CourseMemberEntity();
		newMember.setCourse(course);
		newMember.setUser(student);
		newMember.setMemberRole(CourseMemberEntity.MemberRole.student);
		newMember.setIsOwner(false);
		newMember.setStatus(CourseMemberEntity.MemberStatus.active);
		newMember.setIsMuted(false);
		courseRepository.saveOrUpdateMember(newMember);
		return course;
	}

	@Override
	@Transactional(readOnly = true)
	public CourseEntity findById(Integer id) {
		return courseRepository.findById(id);
	}

	@Override
	@Transactional(readOnly = true)
	public List<CourseEntity> getActiveCourses(Integer userId) {
		return courseRepository.findActiveCoursesByUserId(userId);
	}

	@Override
	@Transactional(readOnly = true)
	public List<CourseEntity> getArchivedCourses(Integer userId) {
		return courseRepository.findArchivedCoursesByUserId(userId);
	}

	@Override
	@Transactional(readOnly = true)
	public Map<Integer, String> getUserCourseRoleMap(Integer userId) {
		Map<Integer, String> roleMap = new HashMap<>();
		for (CourseMemberEntity cm : courseRepository.findActiveMembershipsByUserId(userId)) {
			roleMap.put(cm.getCourse().getId(), cm.getMemberRole().name());
		}
		return roleMap;
	}

	@Override
	@Transactional(readOnly = true)
	public CourseMemberEntity getActiveMembership(Integer courseId, Integer userId) {
		CourseMemberEntity member = courseRepository.findMember(courseId, userId);
		if (member != null && member.getStatus() == CourseMemberEntity.MemberStatus.active) {
			return member;
		}
		return null;
	}

	@Override
	@Transactional(readOnly = true)
	public List<CourseMemberEntity> getCourseMembers(Integer courseId) {
		return courseRepository.findActiveMembersByCourse(courseId);
	}

	@Override
	public void inviteMember(InvitationDTO dto, UserEntity teacher) {
		CourseMemberEntity membership = getActiveMembership(dto.getCourseId(), teacher.getId());
		if (membership == null || membership.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only teachers can invite members.");
		}
		CourseEntity course = courseRepository.findById(dto.getCourseId());
		String email = dto.getInvitedEmail().trim().toLowerCase();
		UserEntity existingUser = userRepository.findByEmail(email);

		if (existingUser != null) {
			CourseMemberEntity existingMember = getActiveMembership(course.getId(), existingUser.getId());
			if (existingMember != null) {
				throw new IllegalArgumentException("This user is already a member of the class.");
			}
		}

		InvitationEntity invitation = new InvitationEntity();
		invitation.setCourse(course);
		invitation.setTeacher(teacher);
		invitation.setInvitedUser(existingUser);
		invitation.setInvitedEmail(email);
		invitation.setInvitedRole(CourseMemberEntity.MemberRole.valueOf(dto.getInvitedRole()));
		invitation.setInvitationCode(UUID.randomUUID().toString());
		invitation.setStatus(InvitationEntity.InvitationStatus.pending);
		courseRepository.saveOrUpdateInvitation(invitation);
	}

	@Override
	@Transactional(readOnly = true)
	public List<InvitationEntity> getPendingInvitationsForUser(String email) {
		return courseRepository.findPendingInvitationsByEmail(email);
	}

	@Override
	@Transactional(readOnly = true)
	public List<InvitationEntity> getPendingInvitationsForCourse(Integer courseId) {
		return courseRepository.findPendingInvitationsByCourse(courseId);
	}

	@Override
	public void acceptInvitation(Integer invitationId, UserEntity user) {
		InvitationEntity inv = courseRepository.findInvitationById(invitationId);
		if (inv == null || !inv.getInvitedEmail().equalsIgnoreCase(user.getEmail())
				|| inv.getStatus() != InvitationEntity.InvitationStatus.pending) {
			throw new IllegalArgumentException("Invalid or expired invitation.");
		}
		inv.setStatus(InvitationEntity.InvitationStatus.accepted);
		inv.setInvitedUser(user);
		inv.setRespondedAt(LocalDateTime.now());
		courseRepository.saveOrUpdateInvitation(inv);

		CourseMemberEntity member = courseRepository.findMember(inv.getCourse().getId(), user.getId());
		if (member == null) {
			member = new CourseMemberEntity();
			member.setCourse(inv.getCourse());
			member.setUser(user);
		}
		member.setMemberRole(inv.getInvitedRole());
		member.setIsOwner(false);
		member.setStatus(CourseMemberEntity.MemberStatus.active);
		member.setRemovedAt(null);
		member.setJoinedAt(LocalDateTime.now());
		courseRepository.saveOrUpdateMember(member);
	}

	@Override
	public void rejectInvitation(Integer invitationId, UserEntity user) {
		InvitationEntity inv = courseRepository.findInvitationById(invitationId);
		if (inv != null && inv.getInvitedEmail().equalsIgnoreCase(user.getEmail())) {
			inv.setStatus(InvitationEntity.InvitationStatus.rejected);
			inv.setRespondedAt(LocalDateTime.now());
			courseRepository.saveOrUpdateInvitation(inv);
		}
	}

	@Override
	public void cancelInvitation(Integer invitationId, UserEntity teacher) {
		InvitationEntity inv = courseRepository.findInvitationById(invitationId);
		if (inv != null) {
			CourseMemberEntity membership = getActiveMembership(inv.getCourse().getId(), teacher.getId());
			if (membership != null && membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher) {
				inv.setStatus(InvitationEntity.InvitationStatus.cancelled);
				inv.setRespondedAt(LocalDateTime.now());
				courseRepository.saveOrUpdateInvitation(inv);
			}
		}
	}

	@Override
	public void removeMember(Integer courseId, Integer memberId, UserEntity teacher) {
		CourseMemberEntity teacherMembership = getActiveMembership(courseId, teacher.getId());
		if (teacherMembership == null || teacherMembership.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only teachers can remove members.");
		}
		CourseMemberEntity target = courseRepository.findMemberById(memberId);
		if (target != null && target.getCourse().getId().equals(courseId)
				&& !Boolean.TRUE.equals(target.getIsOwner())) {
			target.setStatus(CourseMemberEntity.MemberStatus.removed);
			target.setRemovedAt(LocalDateTime.now());
			courseRepository.saveOrUpdateMember(target);
		}
	}

	@Override
	public void toggleMuteStudent(Integer courseId, Integer memberId, UserEntity teacher) {
		CourseMemberEntity teacherMembership = getActiveMembership(courseId, teacher.getId());
		if (teacherMembership == null || teacherMembership.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only teachers can mute or unmute students.");
		}
		CourseMemberEntity target = courseRepository.findMemberById(memberId);
		if (target != null && target.getCourse().getId().equals(courseId)
				&& target.getMemberRole() == CourseMemberEntity.MemberRole.student) {
			target.setIsMuted(!Boolean.TRUE.equals(target.getIsMuted()));
			courseRepository.saveOrUpdateMember(target);
		}
	}
}