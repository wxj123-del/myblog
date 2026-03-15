package com.vonblog.controller;

import com.vonblog.common.PageResult;
import com.vonblog.common.Result;
import com.vonblog.model.entity.Activity;
import com.vonblog.repository.ActivityRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/activities")
@RequiredArgsConstructor
public class ActivityController {

    private final ActivityRepository activityRepository;

    /** 公开：获取已发布的活动列表 */
    @GetMapping
    public Result<PageResult<Activity>> list(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        var result = activityRepository.findByPublishedTrueOrderByCreatedAtDesc(PageRequest.of(page, size));
        return Result.ok(PageResult.of(result));
    }

    /** 管理员：创建活动 */
    @PostMapping
    public Result<Activity> create(@RequestBody Activity activity) {
        return Result.ok(activityRepository.save(activity));
    }

    /** 管理员：删除活动 */
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        activityRepository.deleteById(id);
        return Result.ok();
    }
}
