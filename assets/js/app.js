/* ==========================================================================
   VxPanel – Seitenlogik
   Keine Abhängigkeiten. Alle Inhalte kommen aus site-data.js oder dem HTML.
   ========================================================================== */
(function () {
  'use strict';

  var data = window.VXPANEL_DATA || {};
  var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function $(selector, root) {
    return (root || document).querySelector(selector);
  }

  function $$(selector, root) {
    return Array.prototype.slice.call((root || document).querySelectorAll(selector));
  }

  function escapeHTML(value) {
    return String(value == null ? '' : value).replace(/[&<>"']/g, function (char) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[char];
    });
  }

  /* ---------- Header-Zustand & mobile Navigation ---------- */

  var header = $('[data-header]');
  var navToggle = $('[data-nav-toggle]');
  var primaryNav = $('#primary-nav');

  function setNav(open) {
    if (!header || !navToggle) return;
    header.classList.toggle('nav-open', open);
    navToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    navToggle.setAttribute('aria-label', open ? 'Menü schließen' : 'Menü öffnen');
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
      if (window.innerWidth > 960 && header.classList.contains('nav-open')) setNav(false);
    });

    var onScroll = function () {
      header.classList.toggle('is-scrolled', window.scrollY > 8);
    };
    onScroll();
    window.addEventListener('scroll', onScroll, { passive: true });
  }

  /* ---------- Platzhalter-Links aus site-data.js ---------- */

  function linkUrl(key) {
    var value = data.links && data.links[key];
    return typeof value === 'string' ? value.trim() : '';
  }

  $$('[data-link]').forEach(function (element) {
    var key = element.getAttribute('data-link');
    var url = linkUrl(key);
    var card = element.closest('[data-access-card]');

    if (url) {
      element.setAttribute('href', url);
      if (/^https?:\/\//i.test(url)) {
        element.setAttribute('target', '_blank');
        element.setAttribute('rel', 'noopener noreferrer');
      }
      element.removeAttribute('aria-disabled');
      element.classList.add('is-live');

      var activeLabel = element.getAttribute('data-link-label-active');
      if (activeLabel) element.textContent = activeLabel;

      if (card) {
        card.classList.remove('is-placeholder');
        var state = $('[data-access-state]', card);
        if (state) state.textContent = 'Bereit';
      }
      return;
    }

    // Kein Link hinterlegt: Karten-Buttons bleiben sichtbar deaktiviert.
    if (element.hasAttribute('data-link-self')) {
      element.setAttribute('aria-disabled', 'true');
      element.addEventListener('click', function (event) {
        event.preventDefault();
      });
    }
  });

  /* ---------- Scroll-Reveal ---------- */

  var revealElements = $$('.reveal');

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
      }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });

      revealElements.forEach(function (element) {
        revealObserver.observe(element);
      });
    }
  }

  /* ---------- Spiele-Vorschau ---------- */

  var gamesGrid = $('[data-games-grid]');
  var filterGroup = $('[data-game-filters]');
  var gameCount = $('[data-game-count]');
  var filterStatus = $('[data-filter-status]');

  function renderGames() {
    if (!gamesGrid) return;

    var games = Array.isArray(data.games) ? data.games : [];
    var categories = Array.isArray(data.gameCategories) ? data.gameCategories.slice() : [];

    // Kategorien aus den Spielen ergänzen, damit neue Einträge direkt funktionieren.
    games.forEach(function (game) {
      if (game.category && categories.indexOf(game.category) === -1) categories.push(game.category);
    });

    if (!games.length) {
      gamesGrid.innerHTML = '<p class="noscript-note">Die Spiele-Vorschau wird gerade vorbereitet.</p>';
      if (filterGroup) filterGroup.innerHTML = '';
      if (gameCount) gameCount.textContent = '';
      return;
    }

    gamesGrid.innerHTML = games.map(function (game) {
      var tone = Math.min(6, Math.max(1, parseInt(game.tone, 10) || 1));
      return (
        '<article class="game-card" data-category="' + escapeHTML(game.category || '') + '">' +
          '<div class="game-tile tone-' + tone + '">' +
            '<span class="game-glyph" aria-hidden="true">' + escapeHTML(game.glyph || '') + '</span>' +
            '<span class="game-tag">Beispiel</span>' +
          '</div>' +
          '<div class="game-body">' +
            '<h3 class="game-name">' + escapeHTML(game.name) + '</h3>' +
            '<p class="game-detail">' + escapeHTML(game.category) + ' · ' + escapeHTML(game.detail) + '</p>' +
          '</div>' +
        '</article>'
      );
    }).join('') +
      '<article class="game-card game-card--more" data-always>' +
        '<span class="more-icon" aria-hidden="true"><svg class="icon"><use href="#i-plus"/></svg></span>' +
        '<div class="game-more-body">' +
          '<h3 class="game-name">Dein Spiel fehlt?</h3>' +
          '<p class="game-detail">Die finale Liste wächst mit dem Panel.</p>' +
        '</div>' +
      '</article>';

    var cards = $$('.game-card:not([data-always])', gamesGrid);

    if (!filterGroup) return;

    var availableCategories = categories.filter(function (category) {
      return cards.some(function (card) { return card.getAttribute('data-category') === category; });
    });

    var filterValues = ['Alle'].concat(availableCategories);
    filterGroup.innerHTML = filterValues.map(function (category, index) {
      return '<button class="filter-btn" type="button" data-filter="' + escapeHTML(category) + '" aria-pressed="' + (index === 0 ? 'true' : 'false') + '">' + escapeHTML(category) + '</button>';
    }).join('');

    function applyFilter(category) {
      var visible = 0;

      cards.forEach(function (card) {
        var show = category === 'Alle' || card.getAttribute('data-category') === category;
        card.hidden = !show;
        if (show) {
          visible += 1;
          if (!reduceMotion) {
            card.classList.remove('is-entering');
            // Reflow, damit die kleine Eingangsanimation erneut startet.
            void card.offsetWidth;
            card.classList.add('is-entering');
          }
        }
      });

      $$('.filter-btn', filterGroup).forEach(function (button) {
        button.setAttribute('aria-pressed', button.getAttribute('data-filter') === category ? 'true' : 'false');
      });

      if (gameCount) {
        gameCount.textContent = category === 'Alle'
          ? visible + ' Beispiel-Titel'
          : visible + ' von ' + games.length + ' Beispiel-Titeln';
      }

      if (filterStatus) {
        filterStatus.textContent = visible + ' Beispiel-Titel' +
          (category === 'Alle' ? ' insgesamt.' : ' in der Kategorie ' + category + '.');
      }
    }

    filterGroup.addEventListener('click', function (event) {
      var button = event.target.closest('.filter-btn');
      if (!button) return;
      applyFilter(button.getAttribute('data-filter'));
    });

    applyFilter('Alle');
  }

  renderGames();

  /* ---------- Panel-Tabs (barrierefrei mit Pfeiltasten) ---------- */

  var tablist = $('.panel-tabs');

  if (tablist) {
    var tabs = $$('[role="tab"]', tablist);
    var panelTitle = $('.panel-topline h3');

    function selectTab(selectedTab, moveFocus) {
      tabs.forEach(function (tab) {
        var isSelected = tab === selectedTab;
        tab.setAttribute('aria-selected', isSelected ? 'true' : 'false');
        tab.setAttribute('tabindex', isSelected ? '0' : '-1');

        var pane = document.getElementById(tab.getAttribute('aria-controls'));
        if (pane) pane.hidden = !isSelected;
      });

      if (panelTitle && selectedTab.hasAttribute('data-panel-title')) {
        panelTitle.textContent = selectedTab.getAttribute('data-panel-title');
      }

      if (moveFocus) selectedTab.focus();
    }

    tabs.forEach(function (tab, index) {
      tab.addEventListener('click', function () {
        selectTab(tab, false);
      });

      tab.addEventListener('keydown', function (event) {
        var nextIndex = null;

        if (event.key === 'ArrowRight') nextIndex = (index + 1) % tabs.length;
        else if (event.key === 'ArrowLeft') nextIndex = (index - 1 + tabs.length) % tabs.length;
        else if (event.key === 'Home') nextIndex = 0;
        else if (event.key === 'End') nextIndex = tabs.length - 1;

        if (nextIndex !== null) {
          event.preventDefault();
          selectTab(tabs[nextIndex], true);
        }
      });
    });
  }

  /* ---------- VPS-Beispielkarten ---------- */

  var vpsGrid = $('[data-vps-grid]');

  if (vpsGrid) {
    var plans = Array.isArray(data.vpsPlans) ? data.vpsPlans : [];

    vpsGrid.innerHTML = plans.map(function (plan, index) {
      var number = ('0' + (index + 1)).slice(-2);
      return (
        '<article class="vps-card" aria-label="Beispielkonfiguration ' + escapeHTML(plan.name) + '">' +
          '<div class="vps-card-top">' +
            '<span class="vps-badge">Beispiel</span>' +
            '<span class="vps-index" aria-hidden="true">' + number + '</span>' +
          '</div>' +
          '<div class="vps-title-row">' +
            '<h3>' + escapeHTML(plan.name) + '</h3>' +
            '<span class="vps-price">' + escapeHTML(plan.price || 'Preis folgt') + '</span>' +
          '</div>' +
          '<p class="vps-text">' + escapeHTML(plan.text) + '</p>' +
          '<dl class="vps-specs">' +
            '<div><dt>CPU</dt><dd>' + escapeHTML(plan.cpu) + '</dd></div>' +
            '<div><dt>RAM</dt><dd>' + escapeHTML(plan.ram) + '</dd></div>' +
            '<div><dt>Speicher</dt><dd>' + escapeHTML(plan.storage) + '</dd></div>' +
          '</dl>' +
        '</article>'
      );
    }).join('');
  }
})();
