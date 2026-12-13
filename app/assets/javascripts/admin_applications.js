$(document).ready(function () {
  function showAlert(message, alertClass) {
    var $alert = $("<div class='container'><div role='alert'></div></div>");
    $alert.children().attr("class", "alert " + alertClass).text(message);
    $("#main").prepend($alert);
  }

  // Accept/Reject on the admin applications page run via Ajax so the
  // page does not need to refresh. Responses are JSON (see
  // AdminController#approve/#reject); if a script response comes back
  // instead, application_transition.js.erb has already updated the DOM.
  $(document).on("ajax:send", ".js-admin-application-form", function () {
    $(this).find("input[type='submit']").prop("disabled", true);
  });

  $(document).on("ajax:success", ".js-admin-application-form", function (e, data) {
    if (!data || typeof data !== "object") {
      return;
    }
    $(this).closest("tr").remove();
    if (data.message) {
      showAlert(data.message, "alert-info");
    }
  });

  $(document).on("ajax:error", ".js-admin-application-form", function (e, xhr) {
    $(this).find("input[type='submit']").prop("disabled", false);
    var message = "Whoops! Something went wrong processing that application.";
    if (xhr.responseJSON && xhr.responseJSON.errors) {
      message = "Whoops! " + xhr.responseJSON.errors.join(", ");
    } else if (xhr.responseJSON && xhr.responseJSON.message) {
      message = xhr.responseJSON.message;
    }
    showAlert(message, "alert-warning");
  });
});
