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
import com.spring.util.ValidationUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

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
		if (file.getSize() > 5 * 1024 * 1024) {
			throw new IllegalArgumentException("Class image must be smaller than 5 MB.");
		}
		FileStorageHelper.StoredFile stored = fileStorageHelper.storeFile(file, "courses");
		return stored != null ? stored.fileUrl : null;
	}

	private void validateCourseFields(CourseDTO dto) {
		if (dto == null || dto.getCourseName() == null || dto.getCourseName().isBlank()) {
			throw new IllegalArgumentException("Class Name is required");
		}
		if (dto.getCourseName().trim().length() > 150) {
			throw new IllegalArgumentException("Class Name must be 150 characters or fewer.");
		}
		if (dto.getSection() != null && dto.getSection().trim().length() > 100) {
			throw new IllegalArgumentException("Section must be 100 characters or fewer.");
		}
		if (dto.getSubject() != null && dto.getSubject().trim().length() > 100) {
			throw new IllegalArgumentException("Subject must be 100 characters or fewer.");
		}
	}

	@Override
	public CourseEntity createCourse(CourseDTO dto, MultipartFile classImageFile, UserEntity creator)
			throws IOException {
		validateCourseFields(dto);
		CourseEntity course = entityMapper.toCourseEntity(dto);
		course.setCourseName(dto.getCourseName().trim());
		course.setSection(ValidationUtils.trimToNull(dto.getSection()));
		course.setSubject(ValidationUtils.trimToNull(dto.getSubject()));
		course.setDescription(ValidationUtils.trimToNull(dto.getDescription()));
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

	public static void verifyCourseActive(CourseEntity course) {
		if (course == null || course.getClassStatus() == CourseEntity.ClassStatus.archived) {
			throw new IllegalStateException(
					"This class is archived and read-only. Restore the class to make changes.");
		}
	}

	@Override
	public CourseEntity updateCourse(Integer courseId, CourseDTO dto, MultipartFile classImageFile,
			UserEntity currentUser) throws IOException {
		CourseMemberEntity member = getActiveMembership(courseId, currentUser.getId());
		if (member == null || member.getMemberRole() != CourseMemberEntity.MemberRole.teacher) {
			throw new SecurityException("Only course teachers can update course details.");
		}
		CourseEntity course = courseRepository.findById(courseId);
		verifyCourseActive(course);
		validateCourseFields(dto);
		course.setCourseName(dto.getCourseName().trim());
		course.setSection(ValidationUtils.trimToNull(dto.getSection()));
		course.setSubject(ValidationUtils.trimToNull(dto.getSubject()));
		course.setDescription(ValidationUtils.trimToNull(dto.getDescription()));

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
		verifyCourseActive(course);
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
		verifyCourseActive(course);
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
		String cleanCode = courseCode.trim().toUpperCase();
		if (cleanCode.length() < 4 || !cleanCode.matches("^[A-Za-z0-9]+$")) {
			throw new IllegalArgumentException("Class code must be at least 4 letters or numbers.");
		}
		CourseEntity course = courseRepository.findByCourseCode(cleanCode);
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
	public Set<Integer> getMutedCourseIds(Integer userId) {
		Set<Integer> mutedIds = new HashSet<>();
		for (CourseMemberEntity cm : courseRepository.findActiveMembershipsByUserId(userId)) {
			if (cm.getMemberRole() == CourseMemberEntity.MemberRole.student
					&& Boolean.TRUE.equals(cm.getIsMuted())) {
				mutedIds.add(cm.getCourse().getId());
			}
		}
		return mutedIds;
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
		if (!ValidationUtils.isValidEmail(dto.getInvitedEmail())) {
			throw new IllegalArgumentException("Please enter a valid user email.");
		}
		CourseEntity course = courseRepository.findById(dto.getCourseId());
		verifyCourseActive(course);
		String email = dto.getInvitedEmail().trim().toLowerCase();
		UserEntity existingUser = userRepository.findByEmail(email);
		if (existingUser == null) {
			throw new IllegalArgumentException("No registered user account found with email: " + email);
		}
		CourseMemberEntity.MemberRole requestedRole;
		try {
			requestedRole = CourseMemberEntity.MemberRole.valueOf(dto.getInvitedRole());
		} catch (Exception ex) {
			throw new IllegalArgumentException("Please select a valid member role.");
		}

		CourseMemberEntity existingMember = getActiveMembership(course.getId(), existingUser.getId());
		if (existingMember != null) {
			if (existingMember.getMemberRole() == CourseMemberEntity.MemberRole.teacher) {
				throw new IllegalArgumentException("This user is already a teacher in this class.");
			}
			if (requestedRole == CourseMemberEntity.MemberRole.student) {
				throw new IllegalArgumentException("This user is already enrolled as a student in this class.");
			}
		}

		boolean alreadyPending = courseRepository.findPendingInvitationsByCourse(course.getId()).stream()
				.anyMatch(inv -> inv.getInvitedEmail() != null && inv.getInvitedEmail().equalsIgnoreCase(email)
						&& inv.getInvitedRole() == requestedRole);
		if (alreadyPending) {
			throw new IllegalArgumentException("A pending invitation has already been sent to " + email + ".");
		}

		InvitationEntity invitation = new InvitationEntity();
		invitation.setCourse(course);
		invitation.setTeacher(teacher);
		invitation.setInvitedUser(existingUser);
		invitation.setInvitedEmail(email);
		invitation.setInvitedRole(requestedRole);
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
	public InvitationEntity acceptInvitation(Integer invitationId, UserEntity user) {
		InvitationEntity inv = courseRepository.findInvitationById(invitationId);
		if (inv == null || !inv.getInvitedEmail().equalsIgnoreCase(user.getEmail())
				|| inv.getStatus() != InvitationEntity.InvitationStatus.pending) {
			throw new IllegalArgumentException("Invalid or expired invitation.");
		}
		verifyCourseActive(inv.getCourse());
		inv.setStatus(InvitationEntity.InvitationStatus.accepted);
		inv.setInvitedUser(user);
		inv.setRespondedAt(LocalDateTime.now());
		courseRepository.saveOrUpdateInvitation(inv);

		CourseMemberEntity member = courseRepository.findMember(inv.getCourse().getId(), user.getId());
		if (member == null) {
			member = new CourseMemberEntity();
			member.setCourse(inv.getCourse());
			member.setUser(user);
			member.setIsOwner(false);
		} else if (!Boolean.TRUE.equals(member.getIsOwner())) {
			member.setIsOwner(false);
		}
		member.setMemberRole(inv.getInvitedRole());
		member.setStatus(CourseMemberEntity.MemberStatus.active);
		member.setRemovedAt(null);
		member.setJoinedAt(LocalDateTime.now());
		courseRepository.saveOrUpdateMember(member);
		return inv;
	}

	@Override
	@Transactional(readOnly = true)
	public Map<Integer, String> getCourseTeachersDisplayMap(List<CourseEntity> courses) {
		Map<Integer, String> map = new HashMap<>();
		if (courses == null) {
			return map;
		}
		for (CourseEntity c : courses) {
			if (c != null && c.getId() != null) {
				map.put(c.getId(), getCourseTeachersDisplay(c.getId()));
			}
		}
		return map;
	}

	@Override
	@Transactional(readOnly = true)
	public String getCourseTeachersDisplay(Integer courseId) {
		return courseRepository.findActiveMembersByCourse(courseId).stream()
				.filter(m -> m.getMemberRole() == CourseMemberEntity.MemberRole.teacher && m.getUser() != null)
				.map(m -> m.getUser().getFullName())
				.collect(Collectors.joining(", "));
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
				verifyCourseActive(inv.getCourse());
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
			verifyCourseActive(target.getCourse());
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
			verifyCourseActive(target.getCourse());
			target.setIsMuted(!Boolean.TRUE.equals(target.getIsMuted()));
			courseRepository.saveOrUpdateMember(target);
		}
	}
}