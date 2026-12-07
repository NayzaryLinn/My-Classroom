package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Entity
@Table(name = "classwork")
@Getter
@Setter
public class ClassworkEntity {

	public enum ClassworkType {
		assignment, material, question
	}

	public enum ClassworkStatus {
		draft, published, archived
	}

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "course_id", nullable = false)
	private CourseEntity course;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "created_by", nullable = false)
	private UserEntity createdBy;

	@Enumerated(EnumType.STRING)
	@Column(name = "type", nullable = false, columnDefinition = "ENUM('assignment','material','question')")
	private ClassworkType type;

	@Column(name = "title", nullable = false, length = 200)
	private String title;

	@Column(name = "description", columnDefinition = "TEXT")
	private String description;

	@Column(name = "due_date")
	private LocalDateTime dueDate;

	@Column(name = "allow_late_submission")
	private Boolean allowLateSubmission = true;

	@Column(name = "total_marks", precision = 8, scale = 2)
	private BigDecimal totalMarks;

	@Column(name = "question_type", length = 30)
	private String questionType;

	@Column(name = "question_options", columnDefinition = "TEXT")
	private String questionOptions;

	@Column(name = "allow_peer_reply")
	private Boolean allowPeerReply = true;

	@Column(name = "allow_edit_answer")
	private Boolean allowEditAnswer = false;

	@Enumerated(EnumType.STRING)
	@Column(name = "status", nullable = false, columnDefinition = "ENUM('draft','published','archived')")
	private ClassworkStatus status = ClassworkStatus.published;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "topic_id")
	private ClassworkTopicEntity topic;

	@Column(name = "created_at", nullable = false, updatable = false)
	private LocalDateTime createdAt;

	@Column(name = "updated_at", nullable = false)
	private LocalDateTime updatedAt;

	@Column(name = "stream_pinned_at")
	private LocalDateTime streamPinnedAt;

	@OneToMany(mappedBy = "classwork", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
	private List<ClassworkFileEntity> files = new ArrayList<>();

	@Transient
	public boolean isLateSubmissionAllowed() {
		return allowLateSubmission == null || Boolean.TRUE.equals(allowLateSubmission);
	}

	@Transient
	public boolean isPeerReplyAllowed() {
		return allowPeerReply == null || Boolean.TRUE.equals(allowPeerReply);
	}

	@Transient
	public boolean isEditAnswerAllowed() {
		return Boolean.TRUE.equals(allowEditAnswer);
	}

	@Transient
	public List<String> getOptionList() {
		if (questionOptions == null || questionOptions.isBlank()) {
			return Collections.emptyList();
		}
		return Arrays.stream(questionOptions.split("\\r?\\n"))
				.map(String::trim)
				.filter(s -> !s.isEmpty())
				.collect(Collectors.toList());
	}

	@PrePersist
	protected void onCreate() {
		LocalDateTime now = LocalDateTime.now();
		if (this.createdAt == null)
			this.createdAt = now;
		if (this.updatedAt == null)
			this.updatedAt = now;
		if (this.status == null)
			this.status = ClassworkStatus.published;
		if (this.allowLateSubmission == null)
			this.allowLateSubmission = true;
	}

	@PreUpdate
	protected void onUpdate() {
		this.updatedAt = LocalDateTime.now();
	}

}