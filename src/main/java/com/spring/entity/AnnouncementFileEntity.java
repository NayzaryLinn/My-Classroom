package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "announcement_files")
@Getter
@Setter
public class AnnouncementFileEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "announcement_id", nullable = false)
	private AnnouncementEntity announcement;

	@Column(name = "file_name", nullable = false, length = 255)
	private String fileName;

	@Column(name = "file_url", nullable = false, length = 500)
	private String fileUrl;

	@Column(name = "file_type", length = 100)
	private String fileType;

	@Column(name = "file_size")
	private Long fileSize;

	@Column(name = "uploaded_at")
	private LocalDateTime uploadedAt;

	@PrePersist
	protected void onCreate() {
		if (this.uploadedAt == null)
			this.uploadedAt = LocalDateTime.now();
	}

}