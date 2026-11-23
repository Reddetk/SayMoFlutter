// One entry per route: the URL, the file name in screens/app, and the Figma
// reference export name in screens/figma (null when the file has no such frame).
// File names are stable: renaming one breaks the image history in GitHub.
export const screens = [
  { route: '/', file: 'launch', title: 'Запуск', group: 'Старт и вход', figma: 'launch-227-1922' },
  { route: '/sign-in', file: 'auth-sign-in', title: 'Вход', group: 'Старт и вход', figma: 'auth-sign-in' },
  { route: '/sign-up', file: 'auth-sign-up', title: 'Регистрация', group: 'Старт и вход', figma: 'auth-sign-up' },
  { route: '/verification-code', file: 'auth-verification', title: 'Код из письма', group: 'Старт и вход', figma: 'auth-verification' },
  { route: '/forgot-password', file: 'auth-forgot-password', title: 'Забыли пароль', group: 'Старт и вход', figma: 'auth-forgot' },
  { route: '/reset-password', file: 'auth-reset-password', title: 'Новый пароль', group: 'Старт и вход', figma: 'auth-reset' },
  { route: '/auth-error', file: 'auth-error', title: 'Ошибка входа', group: 'Старт и вход', figma: 'auth-error' },

  { route: '/home', file: 'home', title: 'Главная', group: 'Главная и уроки', figma: 'home-new-user' },
  { route: '/trial/lesson-01', file: 'trial-lesson-01', title: 'Пробный урок 1', group: 'Главная и уроки', figma: 'trial-lesson-01' },
  { route: '/trial/lesson-02', file: 'trial-lesson-02', title: 'Пробный урок 2', group: 'Главная и уроки', figma: 'trial-lesson-02' },
  { route: '/trial/lesson-03', file: 'trial-lesson-03', title: 'Пробный урок 3', group: 'Главная и уроки', figma: 'trial-lesson-03' },
  { route: '/trial/difficulty', file: 'trial-difficulty', title: 'Оценка сложности', group: 'Главная и уроки', figma: 'trial-difficulty' },
  { route: '/trial/submit-answer', file: 'trial-submit-answer', title: 'Отправка ответа', group: 'Главная и уроки', figma: 'trial-submit-answer' },
  { route: '/tutorial/lesson-completion', file: 'tutorial-lesson-completion', title: 'Урок выполнен', group: 'Главная и уроки', figma: 'tutorial-lesson-completion' },
  { route: '/tutorial/restart', file: 'tutorial-restart', title: 'Перезапуск обучения', group: 'Главная и уроки', figma: 'tutorial-restart' },
  { route: '/tutorial/creative', file: 'tutorial-creative', title: 'Творческое задание', group: 'Главная и уроки', figma: 'tutorial-creative' },

  { route: '/settings', file: 'settings', title: 'Настройки', group: 'Настройки', figma: 'settings' },
  { route: '/settings/personal', file: 'settings-personal', title: 'Личные данные', group: 'Настройки', figma: 'settings-personal' },
  { route: '/settings/personal/edit', file: 'settings-personal-edit', title: 'Редактирование данных', group: 'Настройки', figma: 'settings-personal-edit' },
  { route: '/settings/program', file: 'settings-program', title: 'Программа', group: 'Настройки', figma: 'settings-program' },
  { route: '/settings/difficulty', file: 'settings-difficulty', title: 'Уровень сложности', group: 'Настройки', figma: 'settings-difficulty' },
  { route: '/settings/security', file: 'settings-security', title: 'Безопасность', group: 'Настройки', figma: 'settings-security' },
  { route: '/settings/security/email', file: 'settings-security-email', title: 'Смена email', group: 'Настройки', figma: 'settings-email' },
  { route: '/settings/security/password', file: 'settings-security-password', title: 'Смена пароля', group: 'Настройки', figma: 'settings-password' },
  { route: '/settings/security/verification', file: 'settings-security-verification', title: 'Код подтверждения', group: 'Настройки', figma: 'settings-verification' },
  { route: '/settings/subscription', file: 'settings-subscription', title: 'Подписка', group: 'Настройки', figma: 'settings-subscription' },
  { route: '/settings/subscription/change', file: 'settings-subscription-change', title: 'Смена тарифа', group: 'Настройки', figma: 'settings-subscription-change' },
  { route: '/settings/subscription/payments', file: 'settings-subscription-payments', title: 'История платежей', group: 'Настройки', figma: 'settings-payments' },
  { route: '/settings/subscription/upgrade', file: 'settings-subscription-upgrade', title: 'Переход на тариф дороже', group: 'Настройки', figma: 'settings-subscription-upgrade' },
  { route: '/settings/subscription/downgrade', file: 'settings-subscription-downgrade', title: 'Переход на тариф дешевле', group: 'Настройки', figma: 'settings-subscription-downgrade' },
  { route: '/settings/subscription/completed', file: 'settings-subscription-completed', title: 'Тариф оформлен', group: 'Настройки', figma: 'settings-subscription-completed' },
  { route: '/settings/subscription/updated', file: 'settings-subscription-updated', title: 'Тариф обновлён', group: 'Настройки', figma: 'settings-subscription-updated' },

  { route: '/loading', file: 'loading', title: 'Загрузка', group: 'Состояния', figma: 'loading' },
  { route: '/loading/payment', file: 'loading-payment', title: 'Обработка платежа', group: 'Состояния', figma: 'loading-payment-b' },
  { route: '/popup/default', file: 'popup-default', title: 'Инфо-попап', group: 'Состояния', figma: null },
  { route: '/tutorial/popup', file: 'tutorial-popup', title: 'Обучающий попап', group: 'Состояния', figma: null },
];
