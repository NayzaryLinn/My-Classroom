package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "submission_files")
@Getter
@Setter
public class SubmissionFileEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "submission_id", nullable = false)
	private SubmissionEntity submission;

	@Column(name = "file_name", nullable = false, length = 255)
	private String fileName;

	@Column(name = "file_url", nullable = false, length = 500)
	private String fileUrl;

	@Column(name = "file_type", length = 100)
	private String fileType;

	@Column(name = "file_size")
	private Long fileSize;

	@Column(name = "uploaded_at", nullable = false)
	private LocalDateTime uploadedAt;

	@PrePersist
	protected void onCreate() {
		if (this.uploadedAt == null)
			this.uploadedAt = LocalDateTime.now();
	}

}