const REPO_OWNER = 'makmun01';
const REPO_NAME = 'perpus_digital';
const FALLBACK_APK_URL = `https://github.com/${REPO_OWNER}/${REPO_NAME}/releases/latest/download/Perpustakaan-Digital.apk`;
const RELEASES_PAGE_URL = `https://github.com/${REPO_OWNER}/${REPO_NAME}/releases`;

// Mobile navbar toggle
const menuToggle = document.getElementById('menuToggle');
const navLinks = document.getElementById('navLinks');

if (menuToggle && navLinks) {
  menuToggle.addEventListener('click', () => {
    navLinks.classList.toggle('open');
  });
  navLinks.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => navLinks.classList.remove('open'));
  });
}

function formatBytesToMB(bytes) {
  if (!bytes || typeof bytes !== 'number') return 'Tersedia di Rilis';
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

async function loadLatestRelease() {
  const statusDot = document.getElementById('apkStatusDot');
  const statusText = document.getElementById('apkStatusText');
  const apkVersion = document.getElementById('apkVersion');
  const apkSize = document.getElementById('apkSize');
  const specVersion = document.getElementById('specVersion');
  const specSize = document.getElementById('specSize');
  const specStatus = document.getElementById('specStatus');
  const heroBtn = document.getElementById('heroDownloadBtn');
  const cardBtn = document.getElementById('cardDownloadBtn');

  try {
    const res = await fetch(
      `https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/releases/latest`,
      { headers: { Accept: 'application/vnd.github+json' } }
    );

    if (!res.ok) {
      throw new Error(`HTTP ${res.status}`);
    }

    const release = await res.json();
    const assets = Array.isArray(release.assets) ? release.assets : [];
    const apkAsset = assets.find((a) => a.name && a.name.toLowerCase().endsWith('.apk'));

    const tagName = release.tag_name || 'v1.0.0';
    if (apkVersion) apkVersion.textContent = tagName;
    if (specVersion) specVersion.textContent = tagName;

    if (apkAsset && apkAsset.browser_download_url) {
      const sizeText = formatBytesToMB(apkAsset.size);
      if (apkSize) apkSize.textContent = sizeText;
      if (specSize) specSize.textContent = sizeText;
      if (statusDot) statusDot.classList.add('ready');
      if (statusText) statusText.textContent = `APK ${tagName} Tersedia & Siap Diunduh`;
      if (specStatus) specStatus.textContent = 'Tersedia (GitHub Release)';
      if (heroBtn) heroBtn.href = apkAsset.browser_download_url;
      if (cardBtn) cardBtn.href = apkAsset.browser_download_url;
    } else {
      if (apkSize) apkSize.textContent = 'Belum tersedia';
      if (specSize) specSize.textContent = 'Belum tersedia';
      if (statusText) statusText.textContent = 'Rilis ditemukan, file APK sedang diproses';
      if (specStatus) specStatus.textContent = 'Menunggu Build APK';
      if (heroBtn) heroBtn.href = release.html_url || RELEASES_PAGE_URL;
      if (cardBtn) cardBtn.href = release.html_url || RELEASES_PAGE_URL;
    }
  } catch (_) {
    // Fallback when no GitHub Release exists yet or offline
    if (apkVersion) apkVersion.textContent = 'v1.0.0';
    if (specVersion) specVersion.textContent = 'v1.0.0';
    if (apkSize) apkSize.textContent = 'Via GitHub Release';
    if (specSize) specSize.textContent = 'Via GitHub Release';
    if (statusText) statusText.textContent = 'Unduh melalui GitHub Releases';
    if (specStatus) specStatus.textContent = 'Menunggu Rilis GitHub Actions';
    if (heroBtn) heroBtn.href = FALLBACK_APK_URL;
    if (cardBtn) cardBtn.href = FALLBACK_APK_URL;
  }
}

loadLatestRelease();
