# Экраны SayMo

Снимки всех 44 маршрутов приложения и 38 фреймов Figma для
сравнения. Приложение — слева, макет — справа; клик открывает картинку в полном
размере.

Обновлено: 2026-11-23 20:32 UTC, коммит `ac97070`.

Каждый коммит, меняющий `lib/` или `assets/`, пересобирает эти снимки
(GitHub Actions, `.github/workflows/screens.yml`), поэтому историю изменений
экрана видно в diff картинок между коммитами.

Пересобрать локально:

```bash
flutter build web --release --no-tree-shake-icons
python -m http.server 7359 --directory build/web &
node tool/screens/capture.mjs
node tool/screens/gallery.mjs
```

Файлы в `screens/app/` названы по маршруту, а не по номеру кадра, чтобы
история одного экрана не терялась при переименованиях в Figma.

## Старт и вход

| Экран | Приложение | Figma |
|---|---|---|
| Запуск<br><code>/</code> | <a href="app/launch.png"><img src="app/launch.png" width="240" alt="Запуск"></a> | <a href="figma/launch-227-1922.png"><img src="figma/launch-227-1922.png" width="240" alt="Запуск (Figma)"></a> |
| Вход<br><code>/sign-in</code> | <a href="app/auth-sign-in.png"><img src="app/auth-sign-in.png" width="240" alt="Вход"></a> | <a href="figma/auth-sign-in.png"><img src="figma/auth-sign-in.png" width="240" alt="Вход (Figma)"></a> |
| Регистрация<br><code>/sign-up</code> | <a href="app/auth-sign-up.png"><img src="app/auth-sign-up.png" width="240" alt="Регистрация"></a> | <a href="figma/auth-sign-up.png"><img src="figma/auth-sign-up.png" width="240" alt="Регистрация (Figma)"></a> |
| Код из письма<br><code>/verification-code</code> | <a href="app/auth-verification.png"><img src="app/auth-verification.png" width="240" alt="Код из письма"></a> | <a href="figma/auth-verification.png"><img src="figma/auth-verification.png" width="240" alt="Код из письма (Figma)"></a> |
| Забыли пароль<br><code>/forgot-password</code> | <a href="app/auth-forgot-password.png"><img src="app/auth-forgot-password.png" width="240" alt="Забыли пароль"></a> | <a href="figma/auth-forgot.png"><img src="figma/auth-forgot.png" width="240" alt="Забыли пароль (Figma)"></a> |
| Новый пароль<br><code>/reset-password</code> | <a href="app/auth-reset-password.png"><img src="app/auth-reset-password.png" width="240" alt="Новый пароль"></a> | <a href="figma/auth-reset.png"><img src="figma/auth-reset.png" width="240" alt="Новый пароль (Figma)"></a> |
| Ошибка входа<br><code>/auth-error</code> | <a href="app/auth-error.png"><img src="app/auth-error.png" width="240" alt="Ошибка входа"></a> | <a href="figma/auth-error.png"><img src="figma/auth-error.png" width="240" alt="Ошибка входа (Figma)"></a> |

## Главная и уроки

