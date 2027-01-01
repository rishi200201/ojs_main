(function () {
  function initBjisaForms() {
    // 0. Mobile navigation drawer toggle (with Escape, outside-click & resize cleanup)
    var toggleBtn = document.querySelector('.bjisa_mobile_toggle');
    var navBar = document.getElementById('bjisaPrimaryBar');
    var headerEl = document.getElementById('headerNavigationContainer');
    if (toggleBtn && navBar && !toggleBtn.dataset.bjisaNavInit) {
      toggleBtn.dataset.bjisaNavInit = '1';

      function setMenuOpen(open) {
        navBar.classList.toggle('is-open', open);
        toggleBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
        toggleBtn.classList.toggle('is-open', open);
      }

      toggleBtn.addEventListener('click', function () {
        setMenuOpen(!navBar.classList.contains('is-open'));
      });

      document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && navBar.classList.contains('is-open')) {
          setMenuOpen(false);
          toggleBtn.focus();
        }
      });

      document.addEventListener('click', function (e) {
        if (navBar.classList.contains('is-open') && headerEl && !headerEl.contains(e.target)) {
          setMenuOpen(false);
        }
      });

      window.addEventListener('resize', function () {
        if (window.innerWidth > 820 && navBar.classList.contains('is-open')) {
          setMenuOpen(false);
        }
      });
    }

    // 1. Add Show / Hide toggle button to all password fields (Login & Register)
    document.querySelectorAll('input[type="password"]').forEach(function (input) {
      if (input.dataset.bjisaToggleInit) return;
      input.dataset.bjisaToggleInit = '1';

      var wrap = document.createElement('div');
      wrap.className = 'bjisa-pw-wrap';
      input.parentNode.insertBefore(wrap, input);
      wrap.appendChild(input);

      var btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'bjisa-pw-toggle';
      btn.setAttribute('aria-label', 'Show password');
      btn.textContent = 'Show';
      btn.addEventListener('click', function () {
        var isHidden = input.type === 'password';
        input.type = isHidden ? 'text' : 'password';
        btn.textContent = isHidden ? 'Hide' : 'Show';
        btn.setAttribute('aria-label', isHidden ? 'Hide password' : 'Show password');
      });
      wrap.appendChild(btn);
    });

    // 2. Register form helpers: auto-lowercase username & live password match check
    var regForm = document.getElementById('register');
    if (!regForm) return;

    var userInput = regForm.querySelector('#username');
    if (userInput && !userInput.dataset.bjisaHintInit) {
      userInput.dataset.bjisaHintInit = '1';
      userInput.setAttribute('placeholder', 'e.g. john_smith or author123');
      var uHint = document.createElement('small');
      uHint.className = 'bjisa-field-hint';
      uHint.textContent = 'Lowercase letters, numbers, _ or - only (spaces auto-removed, uppercase auto-lowercased).';
      userInput.parentNode.appendChild(uHint);

      userInput.addEventListener('input', function () {
        var pos = userInput.selectionStart;
        var cleaned = userInput.value.toLowerCase().replace(/\s+/g, '');
        if (cleaned !== userInput.value) {
          userInput.value = cleaned;
          try { userInput.setSelectionRange(pos, pos); } catch (e) {}
        }
      });
      userInput.addEventListener('blur', function () {
        userInput.value = userInput.value.toLowerCase().replace(/[^a-z0-9_-]/g, '').replace(/^[^a-z0-9]+|[^a-z0-9]+$/g, '');
      });
    }

    var pw1 = regForm.querySelector('#password');
    var pw2 = regForm.querySelector('#password2');
    if (pw1 && pw2 && !pw2.dataset.bjisaMatchInit) {
      pw2.dataset.bjisaMatchInit = '1';

      var p1Hint = document.createElement('small');
      p1Hint.className = 'bjisa-field-hint';
      p1Hint.textContent = 'Simple & easy: at least 6 characters (letters or numbers).';
      pw1.closest('.bjisa-pw-wrap').parentNode.appendChild(p1Hint);

      var matchMsg = document.createElement('small');
      matchMsg.className = 'bjisa-field-hint bjisa-match-msg';
      pw2.closest('.bjisa-pw-wrap').parentNode.appendChild(matchMsg);

      function updateMatch() {
        if (!pw2.value) {
          matchMsg.textContent = '';
          matchMsg.className = 'bjisa-field-hint bjisa-match-msg';
          return;
        }
        if (pw1.value === pw2.value) {
          matchMsg.textContent = 'Passwords match';
          matchMsg.className = 'bjisa-field-hint bjisa-match-msg is-ok';
        } else {
          matchMsg.textContent = 'Passwords do not match yet';
          matchMsg.className = 'bjisa-field-hint bjisa-match-msg is-err';
        }
      }
      pw1.addEventListener('input', updateMatch);
      pw2.addEventListener('input', updateMatch);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initBjisaForms);
  } else {
    initBjisaForms();
  }
})();
