package com.spring.service;

import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

@Component
public class FileStorageHelper {

	private final Path uploadRoot = Paths.get(System.getProperty("user.home"), "google_classroom_uploads");

	public StoredFile storeFile(MultipartFile file, String subFolder) throws IOException {
		if (file == null || file.isEmpty()) {
			return null;
		}
		Path targetDir = uploadRoot.resolve(subFolder);
		if (!Files.exists(targetDir)) {
			Files.createDirectories(targetDir);
		}

		String originalName = file.getOriginalFilename() != null ? file.getOriginalFilename() : "file";
		String cleanName = originalName.replaceAll("[^a-zA-Z0-9._-]", "_");
		String storedName = UUID.randomUUID().toString().substring(0, 8) + "_" + cleanName;
		Path destination = targetDir.resolve(storedName);
		Files.copy(file.getInputStream(), destination, StandardCopyOption.REPLACE_EXISTING);

		StoredFile stored = new StoredFile();
		stored.fileName = originalName;
		stored.fileUrl = "/uploads/" + subFolder + "/" + storedName;
		stored.fileType = file.getContentType();
		stored.fileSize = file.getSize();
		return stored;
	}

	public StoredFile copyExistingFile(String existingFileUrl, String originalName, String fileType, Long fileSize,
			String subFolder) throws IOException {
		StoredFile stored = new StoredFile();
		stored.fileName = originalName != null ? originalName : "file";
		stored.fileType = fileType;
		stored.fileSize = fileSize;
		stored.fileUrl = existingFileUrl;

		if (existingFileUrl != null && existingFileUrl.startsWith("/uploads/")) {
			String rel = existingFileUrl.substring("/uploads/".length());
			Path source = uploadRoot.resolve(rel).normalize();
			if (source.startsWith(uploadRoot) && Files.exists(source) && Files.isRegularFile(source)) {
				Path targetDir = uploadRoot.resolve(subFolder);
				if (!Files.exists(targetDir)) {
					Files.createDirectories(targetDir);
				}
				String cleanName = stored.fileName.replaceAll("[^a-zA-Z0-9._-]", "_");
				String storedName = UUID.randomUUID().toString().substring(0, 8) + "_" + cleanName;
				Path destination = targetDir.resolve(storedName);
				Files.copy(source, destination, StandardCopyOption.REPLACE_EXISTING);
				stored.fileUrl = "/uploads/" + subFolder + "/" + storedName;
			}
		}
		return stored;
	}

	public static class StoredFile {
		public String fileName;
		public String fileUrl;
		public String fileType;
		public Long fileSize;
	}
}