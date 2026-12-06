package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "invitations")
@Getter
@Setter
public class InvitationEntity {

	public enum InvitationStatus {
		pending, accepted, rejected, cancelled
	}

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "course_id", nullable = false)
	private CourseEntity course;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "teacher_id", nullable = false)
	private UserEntity teacher;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "invited_user_id")
	private UserEntity invitedUser;

	@Column(name = "invited_email", nullable = false, length = 150)
	private String invitedEmail;

	@Enumerated(EnumType.STRING)
	@Column(name = "invited_role", nullable = false, columnDefinition = "ENUM('teacher','student')")
	private CourseMemberEntity.MemberRole invitedRole = CourseMemberEntity.MemberRole.student;

	@Column(name = "invitation_code", nullable = false, unique = true, length = 100)
	private String invitationCode;

	@Enumerated(EnumType.STRING)
	@Column(name = "status", nullable = false, columnDefinition = "ENUM('pending','accepted','rejected','cancelled')")
	private InvitationStatus status = InvitationStatus.pending;

	@Column(name = "invited_at", nullable = false)
	private LocalDateTime invitedAt;

	@Column(name = "responded_at")
	private LocalDateTime respondedAt;

	@PrePersist
	protected void onCreate() {
		if (this.invitedAt == null)
			this.invitedAt = LocalDateTime.now();
		if (this.status == null)
			this.status = InvitationStatus.pending;
		if (this.invitedRole == null)
			this.invitedRole = CourseMemberEntity.MemberRole.student;
	}

}