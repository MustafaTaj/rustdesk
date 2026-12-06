const screens = {
  display: { src: '/assets/app-display.png?v=2', alt: 'DAL Viewer Display settings showing scaling, scrolling, and image quality', caption: 'Display settings' },
  settings: { src: '/assets/app-settings.png?v=2', alt: 'DAL Viewer General settings showing appearance, language, and session preferences', caption: 'General settings' }
};
if (document.documentElement.lang === 'ar') {
  screens.display.alt = 'إعدادات العرض في DAL Viewer: حجم العرض والتمرير وجودة الصورة';
  screens.display.caption = 'إعدادات العرض';
  screens.settings.alt = 'الإعدادات العامة في DAL Viewer: المظهر واللغة وتفضيلات الجلسة';
  screens.settings.caption = 'الإعدادات العامة';
}
const preview = document.querySelector('#preview-image');
const caption = document.querySelector('#preview-caption');
const choices = document.querySelectorAll('[data-screen]');
for (const button of choices) {
  button.addEventListener('click', () => {
    const screen = screens[button.dataset.screen];
    if (!screen || !preview || button.getAttribute('aria-pressed') === 'true') return;
    for (const choice of choices) choice.setAttribute('aria-pressed', String(choice === button));
    preview.src = screen.src;
    preview.alt = screen.alt;
    caption.textContent = screen.caption;

  });
}
