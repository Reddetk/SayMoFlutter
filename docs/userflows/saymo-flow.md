# Userflow SayMo — из прототипа Figma

Источник: **связи прототипа**, снятые из живого файла через CDP
(`design/figma/tools/dump_flows.mjs` → `design/figma/derived/flows.json`).
Всего связей: **356**, из них между фреймами: **88**.
Страниц в файле: Page 2 (227:1921), Page 1 (0:1).

Что это меняет против прошлого черновика: переходы больше не выведены из имён
фреймов — они прочитаны из `node.reactions`, включая триггеры
(ON_CLICK / ON_DRAG / AFTER_TIMEOUT и т.п.).

## Таблица переходов

| Из фрейма | Куда и по какому триггеру |
|---|---|
| Frame 10 (127:3088) | Выбор тарифа (138:1758) ← ON_CLICK |
| Frame 115 (137:1445) | Подписка отменена (137:1580) ← ON_CLICK |
| Frame 163 (519:3596) | Loading / Payment (649:3251) ← ON_CLICK |
| Frame 18 (127:2929) | Программа (189:1701) ← ON_CLICK |
| Frame 183 (189:1616) | Редактирование личных данных (189:1617) ← ON_CLICK |
| Frame 183 (189:1655) | Данные обновлены (189:1661) ← ON_CLICK |
| Frame 183 (189:1739) | Уровень сложности (189:1747) ← ON_CLICK |
| Frame 183 (189:1772) | Уровень сложности (189:1788) ← ON_CLICK |
| Frame 189 (194:1932) | Изменить пароль (195:1935) ← ON_CLICK |
| Frame 189 (195:2022) | Код (195:2053) ← ON_CLICK |
| Frame 190 (194:1871) | Изменить email (195:1986) ← ON_CLICK |
| Frame 191 (194:1875) | Изменить пароль (194:1877) ← ON_CLICK |
| Frame 20 (127:2926) | Личные данные (183:3243) ← ON_CLICK |
| Frame 206 (229:2727) | Регистрация 2 (229:2661) ← ON_CLICK |
| Frame 209 (229:2757) | Auth / Verification Code (227:2053) ← ON_CLICK |
| Frame 21 (127:2932) | Безопасность (194:1830) ← ON_CLICK |
| Frame 210 (229:2758) | Auth / Reset Password (227:2077) ← ON_CLICK |
| Frame 213 (229:2761) | Auth / Forgot Password (227:2064) ← ON_CLICK |
| Frame 214 (229:2762) | Регистрация 2 (229:2661) ← ON_CLICK |
| Frame 22 (127:2935) | Подписка (127:3031) ← ON_CLICK |
| Frame 220 (458:5687) | Home (229:2438) ← ON_CLICK |
| Frame 220 (458:5792) | Home (229:2438) ← ON_CLICK |
| Frame 221 (458:5773) | Auth / Forgot Password (227:2064) ← ON_CLICK |
| Frame 221 (458:5787) | Auth / Forgot Password (227:2064) ← ON_CLICK |
| Frame 235 (458:5836) | Auth / Verification Code (229:2677) ← ON_CLICK |
| Frame 236 (458:5837) | Auth / Verification Code (229:2677) ← ON_CLICK |
| Frame 243 (465:6075) | Settings / Personal information (509:2937) ← ON_CLICK; Settings / Program (509:3052) ← ON_CLICK; Settings / Security (519:3205) ← ON_CLICK; Settings / Subscription (519:3161) ← ON_CLICK |
| Frame 254 (I509:1159;473:6609) | Frame 264 (509:1043) ← ON_CLICK |
| Frame 254 (I509:1180;473:6609) | Home (229:2438) ← ON_CLICK |
| Frame 254 (I509:957;473:6609) | Auth/Sign Up (229:2624) ← ON_CLICK; Launch Screen (227:1922) ← ON_CLICK |
| Frame 263 (509:746) | Trial / Difficulty selection (509:756) ← ON_CLICK |
| Frame 263 (509:816) | Tutorial / Creative Lesson (509:860) ← ON_CLICK |
| Frame 265 (509:777) | Trial / Lesson 02 (531:1295) ← ON_CLICK |
| Frame 281 (660:1384) | Subscription / Choise (268:3725) ← ON_CLICK |
| Frame 281 (660:1569) | Subscription / Choise (268:3725) ← ON_CLICK |
| Frame 3 (195:2057) | Код (195:2090) ← ON_CLICK |
| Frame 308 (604:1329) | Settings / Security / Email (519:3275) ← ON_CLICK; Settings / Security / Password (519:3237) ← ON_CLICK |
| Frame 314 (604:1436) | Settings / Security / Email (519:3275) ← ON_CLICK |
| Frame 336 (649:1317) | Auth / Sign In (227:1974) ← ON_CLICK |
| Frame 337 (649:3276) | Frame 117 (519:3522) ← ON_CLICK; Settings / Subscription / Payment History (604:1849) ← ON_CLICK; Settings / Subscription / Subscription Change (604:1740) ← ON_CLICK |
| Frame 85 (127:3091) | Отменить подписку (135:1398) ← ON_CLICK |
| Frame 86 (509:2932) | Отменить подписку (135:1398) ← ON_CLICK |
| Frame 93 (127:2825) | Меню (127:2923) ← ON_CLICK |
| Frame 93 (229:2984) | Меню (127:2923) ← ON_CLICK |
| Frame 96 (I531:1438;251:3093) | Home (229:2438) ← ON_CLICK |
| Header (531:1393) | More (251:3031) ← ON_CLICK |
| Header (660:1366) | More (251:3031) ← ON_CLICK |
| Header (660:1551) | More (251:3031) ← ON_CLICK |
| Header (660:1699) | More (251:3031) ← ON_CLICK |
| Header (784:2741) | More (251:3031) ← ON_CLICK |
| Home (229:2438) | Lesson (701:1122) ← ON_CLICK |
| Home (784:2739) | Lesson (701:1122) ← ON_CLICK |
| Launch Screen (310:4644) | Launch Screen (227:1922) ← AFTER_TIMEOUT |
| Launch Screen (310:4697) | Launch Screen (310:4826) ← AFTER_TIMEOUT |
| Launch Screen (310:4826) | Launch Screen (310:4644) ← AFTER_TIMEOUT |
| Lesson (701:1122) | Frame 264 (509:1043) ← ON_CLICK |
| Loading / Payment (649:3208) | Subscription / Completed (300:4150) ← AFTER_TIMEOUT |
| Loading / Payment (649:3251) | Settings / Subscription / Subscription Change / Upgrade / Updated (604:1938) ← AFTER_TIMEOUT |
| Logo and menu (523:960) | Settings (268:3146) ← ON_CLICK |
| Logo and menu (531:1407) | Settings (268:3146) ← ON_CLICK |
| Logo and menu (660:1367) | Settings (268:3146) ← ON_CLICK |
| Logo and menu (660:1552) | Settings (268:3146) ← ON_CLICK |
| Logo and menu (660:1700) | Settings (268:3146) ← ON_CLICK |
| Logo and menu (784:2742) | Settings (268:3146) ← ON_CLICK |
| Settings / Personal information (509:2937) | Settings / Personal information / Edit (509:2973) ← ON_CLICK |
| Settings / Program (509:3052) | Settings / Program / Difficulty Level (509:3084) ← ON_CLICK |
| Settings / Security / Email (519:3275) | Settings / Security / Verification Code (519:3690) ← ON_CLICK |
| Settings / Subscription / Subscription Change (604:1740) | Settings / Subscription / Subscription Change / Upgrade (519:3572) ← ON_CLICK |
| Subscription / Choise (268:3725) | Loading / Payment (649:3208) ← ON_CLICK |
| Subscription / Completed (300:4150) | Home (229:2438) ← AFTER_TIMEOUT |
| Trial / Lesson 01 (531:1205) | Frame 264 (509:755) ← ON_CLICK |
| Trial / Lesson 02 (531:1295) | Frame 264 (509:814) ← ON_CLICK |
| Tutorial / Creative Lesson (509:860) | Trial / Lesson 03 (509:911) ← ON_CLICK |
| Tutorial / Restart Tutorial (485:7026) | Trial / Lesson 01 (531:1205) ← ON_CLICK; Tutorial / Submit Answer (485:6999) ← ON_CLICK |
| Tutorial / Submit Answer (485:6999) | Tutorial / Restart Tutorial (485:7026) ← ON_CLICK; Tutorial/ / Lesson Completion (485:6878) ← ON_CLICK |
| Tutorial/ / Lesson Completion (485:6878) | Tutorial / Submit Answer (485:6999) ← ON_CLICK |

