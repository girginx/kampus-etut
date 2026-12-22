document.addEventListener("submit", function (e) {
  var mesaj = e.target.getAttribute("data-confirm");
  if (mesaj && !window.confirm(mesaj)) e.preventDefault();
});
