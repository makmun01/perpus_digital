const REPO_OWNER = 'makmun01';
const REPO_NAME = 'perpus_digital';
const FALLBACK_APK_URL = `https://github.com/${REPO_OWNER}/${REPO_NAME}/releases/latest/download/Perpustakaan-Digital.apk`;

const BOOKS = [
  {
    id: 'book-001',
    title: 'Clean Code: Panduan Praktis',
    author: 'Robert C. Martin',
    category: 'Teknologi & Komputer',
    fee: 5000,
    available: 4,
    isEbook: true,
    cover: 'https://images.unsplash.com/photo-1532012164546-f432f2e3777a?auto=format&fit=crop&w=400&q=80',
    desc: 'Buku legendaris yang membedah seni menulis kode yang rapi, mudah dipelihara, dan dapat diuji.'
  },
  {
    id: 'book-002',
    title: 'Atomic Habits',
    author: 'James Clear',
    category: 'Pengembangan Diri',
    fee: 4000,
    available: 3,
    isEbook: true,
    cover: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=400&q=80',
    desc: 'Cara terbukti untuk membangun kebiasaan baik dan menghilangkan kebiasaan buruk secara bertahap.'
  },
  {
    id: 'book-003',
    title: 'Sapiens: Riwayat Umat Manusia',
    author: 'Yuval Noah Harari',
    category: 'Sejarah & Budaya',
    fee: 6000,
    available: 0,
    isEbook: false,
    cover: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&w=400&q=80',
    desc: 'Penjelajahan komprehensif mengenai evolusi kognitif, pertanian, dan sains umat manusia.'
  },
  {
    id: 'book-004',
    title: 'Designing Data-Intensive Apps',
    author: 'Martin Kleppmann',
    category: 'Teknologi & Komputer',
    fee: 7500,
    available: 2,
    isEbook: true,
    cover: 'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?auto=format&fit=crop&w=400&q=80',
    desc: 'Panduan mendalam mengenai arsitektur sistem terdistribusi dan penyimpanan data terukur.'
  },
  {
    id: 'book-005',
    title: 'The Psychology of Money',
    author: 'Morgan Housel',
    category: 'Bisnis & Keuangan',
    fee: 5000,
    available: 2,
    isEbook: true,
    cover: 'https://images.unsplash.com/photo-1592496431122-2349e0fbc666?auto=format&fit=crop&w=400&q=80',
    desc: 'Pelajaran abadi mengenai kekayaan, keserakahan, dan kebahagiaan dalam keputusan finansial.'
  },
  {
    id: 'book-006',
    title: 'Laskar Pelangi',
    author: 'Andrea Hirata',
    category: 'Sastra & Fiksi',
    fee: 3500,
    available: 5,
    isEbook: true,
    cover: 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?auto=format&fit=crop&w=400&q=80',
    desc: 'Kisah inspiratif sepuluh anak laskar pelangi di Belitung dalam memperjuangkan pendidikan.'
  },
  {
    id: 'book-007',
    title: 'Cosmos: Alam Semesta',
    author: 'Carl Sagan',
    category: 'Sains & Matematika',
    fee: 5000,
    available: 2,
    isEbook: false,
    cover: 'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=400&q=80',
    desc: 'Karya sains populer menelusuri 15 miliar tahun evolusi kosmik dan peradaban manusia.'
  }
];

let activeCategory = 'Semua';
let onlyAvailable = false;
let searchQuery = '';
let latestApkUrl = FALLBACK_APK_URL;

// Set Indonesian formatted date
const todayEl = document.getElementById('todayDate');
if (todayEl) {
  todayEl.textContent = new Intl.DateTimeFormat('id-ID', {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    year: 'numeric'
  }).format(new Date());
}

function renderBooks() {
  const grid = document.getElementById('booksGrid');
  if (!grid) return;

  const filtered = BOOKS.filter((b) => {
    const matchCat = activeCategory === 'Semua' || b.category === activeCategory;
    const matchAvail = !onlyAvailable || b.available > 0;
    const q = searchQuery.trim().toLowerCase();
    const matchQuery = !q || b.title.toLowerCase().includes(q) || b.author.toLowerCase().includes(q);
    return matchCat && matchAvail && matchQuery;
  });

  grid.innerHTML = filtered
    .map(
      (b) => `
    <article class="book-card" data-id="${b.id}">
      <div class="book-card-top">
        <img class="book-cover" src="${b.cover}" alt="${b.title}" loading="lazy" />
        <span class="book-badge-left" title="${b.isEbook ? 'Tersedia E-Book' : 'Buku Fisik'}">${b.isEbook ? '📖' : '📚'}</span>
        <button class="book-add-btn" type="button" aria-label="Detail ${b.title}">+</button>
      </div>
      <div class="book-title">${b.title}</div>
      ${
        b.available > 0
          ? `<div class="book-fee">Rp ${b.fee.toLocaleString('id-ID')}</div>`
          : `<div class="book-stock-out">Stok Habis</div>`
      }
    </article>`
    )
    .join('');

  grid.querySelectorAll('.book-card').forEach((card) => {
    card.addEventListener('click', () => {
      const book = BOOKS.find((item) => item.id === card.dataset.id);
      if (book) openBookModal(book);
    });
  });
}

