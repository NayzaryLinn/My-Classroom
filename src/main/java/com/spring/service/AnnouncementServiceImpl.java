package com.spring.service;

import com.spring.dto.AnnouncementDTO;
import com.spring.entity.*;
import com.spring.repository.AnnouncementRepository;
import com.spring.repository.CourseRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional
public class AnnouncementServiceImpl implements AnnouncementService {

	@Autowired
	private AnnouncementRepository announcementRepository;

	@Autowired
	private CourseRepository courseRepository;

	@Autowired
	private FileStorageHelper fileStorageHelper;

	@Override
	public AnnouncementEntity createAnnouncement(AnnouncementDTO dto, MultipartFile[] files, UserEntity author)
			throws IOException {
		CourseMemberEntity membership = courseRepository.findMember(dto.getCourseId(), author.getId());
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active) {
			throw new SecurityException("You are not an active member of this course.");
		}
		if (Boolean.TRUE.equals(membership.getIsMuted())) {
			throw new SecurityException("You have been muted by the teacher and cannot post.");
		}
		if (dto.getContent() == null || dto.getContent().isBlank()) {
			throw new IllegalArgumentException("Announcement content is required.");
		}

		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		CourseEntity course = courseRepository.findById(dto.getCourseId());
		AnnouncementEntity announcement = new AnnouncementEntity();
		announcement.setCourse(course);
		announcement.setPostedBy(author);
		announcement.setTitle(
				dto.getTitle() != null && !dto.getTitle().isBlank() ? dto.getTitle().trim() : "Class Announcement");
		announcement.setContent(dto.getContent().trim());
		applyVisibility(announcement, dto, isTeacher);

		if (files != null) {
			for (MultipartFile file : files) {
				FileStorageHelper.StoredFile stored = fileStorageHelper.storeFile(file, "announcements");
				if (stored != null) {
					AnnouncementFileEntity fileEntity = new AnnouncementFileEntity();
					fileEntity.setAnnouncement(announcement);
					fileEntity.setFileName(stored.fileName);
					fileEntity.setFileUrl(stored.fileUrl);
					fileEntity.setFileType(stored.fileType);
					fileEntity.setFileSize(stored.fileSize);
					announcement.getFiles().add(fileEntity);
				}
			}
		}

		announcementRepository.save(announcement);
		return announcement;
	}

	private void applyVisibility(AnnouncementEntity announcement, AnnouncementDTO dto, boolean isTeacher) {
		if (!isTeacher || !"selected".equalsIgnoreCase(dto.getVisibility())) {
			announcement.setRestricted(false);
			announcement.getAllowedUserIds().clear();
			return;
		}
		Set<Integer> activeMemberUserIds = courseRepository.findActiveMembersByCourse(announcement.getCourse().getId())
				.stream().map(m -> m.getUser().getId()).collect(Collectors.toSet());
		Set<Integer> allowed = new HashSet<>();
		if (dto.getAllowedUserIds() != null) {
			for (Integer uid : dto.getAllowedUserIds()) {
				if (uid != null && activeMemberUserIds.contains(uid)) {
					allowed.add(uid);
				}
			}
		}
		announcement.setRestricted(true);
		announcement.getAllowedUserIds().clear();
		announcement.getAllowedUserIds().addAll(allowed);
	}

	@Override
	public AnnouncementEntity updateAnnouncement(Integer id, AnnouncementDTO dto, UserEntity currentUser) {
		AnnouncementEntity announcement = announcementRepository.findById(id);
		if (announcement == null)
			return null;
		CourseMemberEntity membership = courseRepository.findMember(announcement.getCourse().getId(),
				currentUser.getId());
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active) {
			throw new SecurityException("Not authorized to edit this announcement.");
		}
		boolean isAuthor = announcement.getPostedBy().getId().equals(currentUser.getId());
		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		if (!isAuthor && !isTeacher) {
			throw new SecurityException("Not authorized to edit this announcement.");
		}
		if (dto.getContent() == null || dto.getContent().isBlank()) {
			throw new IllegalArgumentException("Announcement content is required.");
		}
		announcement.setTitle(
				dto.getTitle() != null && !dto.getTitle().isBlank() ? dto.getTitle().trim() : "Class Announcement");
		announcement.setContent(dto.getContent().trim());
		if (isTeacher && dto.getVisibility() != null && !dto.getVisibility().isBlank()) {
			applyVisibility(announcement, dto, true);
		}
		announcementRepository.update(announcement);
		return announcement;
	}

	@Override
	public void deleteAnnouncement(Integer id, UserEntity currentUser) {
		AnnouncementEntity announcement = announcementRepository.findById(id);
		if (announcement == null)
			return;
		CourseMemberEntity membership = courseRepository.findMember(announcement.getCourse().getId(),
				currentUser.getId());
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active) {
			throw new SecurityException("Not authorized to delete this announcement.");
		}
		boolean isAuthor = announcement.getPostedBy().getId().equals(currentUser.getId());
		boolean isTeacher = membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		if (!isAuthor && !isTeacher) {
			throw new SecurityException("Not authorized to delete this announcement.");
		}
		announcementRepository.delete(announcement);
	}

	@Override
	@Transactional(readOnly = true)
	public AnnouncementEntity findById(Integer id) {
		return announcementRepository.findById(id);
	}

	@Override
	@Transactional(readOnly = true)
	public List<AnnouncementEntity> getCourseAnnouncements(Integer courseId) {
		return announcementRepository.findByCourseId(courseId);
	}

	@Override
	@Transactional(readOnly = true)
	public List<AnnouncementEntity> getVisibleCourseAnnouncements(Integer courseId, Integer userId) {
		CourseMemberEntity membership = courseRepository.findMember(courseId, userId);
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active) {
			return List.of();
		}
		return announcementRepository.findByCourseId(courseId).stream()
				.filter(ann -> canViewWithinMembership(ann, userId)).collect(Collectors.toList());
	}

	@Override
	@Transactional(readOnly = true)
	public boolean canUserViewAnnouncement(AnnouncementEntity announcement, Integer userId) {
		if (announcement == null || userId == null || announcement.getCourse() == null) {
			return false;
		}
		CourseMemberEntity membership = courseRepository.findMember(announcement.getCourse().getId(), userId);
		if (membership == null || membership.getStatus() != CourseMemberEntity.MemberStatus.active) {
			return false;
		}
		return canViewWithinMembership(announcement, userId);
	}

	private boolean canViewWithinMembership(AnnouncementEntity announcement, Integer userId) {
		if (!Boolean.TRUE.equals(announcement.getRestricted())) {
			return true;
		}
		if (announcement.getPostedBy() != null && announcement.getPostedBy().getId().equals(userId)) {
			return true;
		}
		return announcement.getAllowedUserIds() != null && announcement.getAllowedUserIds().contains(userId);
	}
}