package com.vonblog.controller;

import com.vonblog.common.Result;
import lombok.Data;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.client.RestTemplate;

import java.util.*;

@RestController
@RequestMapping("/api/chat")
public class ChatController {

    @Value("${blog.ai.api-key:}")
    private String apiKey;

    @Value("${blog.ai.api-url:https://api.siliconflow.cn/v1/chat/completions}")
    private String apiUrl;

    @Value("${blog.ai.model:Qwen/Qwen2.5-7B-Instruct}")
    private String model;

    private final RestTemplate restTemplate = new RestTemplate();

    private static final String SYSTEM_PROMPT =
            "你是VON's Blog的AI小助手「小V」，性格活泼友好。" +
            "你的职责：1.回答访客关于博客内容的问题 2.介绍博主VON（全栈开发者，擅长Flutter/Spring Boot/HarmonyOS） " +
            "3.闲聊解闷。回复简洁有趣，适当用emoji，控制在200字以内。";

    @PostMapping
    public Result<Map<String, String>> chat(@RequestBody ChatRequest req) {
        if (apiKey == null || apiKey.isEmpty()) {
            Map<String, String> fallback = new HashMap<>();
            fallback.put("reply", "嗨！我是小V 🤖 AI功能还在配置中，敬请期待~\n\n你可以先逛逛博客的其他内容哦！");
            return Result.ok(fallback);
        }

        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.setBearerAuth(apiKey);

            List<Map<String, String>> messages = new ArrayList<>();
            messages.add(Map.of("role", "system", "content", SYSTEM_PROMPT));

            // 带上最近几轮历史
            if (req.getHistory() != null) {
                for (var h : req.getHistory()) {
                    messages.add(Map.of("role", h.getRole(), "content", h.getContent()));
                }
            }
            messages.add(Map.of("role", "user", "content", req.getMessage()));

            Map<String, Object> body = new HashMap<>();
            body.put("model", model);
            body.put("messages", messages);
            body.put("max_tokens", 512);
            body.put("temperature", 0.7);

            HttpEntity<Map<String, Object>> entity = new HttpEntity<>(body, headers);
            ResponseEntity<Map> response = restTemplate.exchange(apiUrl, HttpMethod.POST, entity, Map.class);

            Map responseBody = response.getBody();
            if (responseBody != null && responseBody.containsKey("choices")) {
                List<Map> choices = (List<Map>) responseBody.get("choices");
                if (!choices.isEmpty()) {
                    Map message = (Map) choices.get(0).get("message");
                    String reply = (String) message.get("content");
                    Map<String, String> data = new HashMap<>();
                    data.put("reply", reply);
                    return Result.ok(data);
                }
            }

            return Result.error("AI暂时开小差了，请稍后再试~");
        } catch (Exception e) {
            Map<String, String> fallback = new HashMap<>();
            fallback.put("reply", "抱歉，我暂时有点忙 😅 稍后再来找我聊天吧！");
            return Result.ok(fallback);
        }
    }

    @Data
    public static class ChatRequest {
        private String message;
        private List<ChatMessage> history;
    }

    @Data
    public static class ChatMessage {
        private String role;
        private String content;
    }
}
