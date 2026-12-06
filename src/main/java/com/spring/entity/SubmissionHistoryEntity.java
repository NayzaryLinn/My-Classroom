package com.spring.entity;

import javax.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "submission_history")
@Getter
@Setter
public class SubmissionHistoryEntity {

	public enum ActionType {
		edited, submitted, resubmitted
	}

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "submission_id", nullable = false)
	private SubmissionEntity submission;

	@Enumerated(EnumType.STRING)
	@Column(name = "action_type", nullable = false, columnDefinition = "ENUM('edited','submitted','resubmitted')")
	private ActionType actionType;

	@Column(name = "action_at", nullable = false)
	private LocalDateTime actionAt;

	@Column(name = "is_late")
	private Boolean isLate = false;

	@Column(name = "comment_snapshot", columnDefinition = "TEXT")
	private String commentSnapshot;

	@Column(name = "file_names", columnDefinition = "TEXT")
	private String fileNames;

	@Column(name = "details", length = 500)
	private String details;

	@PrePersist
	protected void onCreate() {
		if (this.actionAt == null) {
			this.actionAt = LocalDateTime.now();
		}
		if (this.isLate == null) {
			this.isLate = false;
		}
	}
}
