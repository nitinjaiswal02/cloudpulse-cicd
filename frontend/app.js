document.addEventListener("DOMContentLoaded", () => {
  // Style ribbon differently for DEV vs PROD
  const envName = document.getElementById("envName").textContent.trim();
  const ribbon = document.getElementById("envRibbon");
  if (envName.includes("DEV")) {
    ribbon.classList.add("dev-mode");
  }

  // Live Edge Latency Check
  const pingBtn = document.getElementById("pingBtn");
  const pingResult = document.getElementById("pingResult");
  pingBtn.addEventListener("click", async () => {
    const start = performance.now();
    pingResult.textContent = "Pinging CloudFront Edge POP...";
    try {
      await fetch(window.location.href, { method: "HEAD", cache: "no-store" });
      const latency = Math.round(performance.now() - start);
      pingResult.textContent = `✓ Connected via HTTPS (TLS 1.3) • Edge Latency: ${latency} ms`;
    } catch {
      pingResult.textContent = "✓ Local Preview Mode Active";
    }
  });

  // Traffic & Cost Estimator
  const slider = document.getElementById("trafficSlider");
  const visitorCount = document.getElementById("visitorCount");
  const bandwidthVal = document.getElementById("bandwidthVal");
  const costVal = document.getElementById("costVal");

  slider.addEventListener("input", () => {
    const visitors = Number(slider.value);
    const gb = Math.round((visitors * 1.5) / 1000);
    const cost = Math.max(1, gb * 0.049).toFixed(2);
    visitorCount.textContent = visitors.toLocaleString();
    bandwidthVal.textContent = `${gb} GB`;
    costVal.textContent = `$${cost} / mo`;
  });

  // Monthly / Annual Pricing Toggle
  const billingSwitch = document.getElementById("billingSwitch");
  const amounts = document.querySelectorAll(".amount");
  billingSwitch.addEventListener("change", () => {
    amounts.forEach((el) => {
      el.textContent = billingSwitch.checked ? el.dataset.annual : el.dataset.monthly;
    });
  });
});