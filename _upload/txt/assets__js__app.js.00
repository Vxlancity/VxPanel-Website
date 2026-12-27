/* ==========================================================================
   VxPanel – site logic
   No dependencies. Navigation, copy buttons and scroll reveal.
   ========================================================================== */
(function () {
  'use strict';

  var header = document.querySelector('[data-header]');
  var navToggle = document.querySelector('[data-nav-toggle]');
  var primaryNav = document.getElementById('primary-nav');
  var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---------- Header state & mobile navigation ---------- */

  function setNav(open) {
    if (!header || !navToggle) return;
    header.classList.toggle('nav-open', open);
    navToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    navToggle.setAttribute('aria-label', open ? 'Close menu' : 'Open menu');
  }

  if (header && navToggle && primaryNav) {
    navToggle.addEventListener('click', function () {
      setNav(!header.classList.contains('nav-open'));
    });

    primaryNav.addEventListener('click', function (event) {
      if (event.target.closest('a')) setNav(false);
    });

    document.addEventListener('click', function (event) {
      if (header.classList.contains('nav-open') && !header.contains(event.target)) setNav(false);
    });

    document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape' && header.classList.contains('nav-open')) {
        setNav(false);
        navToggle.focus();
      }
    });

    window.addEventListener('resize', function () {
      if (window.innerWidth > 920 && header.classList.contains('nav-open')) setNav(false);
    });

    var onScroll = function () {
      header.classList.toggle('is-scrolled', window.scrollY > 8);
    };
    onScroll();
    window.addEventListener('scroll', onScroll, { passive: true });
  }

  /* ---------- Copy buttons (install command) ---------- */

  function fallbackCopy(text) {
    var field = document.createElement('textarea');
    field.value = text;
    field.setAttribute('readonly', '');
    field.style.position = 'fixed';
    field.style.top = '0';
    field.style.left = '0';
    field.style.opacity = '0';
    document.body.appendChild(field);
    field.select();

    var ok = false;
    try {
      ok = document.execCommand('copy');
    } catch (error) {
      ok = false;
    }

    document.body.removeChild(field);
    return ok;
  }

  Array.prototype.slice.call(document.querySelectorAll('[data-copy]')).forEach(function (button) {
    button.addEventListener('click', function () {
      var target = document.querySelector(button.getAttribute('data-copy'));
      if (!target) return;

      var text = (target.textContent || '').trim();
      var status = document.querySelector('[data-copy-status]');
      var timer = button._copyTimer;

      function finish(ok) {
        window.clearTimeout(timer);

        if (!ok) {
          if (status) status.textContent = 'Copy failed. Select the command and copy it manually.';
          return;
        }

        button.textContent = 'Copied';
        button.classList.add('is-copied');
        if (status) status.textContent = 'Command copied to clipboard.';

        button._copyTimer = window.setTimeout(function () {
          button.textContent = 'Copy';
          button.classList.remove('is-copied');
          if (status) status.textContent = '';
        }, 2400);
      }

      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(
          function () { finish(true); },
          function () { finish(fallbackCopy(text)); }
        );
      } else {
        finish(fallbackCopy(text));
      }
    });
  });

  /* ---------- Scroll reveal ---------- */

  var revealElements = Array.prototype.slice.call(document.querySelectorAll('.reveal'));

  if (revealElements.length) {
    if (reduceMotion || !('IntersectionObserver' in window)) {
      revealElements.forEach(function (element) {
        element.classList.add('is-visible');
      });
    } else {
      var revealObserver = new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            revealObserver.unobserve(entry.target);
          }
        });
      }, { rootMargin: '0px 0px -6% 0px', threshold: 0.06 });

      revealElements.forEach(function (element) {
        revealObserver.observe(element);
      });
    }
  }
})();
