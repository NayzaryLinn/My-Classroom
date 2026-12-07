package com.spring.service;

import com.spring.dto.AnnouncementDTO;
import com.spring.entity.AnnouncementEntity;
import com.spring.entity.UserEntity;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

public interface AnnouncementService {
	AnnouncementEntity createAnnouncement(AnnouncementDTO dto, MultipartFile[] files, UserEntity author)
			throws IOException;

	AnnouncementEntity updateAnnouncement(Integer id, AnnouncementDTO dto, UserEntity currentUser);

	void deleteAnnouncement(Integer id, UserEntity currentUser);

	void moveToTop(Integer id, UserEntity teacher);

	AnnouncementEntity findById(Integer id);

	List<AnnouncementEntity> getCourseAnnouncements(Integer courseId);

	List<AnnouncementEntity> getVisibleCourseAnnouncements(Integer courseId, Integer userId);

	boolean canUserViewAnnouncement(AnnouncementEntity announcement, Integer userId);
}