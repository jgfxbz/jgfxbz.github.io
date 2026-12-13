/* 自建计数：读取仓库 counter.json 显示访问数（免第三方、免注册） */
(function () {
  function fill(id, val) {
    var el = document.getElementById(id);
    if (el) el.textContent = val;
  }
  var url = "https://jgfxbz.github.io/counter.json?t=" + Date.now();
  fetch(url, { cache: "no-store" })
    .then(function (r) { return r.ok ? r.json() : null; })
    .then(function (d) {
      if (!d) return;
      fill("busuanzi_value_site_pv", d.pv != null ? d.pv : 0);
      fill("busuanzi_value_site_uv", d.uv != null ? d.uv : 0);
    })
    .catch(function () {
      fill("busuanzi_value_site_pv", "-");
      fill("busuanzi_value_site_uv", "-");
    });
})();
