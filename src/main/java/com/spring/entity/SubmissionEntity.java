package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "submissions", uniqueConstraints = @UniqueConstraint(name = "uq_submission_student_classwork", columnNames = {
		"classwork_id", "student_id" }))
@Getter
@Setter
public class SubmissionEntity {

	public enum SubmissionStatus {
		draft, submitted, late, graded, returned
	}

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "classwork_id", nullable = false)
	private ClassworkEntity classwork;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "student_id", nullable = false)
	private UserEntity student;

	@Column(name = "comment", columnDefinition = "TEXT")
	private String comment;

	@Column(name = "submitted_at")
	private LocalDateTime submittedAt;

	@Column(name = "first_submitted_at")
	private LocalDateTime firstSubmittedAt;

	@Column(name = "last_edited_at")
	private LocalDateTime lastEditedAt;

	@Column(name = "is_late")
	private Boolean isLate = false;

	@Column(name = "first_submitted_late")
	private Boolean firstSubmittedLate = false;

	@Column(name = "submission_count")
	private Integer submissionCount = 0;

	@Column(name = "marks", precision = 5, scale = 2)
	private BigDecimal marks;

	@Column(name = "feedback", columnDefinition = "TEXT")
	private String feedback;

	@Enumerated(EnumType.STRING)
	@Column(name = "status", nullable = false, columnDefinition = "ENUM('draft','submitted','late','graded','returned')")
	private SubmissionStatus status = SubmissionStatus.draft;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "graded_by")
	private UserEntity gradedBy;

	@Column(name = "graded_at")
	private LocalDateTime gradedAt;

	@Column(name = "created_at", nullable = false, updatable = false)
	private LocalDateTime createdAt;

	@Column(name = "updated_at", nullable = false)
	private LocalDateTime updatedAt;

	@OneToMany(mappedBy = "submission", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
	private List<SubmissionFileEntity> files = new ArrayList<>();

	@OneToMany(mappedBy = "submission", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
	@OrderBy("actionAt DESC, id DESC")
	private List<SubmissionHistoryEntity> history = new ArrayList<>();

	@PrePersist
	protected void onCreate() {
		LocalDateTime now = LocalDateTime.now();
		if (this.createdAt == null)
			this.createdAt = now;
		if (this.updatedAt == null)
			this.updatedAt = now;
		if (this.status == null)
			this.status = SubmissionStatus.draft;
		if (this.isLate == null)
			this.isLate = false;
		if (this.firstSubmittedLate == null)
			this.firstSubmittedLate = false;
		if (this.submissionCount == null)
			this.submissionCount = 0;
	}

	@PreUpdate
	protected void onUpdate() {
		this.updatedAt = LocalDateTime.now();
	}

}