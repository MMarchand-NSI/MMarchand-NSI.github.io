/* Fenêtre flottante escamotable pour la console SQL.
 *
 * Elle n'exécute rien elle-même : elle DÉPLACE la console du greffon
 * sqlite-console (le div#ideN produit par {{sqlide}}) dans un panneau fixe.
 * Même worker, même base, même bouton. Un élève qui écrit un INSERT dans le
 * panneau le voit dans un SELECT lancé juste après, puisque c'est la même
 * console, simplement rangée ailleurs.
 *
 * Déclenchement : la page contient <div data-sql-flottant="true"></div>.
 * Si la page porte plusieurs consoles (bases différentes), on ne fait rien.
 */
(function () {
  'use strict';

  var CLE_CACHE = 'sqlFlottantCache';
  var CLE_REDUIT = 'sqlFlottantReduit';

  function pret(fn) {
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', fn);
    } else {
      fn();
    }
  }

  // Le greffon construit son éditeur de façon asynchrone : on attend que
  // CodeMirror soit en place avant de déplacer quoi que ce soit.
  function quandPret(ide, fn, restant) {
    if (restant === undefined) restant = 100;
    if (ide.querySelector('.CodeMirror') || restant <= 0) {
      fn(!!ide.querySelector('.CodeMirror'));
      return;
    }
    setTimeout(function () { quandPret(ide, fn, restant - 1); }, 100);
  }

  function rafraichir(ide) {
    var cm = ide.querySelector('.CodeMirror');
    if (cm && cm.CodeMirror) cm.CodeMirror.refresh();
  }

  function deplacable(panneau, poignee) {
    var bouge = false, x0, y0, g0, h0;
    poignee.addEventListener('mousedown', function (e) {
      if (e.target.tagName === 'BUTTON') return;
      bouge = true;
      x0 = e.clientX; y0 = e.clientY;
      g0 = panneau.offsetLeft; h0 = panneau.offsetTop;
      poignee.style.cursor = 'grabbing';
      e.preventDefault();
    });
    document.addEventListener('mousemove', function (e) {
      if (!bouge) return;
      var g = Math.max(0, Math.min(g0 + e.clientX - x0, window.innerWidth - 80));
      var h = Math.max(0, Math.min(h0 + e.clientY - y0, window.innerHeight - 40));
      panneau.style.left = g + 'px';
      panneau.style.top = h + 'px';
      panneau.style.right = 'auto';
      panneau.style.bottom = 'auto';
    });
    document.addEventListener('mouseup', function () {
      bouge = false;
      poignee.style.cursor = '';
    });
  }

  function redimensionnable(panneau, ide) {
    ['n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw'].forEach(function (sens) {
      var p = document.createElement('div');
      p.className = 'resizer resizer-' + sens;
      panneau.appendChild(p);
      p.addEventListener('mousedown', function (e) {
        e.preventDefault(); e.stopPropagation();
        var x0 = e.clientX, y0 = e.clientY;
        var l0 = panneau.offsetWidth, h0 = panneau.offsetHeight;
        var g0 = panneau.offsetLeft, t0 = panneau.offsetTop;
        function bouge(ev) {
          var dx = ev.clientX - x0, dy = ev.clientY - y0;
          var lMin = 320, hMin = 220;
          var lMax = window.innerWidth - 20, hMax = window.innerHeight - 20;
          if (sens.indexOf('e') > -1) {
            panneau.style.width = Math.min(Math.max(l0 + dx, lMin), lMax) + 'px';
          }
          if (sens.indexOf('w') > -1) {
            var l = Math.min(Math.max(l0 - dx, lMin), lMax);
            if (l > lMin) { panneau.style.width = l + 'px'; panneau.style.left = g0 + dx + 'px'; panneau.style.right = 'auto'; }
          }
          if (sens.indexOf('s') > -1) {
            panneau.style.height = Math.min(Math.max(h0 + dy, hMin), hMax) + 'px';
          }
          if (sens.indexOf('n') > -1) {
            var h = Math.min(Math.max(h0 - dy, hMin), hMax);
            if (h > hMin) { panneau.style.height = h + 'px'; panneau.style.top = t0 + dy + 'px'; panneau.style.bottom = 'auto'; }
          }
          rafraichir(ide);
        }
        function fini() {
          document.removeEventListener('mousemove', bouge);
          document.removeEventListener('mouseup', fini);
          rafraichir(ide);
        }
        document.addEventListener('mousemove', bouge);
        document.addEventListener('mouseup', fini);
      });
    });
  }

  pret(function () {
    var marque = document.querySelector('[data-sql-flottant="true"]');
    if (!marque) return;

    var ides = document.querySelectorAll('article div[id^="ide"]');
    if (ides.length !== 1) return;   // plusieurs bases : on laisse en place
    var ide = ides[0];

    quandPret(ide, function () {
      var panneau = document.createElement('div');
      panneau.id = 'sql-flottant';
      panneau.innerHTML =
        '<div class="console-header" id="sql-flottant-barre">' +
        '<span>Console SQL</span>' +
        '<span><button type="button" id="sql-flottant-reduire" title="Réduire">\u2212</button>' +
        '<button type="button" id="sql-flottant-fermer" title="Fermer">\u2715</button></span>' +
        '</div><div id="sql-flottant-corps"></div>';
      document.body.appendChild(panneau);

      var corps = panneau.querySelector('#sql-flottant-corps');
      var place = document.createElement('div');
      place.className = 'sql-flottant-place';
      ide.parentNode.insertBefore(place, ide);
      corps.appendChild(ide);
      rafraichir(ide);

      var rappel = document.createElement('button');
      rappel.type = 'button';
      rappel.id = 'sql-flottant-rappel';
      rappel.textContent = 'SQL';
      rappel.title = 'Rouvrir la console SQL';
      document.body.appendChild(rappel);

      place.innerHTML = '<p>La console SQL est dans la fenêtre flottante, en bas à droite. ' +
        'Tu peux la déplacer par sa barre de titre, la redimensionner par ses bords, ' +
        'la réduire ou la fermer. <button type="button" class="sql-flottant-ouvrir">Afficher la console</button></p>';

      function montrer() {
        panneau.style.display = 'flex';
        rappel.style.display = 'none';
        localStorage.removeItem(CLE_CACHE);
        rafraichir(ide);
      }
      function cacher() {
        panneau.style.display = 'none';
        rappel.style.display = 'block';
        localStorage.setItem(CLE_CACHE, '1');
      }
      function reduire(etat) {
        corps.style.display = etat ? 'none' : 'flex';
        panneau.style.height = etat ? 'auto' : '';
        panneau.classList.toggle('reduit', etat);
        document.getElementById('sql-flottant-reduire').textContent = etat ? '+' : '\u2212';
        localStorage.setItem(CLE_REDUIT, etat ? '1' : '0');
        if (!etat) rafraichir(ide);
      }

      document.getElementById('sql-flottant-fermer').addEventListener('click', cacher);
      rappel.addEventListener('click', montrer);
      place.querySelector('.sql-flottant-ouvrir').addEventListener('click', montrer);
      document.getElementById('sql-flottant-reduire').addEventListener('click', function () {
        reduire(!panneau.classList.contains('reduit'));
      });

      deplacable(panneau, document.getElementById('sql-flottant-barre'));
      redimensionnable(panneau, ide);

      reduire(localStorage.getItem(CLE_REDUIT) === '1');
      if (localStorage.getItem(CLE_CACHE) === '1') cacher(); else montrer();
    });
  });
})();