| Экран | Приложение | Figma |
|---|---|---|
| Главная<br><code>/home</code> | <a href="app/home.png"><img src="app/home.png" width="240" alt="Главная"></a> | <a href="figma/home-new-user.png"><img src="figma/home-new-user.png" width="240" alt="Главная (Figma)"></a> |
| Главная: тариф завершен<br><code>/home/expired</code> | <a href="app/home-expired.png"><img src="app/home-expired.png" width="240" alt="Главная: тариф завершен"></a> | <a href="figma/home-expired.png"><img src="figma/home-expired.png" width="240" alt="Главная: тариф завершен (Figma)"></a> |
| Выбор тарифа<br><code>/subscription</code> | <a href="app/subscription-choise.png"><img src="app/subscription-choise.png" width="240" alt="Выбор тарифа"></a> | <a href="figma/subscription-choise.png"><img src="figma/subscription-choise.png" width="240" alt="Выбор тарифа (Figma)"></a> |
| Пробный урок 1<br><code>/trial/lesson-01</code> | <a href="app/trial-lesson-01.png"><img src="app/trial-lesson-01.png" width="240" alt="Пробный урок 1"></a> | <a href="figma/trial-lesson-01.png"><img src="figma/trial-lesson-01.png" width="240" alt="Пробный урок 1 (Figma)"></a> |
| Урок 1: подсказка<br><code>/trial/lesson-01</code> | <a href="app/trial-lesson-hint.png"><img src="app/trial-lesson-hint.png" width="240" alt="Урок 1: подсказка"></a> | — |
| Урок 1: лист с фото<br><code>/trial/lesson-01</code> | <a href="app/trial-attach-popup.png"><img src="app/trial-attach-popup.png" width="240" alt="Урок 1: лист с фото"></a> | <a href="figma/trial-attach-popup.png"><img src="figma/trial-attach-popup.png" width="240" alt="Урок 1: лист с фото (Figma)"></a> |
| Урок 1: задание выполнено<br><code>/trial/lesson-01</code> | <a href="app/trial-lesson-done.png"><img src="app/trial-lesson-done.png" width="240" alt="Урок 1: задание выполнено"></a> | — |
| Пробный урок 2<br><code>/trial/lesson-02</code> | <a href="app/trial-lesson-02.png"><img src="app/trial-lesson-02.png" width="240" alt="Пробный урок 2"></a> | <a href="figma/trial-lesson-02.png"><img src="figma/trial-lesson-02.png" width="240" alt="Пробный урок 2 (Figma)"></a> |
| Пробный урок 3<br><code>/trial/lesson-03</code> | <a href="app/trial-lesson-03.png"><img src="app/trial-lesson-03.png" width="240" alt="Пробный урок 3"></a> | <a href="figma/trial-lesson-03.png"><img src="figma/trial-lesson-03.png" width="240" alt="Пробный урок 3 (Figma)"></a> |
| Урок 3: пробы закончились<br><code>/trial/lesson-03</code> | <a href="app/trial-finished-popup.png"><img src="app/trial-finished-popup.png" width="240" alt="Урок 3: пробы закончились"></a> | <a href="figma/trial-finished-popup.png"><img src="figma/trial-finished-popup.png" width="240" alt="Урок 3: пробы закончились (Figma)"></a> |
| Оценка сложности<br><code>/trial/difficulty</code> | <a href="app/trial-difficulty.png"><img src="app/trial-difficulty.png" width="240" alt="Оценка сложности"></a> | <a href="figma/trial-difficulty.png"><img src="figma/trial-difficulty.png" width="240" alt="Оценка сложности (Figma)"></a> |
| Отправка ответа<br><code>/trial/submit-answer</code> | <a href="app/trial-submit-answer.png"><img src="app/trial-submit-answer.png" width="240" alt="Отправка ответа"></a> | <a href="figma/trial-submit-answer.png"><img src="figma/trial-submit-answer.png" width="240" alt="Отправка ответа (Figma)"></a> |
| Урок выполнен<br><code>/tutorial/lesson-completion</code> | <a href="app/tutorial-lesson-completion.png"><img src="app/tutorial-lesson-completion.png" width="240" alt="Урок выполнен"></a> | <a href="figma/tutorial-lesson-completion.png"><img src="figma/tutorial-lesson-completion.png" width="240" alt="Урок выполнен (Figma)"></a> |
| Перезапуск обучения<br><code>/tutorial/restart</code> | <a href="app/tutorial-restart.png"><img src="app/tutorial-restart.png" width="240" alt="Перезапуск обучения"></a> | <a href="figma/tutorial-restart.png"><img src="figma/tutorial-restart.png" width="240" alt="Перезапуск обучения (Figma)"></a> |
| Творческое задание<br><code>/tutorial/creative</code> | <a href="app/tutorial-creative.png"><img src="app/tutorial-creative.png" width="240" alt="Творческое задание"></a> | <a href="figma/tutorial-creative.png"><img src="figma/tutorial-creative.png" width="240" alt="Творческое задание (Figma)"></a> |

## Настройки

