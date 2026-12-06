package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "classwork_files")
@Getter
@Setter
public class ClassworkFileEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "classwork_id", nullable = false)
	private ClassworkEntity classwork;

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