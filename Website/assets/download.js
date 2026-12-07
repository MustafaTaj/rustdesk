(async () => {
  const panel = document.querySelector('.recommended-download');
  if (!panel) return;
  const arabic = document.documentElement.lang === 'ar';
  const text = (en, ar) => arabic ? ar : en;
  const ua = navigator.userAgent;
  const hints = navigator.userAgentData;
  const platform = hints?.platform || navigator.platform || '';
  const ios = /iPhone|iPad|iPod/.test(ua) || (/Mac/.test(platform) && navigator.maxTouchPoints > 1);
  const device = ios ? 'iOS' : /Android/i.test(ua + platform) ? 'Android' : /Win/i.test(platform) ? 'Windows' : /Mac/i.test(platform) ? 'macOS' : /Linux/i.test(platform) ? 'Linux' : null;
  if (!device) return;
  const title = document.querySelector('#recommended-title');
  const description = document.querySelector('#recommended-description');
  const button = document.querySelector('#recommended-link');
  const note = document.querySelector('#recommended-note');
  const selector = document.querySelector('#download-chip');
  let architecture = '';
  let bitness = '';
  if (hints?.getHighEntropyValues && device !== 'Android' && device !== 'iOS') {
    try {
      ({ architecture = '', bitness = '' } = await hints.getHighEntropyValues(['architecture', 'bitness']));
    } catch {
      // Browsers may withhold architecture; keep the manual fallback available.
    }
  }
  const arm = /arm|aarch64/i.test(architecture || ua);
  let suffix = device === 'Windows' ? (arm ? '-aarch64.exe' : bitness === '32' || /WOW64|Win32|i686/.test(ua) ? '-x86-sciter.exe' : '-x86_64.exe') : device === 'Android' ? '-universal-signed.apk' : device === 'Linux' ? (arm ? '-aarch64.AppImage' : '-x86_64.AppImage') : '-aarch64.dmg';
  const update = () => {
    const match = Array.from(document.querySelectorAll('.download-card a')).find(a => a.getAttribute('href').endsWith(suffix));
    if (!match) return false;
    button.href = match.href;
    button.textContent = text(`Download for ${device}`, `تحميل لنظام ${device}`);
    button.hidden = false;
    return true;
  };
  title.textContent = device === 'iOS' ? text('No iPhone or iPad download yet', 'لا يتوفر تحميل لـ iPhone أو iPad حاليًا') : text(`DAL Viewer for ${device}`, `DAL Viewer لنظام ${device}`);
  description.textContent = text('Ready for your support session.', 'جاهز لجلسة الدعم.');
  if (device === 'macOS') {
    if (architecture) {
      suffix = arm ? '-aarch64.dmg' : '-x86_64.dmg';
      note.textContent = arm ? 'Apple silicon · DMG' : 'Intel · DMG';
    } else {
      selector.parentElement.hidden = false;
      note.textContent = text('Choose your chip in Apple menu → About This Mac. Apple silicon is selected by default.', 'تحقق من الشريحة في قائمة Apple ← حول هذا الـ Mac. تم تحديد Apple silicon افتراضيًا.');
      selector.addEventListener('change', () => { suffix = `-${selector.value}.dmg`; update(); });
    }
  } else if (device === 'Linux') {
    note.textContent = text('AppImage. Make the file executable, then open it. Other packages are below.', 'ملف AppImage. امنح الملف صلاحية التنفيذ ثم افتحه. تتوفر حزم أخرى أدناه.');
  } else if (device !== 'iOS') {
    note.textContent = text('Version 1.0.0 · Nightly build', 'الإصدار 1.0.0 · نسخة تجريبية ليلية');
  } else {
    description.textContent = text('Choose another device below, or contact your support team.', 'اختر جهازًا آخر أدناه، أو تواصل مع فريق الدعم.');
  }
  if (device !== 'iOS' && !update()) return;
  panel.hidden = false;
  document.querySelector('.all-downloads').open = false;
})();
