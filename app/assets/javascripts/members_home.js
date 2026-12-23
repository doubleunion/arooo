$(document).ready(function () {
  // theme.scss masks the door code; this only reveals and hides it
  $('.secret-toggle').on('click', function () {
    var $toggle = $(this);
    var reveal = !$toggle.prev('.js-secret').hasClass('is-revealed');
    $toggle.prev('.js-secret').toggleClass('is-revealed', reveal);
    $toggle.attr('aria-label', reveal ? 'Hide door code' : 'Show door code');
    $toggle.find('i').toggleClass('fa-eye', !reveal).toggleClass('fa-eye-slash', reveal);
  });

  $('.js-member-search').on('input', function () {
    var query = this.value.toLowerCase();
    $('.js-member-list tbody tr').each(function () {
      $(this).toggle($(this).text().toLowerCase().indexOf(query) !== -1);
    });
  });
});
