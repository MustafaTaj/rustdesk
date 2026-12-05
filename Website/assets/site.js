const screens = {
  display: { src: '/assets/app-display.png', alt: 'DAL Viewer Display settings showing scaling, scrolling, and image quality', caption: 'Display · Make the remote screen work for you.' },
  settings: { src: '/assets/app-settings.png', alt: 'DAL Viewer General settings showing theme, language, and recording preferences', caption: 'General · Your preferences, all in one place.' }
};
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
    if (matchMedia('(prefers-reduced-motion: no-preference)').matches) {
      preview.animate([{ opacity: 0.4, transform: 'translateY(6px)' }, { opacity: 1, transform: 'translateY(0)' }], { duration: 280, easing: 'ease-out' });
    }
  });
}