| Экран | Приложение | Figma |
|---|---|---|
| Настройки<br><code>/settings</code> | <a href="app/settings.png"><img src="app/settings.png" width="240" alt="Настройки"></a> | <a href="figma/settings.png"><img src="figma/settings.png" width="240" alt="Настройки (Figma)"></a> |
| Личные данные<br><code>/settings/personal</code> | <a href="app/settings-personal.png"><img src="app/settings-personal.png" width="240" alt="Личные данные"></a> | <a href="figma/settings-personal.png"><img src="figma/settings-personal.png" width="240" alt="Личные данные (Figma)"></a> |
| Редактирование данных<br><code>/settings/personal/edit</code> | <a href="app/settings-personal-edit.png"><img src="app/settings-personal-edit.png" width="240" alt="Редактирование данных"></a> | <a href="figma/settings-personal-edit.png"><img src="figma/settings-personal-edit.png" width="240" alt="Редактирование данных (Figma)"></a> |
| Программа<br><code>/settings/program</code> | <a href="app/settings-program.png"><img src="app/settings-program.png" width="240" alt="Программа"></a> | <a href="figma/settings-program.png"><img src="figma/settings-program.png" width="240" alt="Программа (Figma)"></a> |
| Уровень сложности<br><code>/settings/difficulty</code> | <a href="app/settings-difficulty.png"><img src="app/settings-difficulty.png" width="240" alt="Уровень сложности"></a> | <a href="figma/settings-difficulty.png"><img src="figma/settings-difficulty.png" width="240" alt="Уровень сложности (Figma)"></a> |
| Безопасность<br><code>/settings/security</code> | <a href="app/settings-security.png"><img src="app/settings-security.png" width="240" alt="Безопасность"></a> | <a href="figma/settings-security.png"><img src="figma/settings-security.png" width="240" alt="Безопасность (Figma)"></a> |
| Смена email<br><code>/settings/security/email</code> | <a href="app/settings-security-email.png"><img src="app/settings-security-email.png" width="240" alt="Смена email"></a> | <a href="figma/settings-email.png"><img src="figma/settings-email.png" width="240" alt="Смена email (Figma)"></a> |
| Смена пароля<br><code>/settings/security/password</code> | <a href="app/settings-security-password.png"><img src="app/settings-security-password.png" width="240" alt="Смена пароля"></a> | <a href="figma/settings-password.png"><img src="figma/settings-password.png" width="240" alt="Смена пароля (Figma)"></a> |
| Код подтверждения<br><code>/settings/security/verification</code> | <a href="app/settings-security-verification.png"><img src="app/settings-security-verification.png" width="240" alt="Код подтверждения"></a> | <a href="figma/settings-verification.png"><img src="figma/settings-verification.png" width="240" alt="Код подтверждения (Figma)"></a> |
| Подписка<br><code>/settings/subscription</code> | <a href="app/settings-subscription.png"><img src="app/settings-subscription.png" width="240" alt="Подписка"></a> | <a href="figma/settings-subscription.png"><img src="figma/settings-subscription.png" width="240" alt="Подписка (Figma)"></a> |
| Смена тарифа<br><code>/settings/subscription/change</code> | <a href="app/settings-subscription-change.png"><img src="app/settings-subscription-change.png" width="240" alt="Смена тарифа"></a> | <a href="figma/settings-subscription-change.png"><img src="figma/settings-subscription-change.png" width="240" alt="Смена тарифа (Figma)"></a> |
| История платежей<br><code>/settings/subscription/payments</code> | <a href="app/settings-subscription-payments.png"><img src="app/settings-subscription-payments.png" width="240" alt="История платежей"></a> | <a href="figma/settings-payments.png"><img src="figma/settings-payments.png" width="240" alt="История платежей (Figma)"></a> |
| Переход на тариф дороже<br><code>/settings/subscription/upgrade</code> | <a href="app/settings-subscription-upgrade.png"><img src="app/settings-subscription-upgrade.png" width="240" alt="Переход на тариф дороже"></a> | <a href="figma/settings-subscription-upgrade.png"><img src="figma/settings-subscription-upgrade.png" width="240" alt="Переход на тариф дороже (Figma)"></a> |
| Переход на тариф дешевле<br><code>/settings/subscription/downgrade</code> | <a href="app/settings-subscription-downgrade.png"><img src="app/settings-subscription-downgrade.png" width="240" alt="Переход на тариф дешевле"></a> | <a href="figma/settings-subscription-downgrade.png"><img src="figma/settings-subscription-downgrade.png" width="240" alt="Переход на тариф дешевле (Figma)"></a> |
| Тариф оформлен<br><code>/settings/subscription/completed</code> | <a href="app/settings-subscription-completed.png"><img src="app/settings-subscription-completed.png" width="240" alt="Тариф оформлен"></a> | <a href="figma/settings-subscription-completed.png"><img src="figma/settings-subscription-completed.png" width="240" alt="Тариф оформлен (Figma)"></a> |
| Тариф оформлен: попап<br><code>/settings/subscription/completed</code> | <a href="app/settings-subscription-activated.png"><img src="app/settings-subscription-activated.png" width="240" alt="Тариф оформлен: попап"></a> | — |
| Тариф обновлён<br><code>/settings/subscription/updated</code> | <a href="app/settings-subscription-updated.png"><img src="app/settings-subscription-updated.png" width="240" alt="Тариф обновлён"></a> | <a href="figma/settings-subscription-updated.png"><img src="figma/settings-subscription-updated.png" width="240" alt="Тариф обновлён (Figma)"></a> |
| Тариф обновлён: попап<br><code>/settings/subscription/updated</code> | <a href="app/settings-subscription-changed.png"><img src="app/settings-subscription-changed.png" width="240" alt="Тариф обновлён: попап"></a> | — |

## Состояния

| Экран | Приложение | Figma |
|---|---|---|
| Загрузка<br><code>/loading</code> | <a href="app/loading.png"><img src="app/loading.png" width="240" alt="Загрузка"></a> | <a href="figma/loading.png"><img src="figma/loading.png" width="240" alt="Загрузка (Figma)"></a> |
| Обработка платежа<br><code>/loading/payment</code> | <a href="app/loading-payment.png"><img src="app/loading-payment.png" width="240" alt="Обработка платежа"></a> | <a href="figma/loading-payment-b.png"><img src="figma/loading-payment-b.png" width="240" alt="Обработка платежа (Figma)"></a> |
| Инфо-попап<br><code>/popup/default</code> | <a href="app/popup-default.png"><img src="app/popup-default.png" width="240" alt="Инфо-попап"></a> | — |
| Обучающий попап<br><code>/tutorial/popup</code> | <a href="app/tutorial-popup.png"><img src="app/tutorial-popup.png" width="240" alt="Обучающий попап"></a> | — |