function openBookModal(book) {
  const modal = document.getElementById('bookModal');
  document.getElementById('modalCategory').textContent = book.category;
  document.getElementById('modalTitle').textContent = book.title;
  document.getElementById('modalAuthor').textContent = `Oleh ${book.author}`;
  document.getElementById('modalDesc').textContent = book.desc;
  document.getElementById('modalFee').textContent = `Rp ${book.fee.toLocaleString('id-ID')}`;
  document.getElementById('modalStock').textContent =
    book.available > 0 ? `Tersedia: ${book.available} eks` : 'Stok Habis';
  document.getElementById('modalDownloadBtn').href = latestApkUrl;
  modal.hidden = false;
}

document.getElementById('closeModalBtn')?.addEventListener('click', () => {
  document.getElementById('bookModal').hidden = true;
});

document.getElementById('bookModal')?.addEventListener('click', (e) => {
  if (e.target.id === 'bookModal') e.target.hidden = true;
});

// Search & Category Chips
document.getElementById('searchInput')?.addEventListener('input', (e) => {
  searchQuery = e.target.value;
  renderBooks();
});

document.querySelectorAll('#categoryChips .chip[data-category]').forEach((btn) => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('#categoryChips .chip[data-category]').forEach((c) => c.classList.remove('active'));
    btn.classList.add('active');
    activeCategory = btn.dataset.category;
    renderBooks();
  });
});

document.getElementById('filterAvailableBtn')?.addEventListener('click', (e) => {
  onlyAvailable = !onlyAvailable;
  e.currentTarget.classList.toggle('active', onlyAvailable);
  renderBooks();
});

// Bottom Navigation Tabs
function switchTab(tabName) {
  document.querySelectorAll('.tab-panel').forEach((p) => p.classList.remove('active'));
  document.querySelectorAll('.nav-item').forEach((n) => n.classList.remove('active'));
  document.getElementById(`tab-${tabName}`)?.classList.add('active');
  document.querySelector(`.nav-item[data-tab="${tabName}"]`)?.classList.add('active');
}

document.querySelectorAll('.nav-item').forEach((btn) => {
  btn.addEventListener('click', () => switchTab(btn.dataset.tab));
});

document.getElementById('openInfoBtn')?.addEventListener('click', () => switchTab('profil'));

document.getElementById('closeBannerBtn')?.addEventListener('click', () => {
  document.getElementById('installBanner')?.classList.add('hidden');
});

// Sync APK version, size & direct download link from GitHub Releases API
async function loadLatestRelease() {
  try {
    const res = await fetch(`https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/releases/latest`, {
      headers: { Accept: 'application/vnd.github+json' }
    });
    if (!res.ok) return;
    const release = await res.json();
    const assets = Array.isArray(release.assets) ? release.assets : [];
    const apk = assets.find((a) => a.name && a.name.toLowerCase().endsWith('.apk'));
    const version = release.tag_name || 'v1.0.0';
    const sizeText = apk && apk.size ? `${(apk.size / (1024 * 1024)).toFixed(1)} MB` : '51.6 MB';

    if (apk?.browser_download_url) {
      latestApkUrl = apk.browser_download_url;
    }

    ['heroDownloadBtn', 'profileDownloadBtn', 'loanInstallBtn', 'modalDownloadBtn'].forEach((id) => {
      const el = document.getElementById(id);
      if (el) el.href = latestApkUrl;
    });

    const vEl = document.getElementById('apkVersion');
    const sEl = document.getElementById('apkSize');
    const bEl = document.getElementById('bannerSize');
    if (vEl) vEl.textContent = version;
    if (sEl) sEl.textContent = sizeText;
    if (bEl) bEl.textContent = sizeText;
  } catch (_) {}
}

renderBooks();
loadLatestRelease();
