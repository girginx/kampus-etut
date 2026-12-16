// data-confirm taşıyan formlar gönderilmeden önce onay ister (silme işlemleri için).
document.addEventListener("submit", function (e) {
  var mesaj = e.target.getAttribute("data-confirm");
  if (mesaj && !window.confirm(mesaj)) e.preventDefault();
});
