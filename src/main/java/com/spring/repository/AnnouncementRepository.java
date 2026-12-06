package com.spring.repository;

import com.spring.entity.AnnouncementEntity;
import java.util.List;

public interface AnnouncementRepository {

	void save(AnnouncementEntity announcement);

	void update(AnnouncementEntity announcement);

	void delete(AnnouncementEntity announcement);

	AnnouncementEntity findById(Integer id);

	List<AnnouncementEntity> findByCourseId(Integer courseId);
}