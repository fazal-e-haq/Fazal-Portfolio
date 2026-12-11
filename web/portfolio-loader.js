// Progressively enhance the homepage. Keep the HTML if a visitor is already
// reading it, uses an anchored link, or the Flutter engine cannot start.
(() => {
  const fallback = document.getElementById('portfolio-html');
  if (!fallback || location.hash) return;
  let engaged = false;
  const markEngaged = () => { engaged = true; };
  fallback.addEventListener('focusin', markEngaged, {once: true});
  window.addEventListener('scroll', markEngaged, {once: true, passive: true});

  const finish = () => requestAnimationFrame(() => requestAnimationFrame(() => {
    if (!engaged && !location.hash && document.querySelector('#portfolio-app flutter-view')) {
      document.documentElement.classList.add('portfolio-ready');
      fallback.hidden = true;
    }
  }));
  window.addEventListener('flutter-first-frame', finish, {once: true});

  // Mount Flutter in a separate layer so a partial startup never covers the HTML.
  const bootstrap = document.createElement('script');
  bootstrap.src = '/flutter_bootstrap.js';
  bootstrap.async = true;
  document.body.append(bootstrap);

  window.dataLayer = window.dataLayer || [];
  function gtag() { window.dataLayer.push(arguments); }
  window.logPortfolioEvent = (name, params) => {
    try { gtag('event', name, typeof params === 'string' ? JSON.parse(params) : params); }
    catch (_) { /* Analytics must never interrupt the page. */ }
  };
  gtag('js', new Date());
  gtag('config', 'G-CPYQRHSMVQ');
  const analytics = document.createElement('script');
  analytics.async = true;
  analytics.src = 'https://www.googletagmanager.com/gtag/js?id=G-CPYQRHSMVQ';
  document.head.append(analytics);
})();
