package com.example.springboot.utils;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.StrUtil;
import com.auth0.jwt.JWT;
import com.auth0.jwt.algorithms.Algorithm;
import com.example.springboot.entity.Account;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import com.example.springboot.service.IUserService;
import com.example.springboot.service.IAdminService;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import java.util.Date;

@Component
public class TokenUtils {

    // 这里使用静态服务对象，是为了让静态方法 getCurrentUser/createToken
    // 也能访问到 Spring 容器中的用户服务与管理员服务
    private static IUserService staticUserService;
    private static IAdminService staticAdminService;

    @Resource
    private IUserService userService;
    @Resource
    private IAdminService adminService;

    // 初始化方法，在类被实例化后执行
    @PostConstruct
    public void initService() {

        staticUserService = userService;
        staticAdminService = adminService;

    }

    /**
     * 生成token
     */
    public static String createToken(String data, String sign) {
        return JWT.create().withAudience(data) // 将 userId-role 保存到 token 里面,作为载荷
                .withExpiresAt(DateUtil.offsetHour(new Date(), 2)) // 2小时后token过期
                .sign(Algorithm.HMAC256(sign)); // 以 password 作为 token 的密钥
    }

    /**
     * 获取当前登录的用户信息
     */
    public static Account getCurrentUser() {
        try {
            // 从当前线程绑定的 HTTP 请求中读取请求头 token
            HttpServletRequest request = ((ServletRequestAttributes) RequestContextHolder.getRequestAttributes()).getRequest();
            String token = request.getHeader("token");
            if (StrUtil.isNotEmpty(token)) {

                // token 的 audience 中保存的是 “用户id-角色”
                String accountInfo = JWT.decode(token).getAudience().get(0);
                String accountId = accountInfo.split("-")[0];
                String accountRole = accountInfo.split("-")[1];

                Account account = null;

                // 根据角色去不同的数据表中查询当前登录人
                if (StrUtil.equals(accountRole,"ROLE_USER")) {
                    account = staticUserService.getById(Integer.valueOf(accountId));
                }
                if (StrUtil.equals(accountRole,"ROLE_ADMIN")) {
                    account = staticAdminService.getById(Integer.valueOf(accountId));
                }

                // 如果成功获取到用户信息，设置角色
                if (account != null) {
                    account.setRole(accountRole);  // 设置父类中的角色字段
                }
                return account; // 返回用户信息
            }
        } catch (Exception e) {
            return null; // 异常时返回 null
        }
        return new Account(); // 返回空的账号对象
    }
}

