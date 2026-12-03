const db = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

const form = document.getElementById("form-lapor");
const pesan = document.getElementById("pesan");
const tombol = document.getElementById("kirim");
const JEDA_MS = 60 * 1000; // jeda antar laporan per perangkat

function tampil(teks, jenis) {
  pesan.textContent = teks;
  pesan.className = jenis || "";
}

form.addEventListener("submit", async (e) => {
  e.preventDefault();
  tampil("");

  const data = new FormData(form);
  if (data.get("website")) return; // jebakan spam terisi: abaikan diam-diam

  const tautan = (data.get("tautan") || "").trim();
  const kategori = data.get("kategori");
  const keterangan = (data.get("keterangan") || "").trim();

  if (!kategori) return tampil("Pilih kategori terlebih dahulu.", "err");
  if (keterangan.length < 10) return tampil("Keterangan minimal 10 karakter.", "err");
  if (tautan && !/^https?:\/\//i.test(tautan)) return tampil("Tautan harus diawali http:// atau https://", "err");

  try {
    const terakhir = Number(localStorage.getItem("cf_terakhir") || 0);
    if (Date.now() - terakhir < JEDA_MS) {
      return tampil("Tunggu sebentar sebelum mengirim laporan lagi.", "err");
    }
  } catch (_) {}

  tombol.disabled = true;
  tampil("Mengirim…");

  const { error } = await db.from("laporan").insert({
    tautan: tautan || null,
    kategori,
    keterangan
  });

  tombol.disabled = false;

  if (error) {
    console.error(error);
    return tampil("Laporan gagal dikirim. Periksa koneksi lalu coba lagi.", "err");
  }

  try { localStorage.setItem("cf_terakhir", String(Date.now())); } catch (_) {}
  form.reset();
  tampil("Laporan terkirim. Terima kasih sudah membantu.", "ok");
});
