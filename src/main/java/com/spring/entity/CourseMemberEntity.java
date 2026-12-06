package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "course_members", uniqueConstraints = @UniqueConstraint(name = "uq_course_member", columnNames = {
		"course_id", "user_id" }))
@Getter
@Setter
public class CourseMemberEntity {

	public enum MemberRole {
		teacher, student
	}

	public enum MemberStatus {
		active, removed
	}

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "course_id", nullable = false)
	private CourseEntity course;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "user_id", nullable = false)
	private UserEntity user;

	@Enumerated(EnumType.STRING)
	@Column(name = "member_role", nullable = false, columnDefinition = "ENUM('teacher','student')")
	private MemberRole memberRole;

	@Column(name = "is_owner", nullable = false)
	private Boolean isOwner = false;

	@Enumerated(EnumType.STRING)
	@Column(name = "status", nullable = false, columnDefinition = "ENUM('active','removed')")
	private MemberStatus status = MemberStatus.active;

	@Column(name = "is_muted", nullable = false)
	private Boolean isMuted = false;

	@Column(name = "joined_at", nullable = false)
	private LocalDateTime joinedAt;

	@Column(name = "removed_at")
	private LocalDateTime removedAt;

	@PrePersist
	protected void onCreate() {
		if (this.joinedAt == null)
			this.joinedAt = LocalDateTime.now();
		if (this.isOwner == null)
			this.isOwner = false;
		if (this.isMuted == null)
			this.isMuted = false;
		if (this.status == null)
			this.status = MemberStatus.active;
	}

}