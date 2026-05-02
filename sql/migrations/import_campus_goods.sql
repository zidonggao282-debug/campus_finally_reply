/*
  可选导入脚本：campus_goods_metadata.json 对应的 10 条校园商品样例
  目标库：pro_secondhand
  说明：
  1) 本脚本不会覆盖 sql/pro_secondhand.sql
  2) 仅新增脱敏分类与商品数据，不导入用户、订单、地址、聊天、支付等隐私或强关联数据
  3) 商品图片统一使用 http://127.0.0.1:9090/web/download/<imageFileName>
  4) 需先将 campus_goods_split 下图片复制到项目根目录 files/ 下
  5) 可重复执行，分类按 id 去重，商品按名称去重
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =========================
-- 1) 新增校园补充分类
-- 为避免影响首页推荐分类，本组分类默认 status=0
-- =========================
INSERT INTO `type` (`id`, `name`, `info`, `icon`, `img`, `status`)
SELECT 16, '校园-学习资料', '教材、考试资料与学习工具', NULL, NULL, 0
WHERE NOT EXISTS (SELECT 1 FROM `type` WHERE `id` = 16);

INSERT INTO `type` (`id`, `name`, `info`, `icon`, `img`, `status`)
SELECT 17, '校园-数码外设', '耳机、键盘等学习数码外设', NULL, NULL, 0
WHERE NOT EXISTS (SELECT 1 FROM `type` WHERE `id` = 17);

INSERT INTO `type` (`id`, `name`, `info`, `icon`, `img`, `status`)
SELECT 18, '校园-宿舍神器', '适合宿舍学习与生活的小物件', NULL, NULL, 0
WHERE NOT EXISTS (SELECT 1 FROM `type` WHERE `id` = 18);

INSERT INTO `type` (`id`, `name`, `info`, `icon`, `img`, `status`)
SELECT 19, '校园-日用百货', '学生通勤与宿舍常用百货', NULL, NULL, 0
WHERE NOT EXISTS (SELECT 1 FROM `type` WHERE `id` = 19);

-- =========================
-- 2) 新增 campus_goods_metadata.json 对应商品
-- 图片路径使用 http://127.0.0.1:9090/web/download/<imageFileName>
-- =========================
INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '高等数学教材同济七版上册',
  'http://127.0.0.1:9090/web/download/used_math_textbook_001.jpg',
  'http://127.0.0.1:9090/web/download/used_math_textbook_001.jpg',
  16,
  15.00,
  42.00,
  '<p>高数教材，适合大一课程和期末复习。</p><p>同济版高等数学上册，封面和书角有轻微折痕，内页整体干净，有少量笔记和划线。适合大一高数课程学习、期末复习或补课使用。</p>',
  '校园内面交',
  '无须邮寄',
  1,
  70,
  '已上架',
  '八成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '高等数学教材同济七版上册');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '考研英语写作复习书',
  'http://127.0.0.1:9090/web/download/exam_english_book_002.jpg',
  'http://127.0.0.1:9090/web/download/exam_english_book_002.jpg',
  16,
  12.00,
  39.00,
  '<p>考研英语作文资料，书页保存较好。</p><p>考研英语高分写作资料，封面有轻微使用痕迹，内页较新，有少量重点标记。适合备考英语作文模板、真题表达积累使用。</p>',
  '校园内面交',
  '无须邮寄',
  1,
  69,
  '已上架',
  '八成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '考研英语写作复习书');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '蓝牙耳机',
  'http://127.0.0.1:9090/web/download/wireless_earbuds_003.jpg',
  'http://127.0.0.1:9090/web/download/wireless_earbuds_003.jpg',
  17,
  45.00,
  129.00,
  '<p>白色蓝牙耳机，外观干净，充电盒轻微划痕。</p><p>日常通勤和自习使用的蓝牙耳机，连接正常，电量续航够用。充电盒表面有少量细小划痕，耳机本体较干净，已简单清洁。</p>',
  '校园内面交',
  '无须邮寄',
  1,
  68,
  '已上架',
  '九成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '蓝牙耳机');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '宿舍学习台灯',
  'http://127.0.0.1:9090/web/download/study_desk_lamp_004.jpg',
  'http://127.0.0.1:9090/web/download/study_desk_lamp_004.jpg',
  18,
  25.00,
  59.00,
  '<p>白色护眼台灯，亮度稳定，适合宿舍学习。</p><p>宿舍书桌用学习台灯，灯光柔和，适合晚上看书和写作业。外观整体较新，底座有轻微擦痕，开关和灯管使用正常。</p>',
  '宿舍区面交',
  '无须邮寄',
  1,
  67,
  '已上架',
  '九成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '宿舍学习台灯');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '机械键盘',
  'http://127.0.0.1:9090/web/download/mechanical_keyboard_005.jpg',
  'http://127.0.0.1:9090/web/download/mechanical_keyboard_005.jpg',
  17,
  65.00,
  159.00,
  '<p>白色机械键盘，适合打字和编程。</p><p>日常写代码和办公使用的机械键盘，按键反馈正常，部分键帽有轻微使用痕迹，整体比较干净。适合宿舍电脑桌或图书馆外接使用。</p>',
  '校园内面交',
  '无须邮寄',
  1,
  66,
  '已上架',
  '八成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '机械键盘');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '学生双肩包',
  'http://127.0.0.1:9090/web/download/student_backpack_006.jpg',
  'http://127.0.0.1:9090/web/download/student_backpack_006.jpg',
  19,
  35.00,
  89.00,
  '<p>浅色双肩包，容量够大，适合上课通勤。</p><p>学生日常通勤双肩包，可放教材、平板和水杯。整体较新，肩带和拉链正常，底部有轻微使用痕迹，适合上课、图书馆和短途出行。</p>',
  '教学楼附近面交',
  '无须邮寄',
  1,
  65,
  '已上架',
  '九成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '学生双肩包');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '桌面小风扇',
  'http://127.0.0.1:9090/web/download/mini_desk_fan_007.jpg',
  'http://127.0.0.1:9090/web/download/mini_desk_fan_007.jpg',
  18,
  20.00,
  49.00,
  '<p>小型桌面风扇，适合宿舍夏天使用。</p><p>白色桌面小风扇，风力适中，声音不大。外观比较新，网罩处有少量灰尘，底座稳定，适合宿舍书桌、自习桌使用。</p>',
  '宿舍区面交',
  '无须邮寄',
  1,
  64,
  '已上架',
  '九成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '桌面小风扇');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '多孔插线板',
  'http://127.0.0.1:9090/web/download/usb_power_strip_008.jpg',
  'http://127.0.0.1:9090/web/download/usb_power_strip_008.jpg',
  19,
  18.00,
  45.00,
  '<p>宿舍常用插线板，线长够用。</p><p>白色多孔插线板，适合宿舍桌面或床边使用。插孔和开关正常，外壳整体干净，有轻微划痕和日常使用痕迹。</p>',
  '宿舍区面交',
  '无须邮寄',
  1,
  63,
  '已上架',
  '九成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '多孔插线板');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '桌面收纳盒',
  'http://127.0.0.1:9090/web/download/desktop_storage_box_009.jpg',
  'http://127.0.0.1:9090/web/download/desktop_storage_box_009.jpg',
  18,
  10.00,
  25.00,
  '<p>布艺桌面收纳盒，可放护肤品和小物件。</p><p>灰色桌面收纳盒，适合放护肤品、文具或杂物。整体较新，边角有一点压痕，内部干净，适合宿舍桌面整理。</p>',
  '宿舍区面交',
  '无须邮寄',
  1,
  62,
  '已上架',
  '九成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '桌面收纳盒');

INSERT INTO `goods`
(`name`, `img`, `img_list`, `type_id`, `price`, `re_price`, `content`, `place`, `shipment`, `user_id`, `num`, `status`, `quality`, `date`)
SELECT
  '科学计算器',
  'http://127.0.0.1:9090/web/download/scientific_calculator_010.jpg',
  'http://127.0.0.1:9090/web/download/scientific_calculator_010.jpg',
  16,
  22.00,
  60.00,
  '<p>课程考试常用计算器，按键正常。</p><p>理工科课程常用科学计算器，显示正常，按键灵敏。外壳有轻微使用痕迹，适合高数、物理、统计等课程作业和考试练习。</p>',
  '教学楼附近面交',
  '无须邮寄',
  1,
  61,
  '已上架',
  '八成新',
  DATE_FORMAT(NOW(), '%Y-%m-%d')
WHERE NOT EXISTS (SELECT 1 FROM `goods` WHERE `name` = '科学计算器');

SET FOREIGN_KEY_CHECKS = 1;
