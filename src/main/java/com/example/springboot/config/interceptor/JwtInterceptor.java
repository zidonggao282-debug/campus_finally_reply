package com.example.springboot.config.interceptor;

import cn.hutool.core.util.StrUtil;
import com.auth0.jwt.JWT;
import com.auth0.jwt.JWTVerifier;
import com.auth0.jwt.algorithms.Algorithm;
import com.auth0.jwt.exceptions.JWTDecodeException;
import com.auth0.jwt.exceptions.JWTVerificationException;
import com.example.springboot.common.Constants;
import com.example.springboot.entity.Account;
import com.example.springboot.exception.ServiceException;
import jakarta.annotation.Resource;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

import com.example.springboot.service.IUserService;
import com.example.springboot.service.IAdminService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class JwtInterceptor implements HandlerInterceptor {

    @Resource
    private IUserService userService;
    @Resource
    private IAdminService adminService;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        // 优先从请求头读取 token，兼容少数场景下从请求参数读取 token
        String token = request.getHeader("token");
        if (StrUtil.isBlank(token)) {
            token = request.getParameter("token");
        }
        // 如果不是映射到方法直接通过
        if(handler instanceof HandlerMethod) {
            // 如果方法上带有 @AuthAccess 注解，说明该接口允许匿名访问，直接放行
            AuthAccess annotation = ((HandlerMethod) handler).getMethodAnnotation(AuthAccess.class);
            if (annotation != null) {
                return true;
            }
        }
        // 执行认证
        if (StrUtil.isBlank(token)) {
            throw new ServiceException(Constants.CODE_401, "无token，请重新登录");
        }
        Account account = null;
        try {
            // 解析token获取存储的数据
            // token 中保存的 audience 结构为：用户id-角色
            String accountInfo = JWT.decode(token).getAudience().get(0);
            String accountId = accountInfo.split("-")[0];
            String accountRole = accountInfo.split("-")[1];


            if (StrUtil.equals(accountRole, "ROLE_USER")) {
                account = userService.getById(Integer.valueOf(accountId));
            }
            if (StrUtil.equals(accountRole, "ROLE_ADMIN")) {
                account = adminService.getById(Integer.valueOf(accountId));
            }


        } catch (JWTDecodeException j) {
            throw new ServiceException(Constants.CODE_401, "token验证失败，请重新登录");
        }

        if (account == null) {
            throw new ServiceException(Constants.CODE_401, "用户不存在，请重新登录");
        }
        // 用户密码加签验证 token
        // 本项目 token 的签名密钥使用的是当前用户密码，因此密码变更后旧 token 会自然失效
        JWTVerifier jwtVerifier = JWT.require(Algorithm.HMAC256(account.getPassword())).build();
        try {
            jwtVerifier.verify(token); // 验证token
        } catch (JWTVerificationException e) {
            throw new ServiceException(Constants.CODE_401, "token验证失败，请重新登录");
        }
        return true;
    }
}
