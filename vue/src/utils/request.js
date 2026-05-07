import axios from 'axios'
import router from '@/router'
import { serverHost } from '../../config/config.default'
import { ElMessage } from 'element-plus'

// 创建项目统一请求实例：
// 1. 统一后端服务地址
// 2. 统一超时时间
// 3. 统一在拦截器里处理 token、报错、401 跳转等逻辑
const request = axios.create({
    baseURL: serverHost,
    timeout: 5000
})

// request 拦截器
// 可以自请求发送前对请求做一些处理
// 比如统一加token，对请求参数统一加密
request.interceptors.request.use(
    (config) => {
        config.headers['Content-Type'] = 'application/json;charset=utf-8'
        // 从本地缓存中读取当前登录账号，用于给后端接口自动携带 token
        let account = localStorage.getItem('account') ? JSON.parse(localStorage.getItem('account')) : null
        if (account) {
            config.headers['token'] = account.token // 设置请求头
        }
        return config
    },
    (error) => {
        return Promise.reject(error)
    }
)

// response 拦截器
// 可以在接口响应后统一处理结果
request.interceptors.response.use(
    (response) => {
        let res = response.data
        // 如果是返回的文件
        if (response.config.responseType === 'blob') {
            return res
        }
        // 兼容服务端返回的字符串数据
        if (typeof res === 'string') {
            res = res ? JSON.parse(res) : res
        }
        // 当权限验证不通过的时候给出提示
        // 这里的 401 是项目后端自定义返回码，不是浏览器原生 HTTP 状态码处理
        if (res.code === '401') {
            ElMessage.error(res.msg)
            // token 失效、缺失或校验失败时，统一回到登录页重新认证
            router.push('/login')
        }
        return res
    },
    (error) => {
        console.log('error' + error) // for debug
        return Promise.reject(error)
    }
)

export default request
