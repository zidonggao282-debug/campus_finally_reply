package com.example.springboot.controller;

import cn.hutool.core.collection.CollectionUtil;
import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.springboot.common.Result;
import com.example.springboot.config.interceptor.AuthAccess;
import com.example.springboot.entity.Account;
import com.example.springboot.entity.Collect;
import com.example.springboot.entity.Goods;
import com.example.springboot.service.ICollectService;
import com.example.springboot.service.IGoodsService;
import com.example.springboot.utils.TokenUtils;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

/**
 * <p>
 * 前端控制器
 * </p>
 */
@RestController
@RequestMapping("/goods")
public class GoodsController {

    @Resource
    private IGoodsService goodsService;

    @Resource
    private ICollectService collectService;

    @PostMapping
    public Result save(@RequestBody Goods goods) {
        // 新增商品时自动补齐发布人、发布日期、初始状态、初始浏览量
        if (goods.getId() == null) {
            goods.setUserId(TokenUtils.getCurrentUser().getId());
            goods.setDate(DateUtil.today());
            goods.setStatus("已上架");
            goods.setNum(0);
        }
        // saveOrUpdate 兼容新增和编辑
        return Result.success(goodsService.saveOrUpdate(goods));
    }

    @DeleteMapping("/{id}")
    public Result delete(@PathVariable Integer id) {
        return Result.success(goodsService.removeById(id));
    }

    @PostMapping("/del/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        return Result.success(goodsService.removeByIds(ids));
    }

    @GetMapping
    public Result findAll() {
        return Result.success(goodsService.list());
    }

    @GetMapping("/user/{id}")
    public Result findUser(@PathVariable String id) {
        LambdaQueryWrapper<Goods> wrapper = new LambdaQueryWrapper<>();
        wrapper.orderByDesc(Goods::getId);
        wrapper.eq(Goods::getUserId,id);
        return Result.success(goodsService.list(wrapper));
    }

    @GetMapping("/front/user/{id}")
    @AuthAccess
    public Result findFrontUser(@PathVariable String id) {
        return findUser(id);
    }

    @GetMapping("/front")
    @AuthAccess
    public Result findFront() {
        // 首页“精选好物”接口：按浏览量倒序，只返回已上架商品，限制 12 条
        LambdaQueryWrapper<Goods> wrapper = new LambdaQueryWrapper<>();
        wrapper.orderByDesc(Goods::getNum);
        wrapper.eq(Goods::getStatus,"已上架");
        return Result.success(goodsService.list( wrapper.last("LIMIT 12")));
    }

    @GetMapping("/{id}")
    public Result findOne(@PathVariable Integer id) {
        Goods goods = goodsService.getById(id);
        // 每次进入详情页都累计浏览量
        goods.setNum(goods.getNum()+1);
        goods.setIsCollected(false);
        // 检查当前用户是否已收藏该商品
        Account currentUser = TokenUtils.getCurrentUser();
        if (ObjectUtil.isNotNull(currentUser)){
            LambdaQueryWrapper<Collect> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(Collect::getItemId, id);
            wrapper.eq(Collect::getUserId, currentUser.getId());
            goods.setIsCollected(collectService.getOne(wrapper) != null);
        }
        goodsService.updateById(goods);
        return Result.success(goods);
    }

    @GetMapping("/page")
    public Result findPage(@RequestParam Integer pageNum,
                           @RequestParam Integer pageSize,
                           @RequestParam(defaultValue = "") String keyword) {

        LambdaQueryWrapper<Goods> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.orderByDesc(Goods::getId);

        if (StrUtil.isNotBlank(keyword)) {
            queryWrapper.like(Goods::getName, keyword);
        }

        return Result.success(goodsService.page(new Page<>(pageNum, pageSize), queryWrapper));
    }

    @GetMapping("/collect/page")
    public Result findCollectPage(@RequestParam(defaultValue = "") String keyword,
                                  @RequestParam Integer pageNum,
                                  @RequestParam Integer pageSize) {

        // 先从收藏表中找到当前用户收藏过的商品 id 列表
        LambdaQueryWrapper<Collect> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Collect::getUserId, TokenUtils.getCurrentUser().getId());
        List<Integer> ids = collectService.list(wrapper).stream().map(Collect::getItemId).collect(Collectors.toList());
        if (CollectionUtil.isEmpty(ids)) return Result.success(collectService.page(new Page<>(),wrapper));
        LambdaQueryWrapper<Goods> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.like(StrUtil.isNotEmpty(keyword),Goods::getName,keyword);
        queryWrapper.in(Goods::getId,ids);
        return Result.success(goodsService.page(new Page<>(pageNum, pageSize), queryWrapper));
    }

    @GetMapping("/front/page")
    @AuthAccess
    public Result findFrontPage(@RequestParam(defaultValue = "") String keyword,
                                @RequestParam(defaultValue = "0") Integer typeId,
                                @RequestParam(defaultValue = "all") String sortBy,
                                @RequestParam Integer pageNum,
                                @RequestParam Integer pageSize) {

        // 前台搜索分页：支持关键词、分类、排序方式联合筛选
        LambdaQueryWrapper<Goods> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(Goods::getStatus,"已上架");
        if (StrUtil.equals(sortBy,"all")) {
            queryWrapper.orderByDesc(Goods::getId);
        } else if (StrUtil.equals(sortBy,"new")) {
            queryWrapper.orderByDesc(Goods::getDate);
        } else if (StrUtil.equals(sortBy,"price")) {
            queryWrapper.orderByAsc(Goods::getPrice);
        }
        if (StrUtil.isNotBlank(keyword)) {
            queryWrapper.like(Goods::getName, keyword);
        }
        if (typeId!=0) {
            queryWrapper.eq(Goods::getTypeId, typeId);
        }
        return Result.success(goodsService.page(new Page<>(pageNum, pageSize), queryWrapper));
    }

    /**
     * 兼容旧版前端分页接口
     */
    @GetMapping("/selectFrontPage")
    @AuthAccess
    public Result selectFrontPage(@RequestParam(defaultValue = "") String keyword,
                                  @RequestParam(defaultValue = "0") Integer typeId,
                                  @RequestParam(defaultValue = "all") String sortBy,
                                  @RequestParam Integer pageNum,
                                  @RequestParam Integer pageSize) {
        return findFrontPage(keyword, typeId, sortBy, pageNum, pageSize);
    }

    /**
     * 兼容旧版前端详情接口
     */
    @GetMapping("/selectById")
    @AuthAccess
    public Result selectById(@RequestParam Integer id) {
        return findOne(id);
    }

}

