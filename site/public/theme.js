(function () {
  const storageKey = 'cooksmart_theme';

  try {
    const savedTheme = localStorage.getItem(storageKey);
    if (savedTheme === 'light' || savedTheme === 'dark') {
      document.documentElement.dataset.theme = savedTheme;
    }
  } catch (error) {
    console.error('Unable to load the saved theme preference', error);
  }

  function initializeThemeToggle() {
    const themeToggle = document.getElementById('theme-toggle');
    if (!themeToggle) return;

    const themeIcon = document.getElementById('theme-icon');
    const themeLabel = document.getElementById('theme-label');

    function updateThemeButton() {
      const isLight = document.documentElement.dataset.theme === 'light';
      const nextLabel = isLight ? 'Switch to dark mode' : 'Switch to light mode';
      themeToggle.setAttribute('aria-label', nextLabel);
      themeToggle.title = nextLabel;
      if (themeIcon) themeIcon.textContent = isLight ? 'dark_mode' : 'light_mode';
      if (themeLabel) themeLabel.textContent = isLight ? 'Dark mode' : 'Light mode';
    }

    updateThemeButton();
    themeToggle.addEventListener('click', function () {
      const nextTheme =
        document.documentElement.dataset.theme === 'light' ? 'dark' : 'light';
      document.documentElement.dataset.theme = nextTheme;
      updateThemeButton();
      try {
        localStorage.setItem(storageKey, nextTheme);
      } catch (error) {
        console.error('Unable to save the theme preference', error);
      }
    });
  }

  document.addEventListener('DOMContentLoaded', initializeThemeToggle, { once: true });
})();
