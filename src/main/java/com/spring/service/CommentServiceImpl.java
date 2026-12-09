package com.spring.service;

import com.spring.dto.CommentDTO;
import com.spring.entity.*;
import com.spring.repository.AnnouncementRepository;
import com.spring.repository.ClassworkRepository;
import com.spring.repository.CommentRepository;
import com.spring.repository.CourseRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class CommentServiceImpl implements CommentService {

	@Autowired
	private CommentRepository commentRepository;

	@Autowired
	private CourseRepository courseRepository;

	@Autowired
	private AnnouncementRepository announcementRepository;

	@Autowired
	private ClassworkRepository classworkRepository;

	@Autowired
	private AnnouncementService announcementService;

	@Override
	public CommentEntity addComment(CommentDTO dto, UserEntity author) {
		if (dto.getCourseId() == null) {
			throw new IllegalArgumentException("Course is required.");
		}
		if (dto.getContent() == null || dto.getContent().isBlank()) {
			throw new IllegalArgumentException("Comment content cannot be empty.");
		}

		CourseMemberEntity m = courseRepository.findMember(dto.getCourseId(), author.getId());
		if (m == null || m.getStatus() != CourseMemberEntity.MemberStatus.active) {
			throw new SecurityException("Not an active course member.");
		}
		if (Boolean.TRUE.equals(m.getIsMuted())) {
			throw new SecurityException("You are muted and cannot post comments.");
		}

		CourseEntity course = courseRepository.findById(dto.getCourseId());
		if (course == null) {
			throw new IllegalArgumentException("Course not found.");
		}
		CourseServiceImpl.verifyCourseActive(course);

		CommentEntity.TargetType targetType = dto.getTargetType() != null && !dto.getTargetType().isBlank()
				? CommentEntity.TargetType.valueOf(dto.getTargetType())
				: CommentEntity.TargetType.course;

		if (targetType == CommentEntity.TargetType.announcement) {
			if (dto.getTargetId() == null) {
				throw new IllegalArgumentException("Announcement target is required.");
			}
			AnnouncementEntity ann = announcementRepository.findById(dto.getTargetId());
			if (ann == null || ann.getCourse() == null || !ann.getCourse().getId().equals(dto.getCourseId())) {
				throw new SecurityException("You cannot comment on an announcement outside this class.");
			}
			if (!announcementService.canUserViewAnnouncement(ann, author.getId())) {
				throw new SecurityException("You do not have access to comment on this announcement.");
			}
		} else if (targetType == CommentEntity.TargetType.classwork) {
			if (dto.getTargetId() == null) {
				throw new IllegalArgumentException("Classwork target is required.");
			}
			ClassworkEntity cw = classworkRepository.findById(dto.getTargetId());
			if (cw == null || cw.getCourse() == null || !cw.getCourse().getId().equals(dto.getCourseId())) {
				throw new SecurityException("You cannot comment on classwork outside this class.");
			}
			boolean isTeacher = m.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
			if (!isTeacher && cw.getStatus() != ClassworkEntity.ClassworkStatus.published) {
				throw new SecurityException("You do not have access to comment on this classwork.");
			}
		}

		CommentEntity comment = new CommentEntity();
		comment.setCourse(course);
		comment.setUser(author);
		comment.setTargetId(dto.getTargetId());
		comment.setTargetType(targetType);
		comment.setContent(dto.getContent().trim());

		if (dto.getReplyToCommentId() != null) {
			CommentEntity parent = commentRepository.findById(dto.getReplyToCommentId());
			if (parent == null || parent.getCourse() == null || !parent.getCourse().getId().equals(dto.getCourseId())) {
				throw new SecurityException("Cannot reply to a comment outside this class.");
			}
			comment.setReplyToComment(parent);
		}

		commentRepository.save(comment);
		return comment;
	}

	@Override
	public void deleteComment(Integer commentId, UserEntity currentUser) {
		CommentEntity comment = commentRepository.findById(commentId);
		if (comment == null)
			return;
		CourseMemberEntity m = courseRepository.findMember(comment.getCourse().getId(), currentUser.getId());
		if (m == null || m.getStatus() != CourseMemberEntity.MemberStatus.active) {
			throw new SecurityException("Not authorized to delete this comment.");
		}
		if (Boolean.TRUE.equals(m.getIsMuted())) {
			throw new SecurityException("You are muted and cannot perform actions in this class.");
		}
		boolean isAuthor = comment.getUser().getId().equals(currentUser.getId());
		boolean isTeacher = m.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		if (!isAuthor && !isTeacher) {
			throw new SecurityException("Not authorized to delete this comment.");
		}
		CourseServiceImpl.verifyCourseActive(comment.getCourse());
		commentRepository.delete(comment);
	}

	@Override
	@Transactional(readOnly = true)
	public List<CommentEntity> getCommentsForTarget(Integer courseId, CommentEntity.TargetType targetType,
			Integer targetId) {
		return commentRepository.findByCourseAndTarget(courseId, targetType, targetId);
	}

	@Override
	@Transactional(readOnly = true)
	public List<CommentEntity> getAllCourseComments(Integer courseId) {
		return commentRepository.findAllByCourseId(courseId);
	}
}