## Диаграмма

```mermaid
flowchart TD
  Frame_10_127:3088 --> Выбор_тарифа_138:1758
  Frame_115_137:1445 --> Подписка_отменена_137:1580
  Frame_163_519:3596 --> Loading_/_Payment_649:3251
  Frame_18_127:2929 --> Программа_189:1701
  Frame_183_189:1616 --> Редактирование_личных_данных_189:1617
  Frame_183_189:1655 --> Данные_обновлены_189:1661
  Frame_183_189:1739 --> Уровень_сложности_189:1747
  Frame_183_189:1772 --> Уровень_сложности_189:1788
  Frame_189_194:1932 --> Изменить_пароль_195:1935
  Frame_189_195:2022 --> Код_195:2053
  Frame_190_194:1871 --> Изменить_email_195:1986
  Frame_191_194:1875 --> Изменить_пароль_194:1877
  Frame_20_127:2926 --> Личные_данные_183:3243
  Frame_206_229:2727 --> Регистрация_2_229:2661
  Frame_209_229:2757 --> Auth_/_Verification_Code_227:2053
  Frame_21_127:2932 --> Безопасность_194:1830
  Frame_210_229:2758 --> Auth_/_Reset_Password_227:2077
  Frame_213_229:2761 --> Auth_/_Forgot_Password_227:2064
  Frame_214_229:2762 --> Регистрация_2_229:2661
  Frame_22_127:2935 --> Подписка_127:3031
  Frame_220_458:5687 --> Home_229:2438
  Frame_220_458:5792 --> Home_229:2438
  Frame_221_458:5773 --> Auth_/_Forgot_Password_227:2064
  Frame_221_458:5787 --> Auth_/_Forgot_Password_227:2064
  Frame_235_458:5836 --> Auth_/_Verification_Code_229:2677
  Frame_236_458:5837 --> Auth_/_Verification_Code_229:2677
  Frame_243_465:6075 --> Settings_/_Personal_information_509:2937
  Frame_243_465:6075 --> Settings_/_Program_509:3052
  Frame_243_465:6075 --> Settings_/_Security_519:3205
  Frame_243_465:6075 --> Settings_/_Subscription_519:3161
  Frame_254_I509:1159;473:6609 --> Frame_264_509:1043
  Frame_254_I509:1180;473:6609 --> Home_229:2438
  Frame_254_I509:957;473:6609 --> Auth/Sign_Up_229:2624
  Frame_254_I509:957;473:6609 --> Launch_Screen_227:1922
  Frame_263_509:746 --> Trial_/_Difficulty_selection_509:756
  Frame_263_509:816 --> Tutorial_/_Creative_Lesson_509:860
  Frame_265_509:777 --> Trial_/_Lesson_02_531:1295
  Frame_281_660:1384 --> Subscription_/_Choise_268:3725
  Frame_281_660:1569 --> Subscription_/_Choise_268:3725
  Frame_3_195:2057 --> Код_195:2090
  Frame_308_604:1329 --> Settings_/_Security_/_Email_519:3275
  Frame_308_604:1329 --> Settings_/_Security_/_Password_519:3237
  Frame_314_604:1436 --> Settings_/_Security_/_Email_519:3275
  Frame_336_649:1317 --> Auth_/_Sign_In_227:1974
  Frame_337_649:3276 --> Settings_/_Subscription_/_Subscription_Change_604:1740
  Frame_337_649:3276 --> Settings_/_Subscription_/_Payment_History_604:1849
  Frame_337_649:3276 --> Frame_117_519:3522
  Frame_85_127:3091 --> Отменить_подписку_135:1398
  Frame_86_509:2932 --> Отменить_подписку_135:1398
  Frame_93_127:2825 --> Меню_127:2923
  Frame_93_229:2984 --> Меню_127:2923
  Frame_96_I531:1438;251:3093 --> Home_229:2438
  Header_531:1393 --> More_251:3031
  Header_660:1366 --> More_251:3031
  Header_660:1551 --> More_251:3031
  Header_660:1699 --> More_251:3031
  Header_784:2741 --> More_251:3031
  Home_229:2438 --> Lesson_701:1122
  Home_784:2739 --> Lesson_701:1122
  Launch_Screen_310:4644 --> Launch_Screen_227:1922
  Launch_Screen_310:4697 --> Launch_Screen_310:4826
  Launch_Screen_310:4826 --> Launch_Screen_310:4644
  Lesson_701:1122 --> Frame_264_509:1043
  Loading_/_Payment_649:3208 --> Subscription_/_Completed_300:4150
  Loading_/_Payment_649:3251 --> Settings_/_Subscription_/_Subscription_Change_/_Upgrade_/_Updated_604:1938
  Logo_and_menu_523:960 --> Settings_268:3146
  Logo_and_menu_531:1407 --> Settings_268:3146
  Logo_and_menu_660:1367 --> Settings_268:3146
  Logo_and_menu_660:1552 --> Settings_268:3146
  Logo_and_menu_660:1700 --> Settings_268:3146
  Logo_and_menu_784:2742 --> Settings_268:3146
  Settings_/_Personal_information_509:2937 --> Settings_/_Personal_information_/_Edit_509:2973
  Settings_/_Program_509:3052 --> Settings_/_Program_/_Difficulty_Level_509:3084
  Settings_/_Security_/_Email_519:3275 --> Settings_/_Security_/_Verification_Code_519:3690
  Settings_/_Subscription_/_Subscription_Change_604:1740 --> Settings_/_Subscription_/_Subscription_Change_/_Upgrade_519:3572
  Subscription_/_Choise_268:3725 --> Loading_/_Payment_649:3208
  Subscription_/_Completed_300:4150 --> Home_229:2438
  Trial_/_Lesson_01_531:1205 --> Frame_264_509:755
  Trial_/_Lesson_02_531:1295 --> Frame_264_509:814
  Tutorial_/_Creative_Lesson_509:860 --> Trial_/_Lesson_03_509:911
  Tutorial_/_Restart_Tutorial_485:7026 --> Tutorial_/_Submit_Answer_485:6999
  Tutorial_/_Restart_Tutorial_485:7026 --> Trial_/_Lesson_01_531:1205
  Tutorial_/_Submit_Answer_485:6999 --> Tutorial/_/_Lesson_Completion_485:6878
  Tutorial_/_Submit_Answer_485:6999 --> Tutorial_/_Restart_Tutorial_485:7026
  Tutorial/_/_Lesson_Completion_485:6878 --> Tutorial_/_Submit_Answer_485:6999
```

## Чего в прототипе нет

- Связи, ведущие на узлы вне фреймов (попапы-компоненты), помечены именем
  узла в `flows.json`, но в эту таблицу не попали: у них нет фрейма-источника.
- `saymo-documentation` всё ещё не найден локально, поэтому текстовые
  требования (что *должно* происходить в каждом шаге) здесь не отражены —
  только то, что нарисовано и связано в файле.
