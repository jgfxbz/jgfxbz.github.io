/* 站点访问统计：调用不蒜子（busuanzi）公共 API，免注册、免后端。
 * 服务官网：https://busuanzi.cc   API：https://cdn.busuanzi.cc/api.php
 * 页面无需改动，沿用原有占位元素 id：
 *   busuanzi_value_site_pv（本站总访问量）、busuanzi_value_site_uv（本站访客数）
 */
(function () {
  function fill(id, val) {
    var el = document.getElementById(id);
    if (el) el.textContent = val;
  }

  // 与不蒜子官方脚本同款请求体；Content-Type 用 text/plain 避免触发 CORS 预检
  fetch("https://cdn.busuanzi.cc/api.php", {
    method: "POST",
    headers: { "Content-Type": "text/plain;charset=UTF-8" },
    body: JSON.stringify({ url: location.href, referrer: document.referrer || "" }),
    cache: "no-store"
  })
    .then(function (r) { return r.ok ? r.json() : null; })
    .then(function (d) {
      if (!d) throw new Error("no data");
      var pv = d.busuanzi_site_pv;
      var uv = d.busuanzi_site_uv;
      fill("busuanzi_value_site_pv", pv != null ? pv : "-");
      fill("busuanzi_value_site_uv", uv != null ? uv : "-");
    })
    .catch(function () {
      // 统计服务不可用时不影响页面，占位显示为 -
      fill("busuanzi_value_site_pv", "-");
      fill("busuanzi_value_site_uv", "-");
    });
})();
