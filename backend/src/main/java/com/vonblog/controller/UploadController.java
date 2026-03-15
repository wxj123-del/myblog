package com.vonblog.controller;

import com.vonblog.common.Result;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.*;

@RestController
@RequestMapping("/api/upload")
public class UploadController {

    @Value("${blog.upload.path:./uploads/}")
    private String uploadPath;

    @PostMapping
    public Result<Map<String, String>> upload(@RequestParam("file") MultipartFile file) throws IOException {
        if (file.isEmpty()) {
            return Result.error("文件不能为空");
        }

        String contentType = file.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            return Result.error("只支持图片文件");
        }

        String ext = getExtension(Objects.requireNonNull(file.getOriginalFilename()));
        String filename = UUID.randomUUID().toString().replace("-", "") + ext;
        String datePath = java.time.LocalDate.now().toString().replace("-", "/");

        // 使用绝对路径，避免 Tomcat 临时目录问题
        Path dir = Paths.get(uploadPath, datePath).toAbsolutePath().normalize();
        Files.createDirectories(dir);
        Path filePath = dir.resolve(filename);
        Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);

        String url = "/uploads/" + datePath + "/" + filename;
        Map<String, String> data = new HashMap<>();
        data.put("url", url);
        data.put("filename", filename);
        return Result.ok(data);
    }

    @PostMapping("/multiple")
    public Result<List<Map<String, String>>> uploadMultiple(@RequestParam("files") MultipartFile[] files) throws IOException {
        List<Map<String, String>> results = new ArrayList<>();
        for (MultipartFile file : files) {
            if (!file.isEmpty() && file.getContentType() != null && file.getContentType().startsWith("image/")) {
                String ext = getExtension(Objects.requireNonNull(file.getOriginalFilename()));
                String filename = UUID.randomUUID().toString().replace("-", "") + ext;
                String datePath = java.time.LocalDate.now().toString().replace("-", "/");

                Path dir = Paths.get(uploadPath, datePath).toAbsolutePath().normalize();
                Files.createDirectories(dir);
                Path filePath = dir.resolve(filename);
                Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);

                Map<String, String> item = new HashMap<>();
                item.put("url", "/uploads/" + datePath + "/" + filename);
                item.put("filename", filename);
                results.add(item);
            }
        }
        return Result.ok(results);
    }

    private String getExtension(String filename) {
        int idx = filename.lastIndexOf('.');
        return idx >= 0 ? filename.substring(idx) : ".jpg";
    }
}
