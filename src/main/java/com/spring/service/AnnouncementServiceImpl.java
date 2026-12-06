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
import java.util.List;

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

		CourseEntity course = courseRepository.findById(dto.getCourseId());
		AnnouncementEntity announcement = new AnnouncementEntity();
		announcement.setCourse(course);
		announcement.setPostedBy(author);
		announcement.setTitle(
				dto.getTitle() != null && !dto.getTitle().isBlank() ? dto.getTitle().trim() : "Class Announcement");
		announcement.setContent(dto.getContent().trim());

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

	@Override
	public AnnouncementEntity updateAnnouncement(Integer id, AnnouncementDTO dto, UserEntity currentUser) {
		AnnouncementEntity announcement = announcementRepository.findById(id);
		if (announcement == null)
			return null;
		CourseMemberEntity membership = courseRepository.findMember(announcement.getCourse().getId(),
				currentUser.getId());
		boolean isAuthor = announcement.getPostedBy().getId().equals(currentUser.getId());
		boolean isTeacher = membership != null && membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		if (!isAuthor && !isTeacher) {
			throw new SecurityException("Not authorized to edit this announcement.");
		}
		announcement.setTitle(dto.getTitle().trim());
		announcement.setContent(dto.getContent().trim());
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
		boolean isAuthor = announcement.getPostedBy().getId().equals(currentUser.getId());
		boolean isTeacher = membership != null && membership.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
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
}