/* ==========================================================================
   VxPanel – site logic
   No dependencies. Navigation, header state, scrollspy and scroll reveal.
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

  /* ---------- Scrollspy: highlight the section in view (landing page) ---------- */

  var spyLinks = Array.prototype.slice.call(document.querySelectorAll('.primary-nav a[href^="#"]'));

  if (spyLinks.length && 'IntersectionObserver' in window) {
    var linkFor = {};

    spyLinks.forEach(function (link) {
      var id = link.getAttribute('href').slice(1);
      if (document.getElementById(id)) linkFor[id] = link;
    });

    var setActive = function (id) {
      spyLinks.forEach(function (link) {
        var on = link === linkFor[id];
        link.classList.toggle('is-active', on);
        if (on) {
          link.setAttribute('aria-current', 'location');
        } else {
          link.removeAttribute('aria-current');
        }
      });
    };

    var spyTargets = Object.keys(linkFor).map(function (id) {
      return document.getElementById(id);
    });
    var hero = document.querySelector('.hero');
    if (hero) spyTargets.push(hero);

    var spy = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) setActive(entry.target.id || null);
      });
    }, { rootMargin: '-42% 0px -52% 0px', threshold: 0 });

    spyTargets.forEach(function (target) {
      spy.observe(target);
    });
  }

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
      }, { rootMargin: '0px 0px -7% 0px', threshold: 0.05 });

      revealElements.forEach(function (element) {
        revealObserver.observe(element);
      });
    }
  }
})();
