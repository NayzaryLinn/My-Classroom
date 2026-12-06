package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "courses")
@Getter
@Setter
public class CourseEntity {

	public enum ClassStatus {
		active, archived
	}

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "course_name", nullable = false, length = 150)
	private String courseName;

	@Column(name = "course_code", nullable = false, unique = true, length = 30)
	private String courseCode;

	@Column(name = "section", length = 100)
	private String section;

	@Column(name = "subject", length = 100)
	private String subject;

	@Column(name = "description", columnDefinition = "TEXT")
	private String description;

	@Column(name = "class_image", length = 500)
	private String classImage;

	@Enumerated(EnumType.STRING)
	@Column(name = "class_status", nullable = false, columnDefinition = "ENUM('active','archived')")
	private ClassStatus classStatus = ClassStatus.active;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "created_by", nullable = false)
	private UserEntity createdBy;

	@Column(name = "created_at", nullable = false, updatable = false)
	private LocalDateTime createdAt;

	@Column(name = "updated_at", nullable = false)
	private LocalDateTime updatedAt;

	@PrePersist
	protected void onCreate() {
		LocalDateTime now = LocalDateTime.now();
		if (this.createdAt == null)
			this.createdAt = now;
		if (this.updatedAt == null)
			this.updatedAt = now;
		if (this.classStatus == null)
			this.classStatus = ClassStatus.active;
	}

	@PreUpdate
	protected void onUpdate() {
		this.updatedAt = LocalDateTime.now();
	}
}
