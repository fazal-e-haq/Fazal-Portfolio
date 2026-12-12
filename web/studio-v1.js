'use strict';
(() => {
  const art = document.querySelector('.hero-art');
  if (!art) return;
  const motion = matchMedia('(min-width: 741px) and (prefers-reduced-motion: no-preference)');
  let frame = 0;
  const paint = () => {
    frame = 0;
    const distance = Math.min(300, scrollY);
    art.style.setProperty('--lift', (distance * -0.075).toFixed(1) + 'px');
    art.style.setProperty('--drift', (distance * 0.055).toFixed(1) + 'px');
  };
  const draw = () => { if (!frame) frame = requestAnimationFrame(paint); };
  const sync = () => {
    removeEventListener('scroll', draw);
    cancelAnimationFrame(frame);
    frame = 0;
    art.style.removeProperty('--lift');
    art.style.removeProperty('--drift');
    if (motion.matches) {
      addEventListener('scroll', draw, {passive:true});
      draw();
    }
  };
  motion.addEventListener('change', sync);
  sync();
})();

// Preserve the portfolio's existing measurement ID on production only.
if (location.hostname === 'fazal-portfolio.web.app') {
  addEventListener('load', () => {
    const measure = () => {
      window.dataLayer = window.dataLayer || [];
      function gtag() { window.dataLayer.push(arguments); }
      gtag('js', new Date());
      gtag('config', 'G-CPYQRHSMVQ');
      const tag = document.createElement('script');
      tag.async = true;
      tag.src = 'https://www.googletagmanager.com/gtag/js?id=G-CPYQRHSMVQ';
      document.head.append(tag);
    };
    if ('requestIdleCallback' in window) requestIdleCallback(measure, {timeout:3000});
    else setTimeout(measure, 1000);
  }, {once:true});
}
