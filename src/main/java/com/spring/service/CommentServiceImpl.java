package com.spring.service;

import com.spring.dto.CommentDTO;
import com.spring.entity.*;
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

	@Override
	public CommentEntity addComment(CommentDTO dto, UserEntity author) {
		CourseMemberEntity m = courseRepository.findMember(dto.getCourseId(), author.getId());
		if (m == null || m.getStatus() != CourseMemberEntity.MemberStatus.active) {
			throw new SecurityException("Not an active course member.");
		}
		if (Boolean.TRUE.equals(m.getIsMuted())) {
			throw new SecurityException("You are muted and cannot post comments.");
		}

		CourseEntity course = courseRepository.findById(dto.getCourseId());
		CommentEntity comment = new CommentEntity();
		comment.setCourse(course);
		comment.setUser(author);
		comment.setTargetId(dto.getTargetId());
		comment.setTargetType(dto.getTargetType() != null && !dto.getTargetType().isBlank()
				? CommentEntity.TargetType.valueOf(dto.getTargetType())
				: CommentEntity.TargetType.course);
		comment.setContent(dto.getContent().trim());

		if (dto.getReplyToCommentId() != null) {
			comment.setReplyToComment(commentRepository.findById(dto.getReplyToCommentId()));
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
		boolean isAuthor = comment.getUser().getId().equals(currentUser.getId());
		boolean isTeacher = m != null && m.getMemberRole() == CourseMemberEntity.MemberRole.teacher;
		if (!isAuthor && !isTeacher) {
			throw new SecurityException("Not authorized to delete this comment.");
		}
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