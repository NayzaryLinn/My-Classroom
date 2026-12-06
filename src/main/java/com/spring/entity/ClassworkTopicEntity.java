package com.spring.entity;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "classwork_topics")
@Getter
@Setter
public class ClassworkTopicEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@ManyToOne(fetch = FetchType.EAGER)
	@JoinColumn(name = "course_id", nullable = false)
	private CourseEntity course;

	@Column(name = "name", nullable = false, length = 150)
	private String name;

	@Column(name = "display_order")
	private Integer displayOrder = 0;

	@Column(name = "created_at")
	private LocalDateTime createdAt;

	@PrePersist
	protected void onCreate() {
		if (this.createdAt == null)
			this.createdAt = LocalDateTime.now();
		if (this.displayOrder == null)
			this.displayOrder = 0;
	}

}