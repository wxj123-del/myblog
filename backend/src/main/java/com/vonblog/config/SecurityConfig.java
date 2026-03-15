package com.vonblog.config;

import com.vonblog.security.JwtAuthFilter;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
@RequiredArgsConstructor
public class SecurityConfig {

    private final JwtAuthFilter jwtAuthFilter;

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .csrf(AbstractHttpConfigurer::disable)
            .cors(cors -> {})
            .sessionManagement(session ->
                session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                // 公开接口
                .requestMatchers("/api/auth/**").permitAll()
                .requestMatchers("/api/stats/**").permitAll()
                .requestMatchers("/api/chat/**").permitAll()
                .requestMatchers("/uploads/**").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/activities/**").permitAll()

                // 文章公开读取
                .requestMatchers(HttpMethod.GET, "/api/articles/**").permitAll()

                // 评论公开读取
                .requestMatchers(HttpMethod.GET, "/api/comments/**").permitAll()

                // 留言板公开读写
                .requestMatchers("/api/guestbook/**").permitAll()

                // 评论和点赞允许所有人（游客+登录用户）
                .requestMatchers(HttpMethod.POST, "/api/comments/**").permitAll()
                .requestMatchers(HttpMethod.POST, "/api/articles/*/like").permitAll()

                // 用户个人中心
                .requestMatchers("/api/user/**").authenticated()

                // 日记仅管理员
                .requestMatchers("/api/diary/**").hasRole("ADMIN")

                // 上传和活动管理需要管理员
                .requestMatchers("/api/upload/**").hasRole("ADMIN")
                .requestMatchers(HttpMethod.POST, "/api/activities/**").hasRole("ADMIN")
                .requestMatchers(HttpMethod.DELETE, "/api/activities/**").hasRole("ADMIN")

                // 管理后台仅管理员
                .requestMatchers("/api/admin/**").hasRole("ADMIN")

                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
