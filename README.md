# Kita Library Flutter

Document Role: Primary project overview  
Scope: Flutter mobile app only  
Status: Primary current document

Frontend mobile Flutter untuk prototipe Sistem Informasi Perpustakaan sesuai `soal.md`.

Repository ini hanya berisi aplikasi Flutter. Backend Golang/Fiber, database, JWT validation, sinkronisasi stok, RabbitMQ, dan perhitungan denda berada di repository backend terpisah yang dikonsumsi oleh aplikasi ini melalui HTTP API.

## Langkah Review Flutter

Untuk mengecek repository Flutter ini, jalankan langkah-langkah berikut:

### 1. Install Dependency Dan Jalankan Test

```bash
flutter pub get
flutter test
```

### 2. Pastikan Backend Sudah Berjalan

Secara default aplikasi akan mengakses service backend berikut:

| Service | URL Default |
|---|---|
| Identity Service | `http://localhost:3000` |
| Book Service | `http://localhost:3001` |
| Transaction Service | `http://localhost:3002` |

### 3. Jalankan Aplikasi Flutter

```bash
flutter run
```

### 4. Jika Menggunakan Android Fisik, Lakukan Port Forwarding

Opsi paling praktis:

```bash
./run_android.sh
```

Atau manual:

```bash
adb reverse tcp:3000 tcp:3000
adb reverse tcp:3001 tcp:3001
adb reverse tcp:3002 tcp:3002
```

### 5. Navigasi Reviewer Flutter

- `README.md` - Ringkasan arsitektur Flutter, cara menjalankan, mapping ke `soal.md`, dan penerapan SOLID.
- `lib/` - Implementasi aplikasi dengan Clean Architecture praktis per feature.
- `test/` - Unit test, bloc test, widget test, dan flow test.
- `run_android.sh` - Helper script untuk `adb reverse` saat menjalankan di Android fisik.

> [!IMPORTANT]
> **Asynchronous Transaction Flow**:
> - Request borrow dan return mengikuti kontrak backend yang dapat mengembalikan status awal `PENDING` atau `RETURN_PENDING`.
> - Aplikasi mobile akan melakukan polling ke endpoint detail transaksi sampai status final diterima atau timeout tercapai.
> - Retry network menggunakan `idempotency_key` yang sama agar tidak membuat transaksi ganda.

---

## Kesesuaian Dengan Soal

Bagian ini merangkum kebutuhan Flutter dari `soal.md` dan implementasinya di repository ini.

### Teknologi Wajib

| Kebutuhan | Status | Implementasi |
|---|---|---|
| Mobile Flutter | ✅ | Aplikasi dibangun dengan Flutter dan Material 3 |
| State Management bebas | ✅ | Menggunakan `flutter_bloc` |
| SOLID Principle | ✅ | Repository abstraction, dependency injection, dan pemisahan tanggung jawab per layer |
| Clean Architecture | ✅ | Feature dipisah menjadi `data`, `domain`, dan `presentation` |

### Fitur Mobile

| Fitur dari soal | Implementasi | Status |
|---|---|---|
| Authentication | Halaman splash, login, register, logout, dan penyimpanan token | ✅ |
| Katalog Buku | List buku, search, filter kategori, dan tampilan stok | ✅ |
| Peminjaman | Borrow dari detail buku, validasi stok habis, dan feedback status async | ✅ |
| Pengembalian | Daftar pinjaman aktif dan aksi return | ✅ |
| History | Daftar riwayat transaksi beserta badge status | ✅ |

### Requirement Backend Yang Dikonsumsi Flutter

| Requirement dari soal | Posisi di repo Flutter |
|---|---|
| JWT valid pada Transaction Service | Flutter mengirim bearer token dan menangani session/token storage; validasi final ada di backend |
| User tidak boleh meminjam buku dengan stok 0 | UI memblokir CTA saat stok kosong, validasi final tetap ada di backend |
| Stok berkurang saat buku dipinjam | Flutter hanya menampilkan hasil dari API backend |
| RabbitMQ untuk sinkronisasi async | Tidak diimplementasikan di repo ini; hanya dikonsumsi lewat hasil status transaksi |
| Penghitungan denda | Nilai dan status denda berasal dari backend Transaction Service |

---

## Catatan Implementasi

Bagian ini merangkum beberapa keputusan implementasi yang dipakai di aplikasi Flutter ini.

- **Token persistence**: access token dan refresh token disimpan melalui `flutter_secure_storage` agar session tetap tersedia saat app dibuka ulang.
- **Auth gate di splash screen**: aplikasi mengecek session saat startup sebelum menentukan user diarahkan ke login atau dashboard.
- **Idempotency key di client**: aksi borrow dan return membuat UUID `idempotency_key` agar retry request tetap aman.
- **Async polling untuk status transaksi**: saat backend mengembalikan status non-final, Cubit akan melakukan polling detail transaksi setiap 3 detik sampai final state atau timeout 60 detik.
- **Cross-screen refresh**: perubahan borrow/return memicu refresh katalog, pinjaman aktif, history, dan profil melalui `DashboardRefreshNotifier`.
- **Repository abstraction**: layer presentation hanya bergantung pada interface repository agar mudah di-test dan tidak terikat ke detail HTTP.
- **HTTP interceptor untuk auth**: `Dio` interceptor menambahkan bearer token ke request yang membutuhkan autentikasi.
- **Fallback cover buku**: jika image cover gagal dimuat, aplikasi menampilkan fallback deterministik berbasis inisial judul.
- **Error handling yang konsisten**: error HTTP dan parsing dibungkus ke model exception aplikasi agar UI bisa menampilkan state gagal secara seragam.

---

## Arsitektur Singkat

Aplikasi Flutter dipisah berdasarkan layer dan feature:

```text
Flutter App
  Splash/Login/Register
  Catalog/Book Detail
  Active Loans/History/Profile
          |
          v
   BLoC / Cubit Layer
          |
          v
 Repository Abstraction
          |
          v
 Remote Data Source (Dio)
          |
          v
 Identity Service / Book Service / Transaction Service
```

Komunikasi aplikasi mobile:

| Dari | Ke | Mekanisme | Keterangan |
|---|---|---|---|
| Splash/Auth UI | Identity Service | HTTP | Register, login, refresh session, profil user |
| Catalog UI | Book Service | HTTP | List buku, detail buku, stok |
| Borrow/Return UI | Transaction Service | HTTP + JWT | Borrow, return, active loan, history |
| Auth Interceptor | Secure Storage | Local storage | Membaca token untuk request terproteksi |

---

## Tech Stack

| Komponen | Teknologi |
|---|---|
| Framework Mobile | Flutter |
| UI | Material 3 |
| State Management | `flutter_bloc` |
| Routing | `go_router` |
| HTTP Client | `dio` |
| Secure Storage | `flutter_secure_storage` |
| Image Caching | `cached_network_image` |
| Dependency Support | `provider` |
| Idempotency Key | `uuid` |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |

---

## Cara Menjalankan

### Prasyarat

- Flutter SDK
- Android Studio atau VS Code
- Emulator Android/iOS atau device fisik
- Backend service yang sudah berjalan di port `3000`, `3001`, dan `3002`

### Opsi 1: Jalankan Dengan Konfigurasi Default

Cara ini dipakai jika backend tersedia di `localhost`.

```bash
flutter pub get
flutter run
```

### Opsi 2: Android Fisik Dengan `adb reverse`

Jika menjalankan pada device Android fisik, `localhost` di dalam device akan mengarah ke device itu sendiri. Jalankan:

```bash
./run_android.sh
flutter run
```

Alternatif manual:

```bash
adb reverse tcp:3000 tcp:3000
adb reverse tcp:3001 tcp:3001
adb reverse tcp:3002 tcp:3002
flutter run
```

### Opsi 3: Override Host Dan Port Backend

Jika backend diakses lewat IP lain, gunakan `--dart-define`:

```bash
flutter run --dart-define=API_HOST=192.168.1.100 \
  --dart-define=IDENTITY_PORT=3000 \
  --dart-define=BOOK_PORT=3001 \
  --dart-define=TRANSACTION_PORT=3002
```

---

## Konfigurasi Environment

Konfigurasi backend untuk aplikasi ini dibaca saat build melalui `--dart-define`.

| Variable | Keterangan | Default |
|---|---|---|
| `API_HOST` | Host backend utama | `localhost` |
| `IDENTITY_PORT` | Port Identity Service | `3000` |
| `BOOK_PORT` | Port Book Service | `3001` |
| `TRANSACTION_PORT` | Port Transaction Service | `3002` |

Semua konfigurasi ini dibaca melalui `lib/core/network/backend_environment.dart`.

---

## Demo Flow Mobile

Contoh alur review dari sisi aplikasi Flutter:

### 1. Register User Baru

- Buka halaman register.
- Isi nama, email, dan password.
- Submit form dan pastikan user berhasil masuk ke alur login/session.

### 2. Login

- Login menggunakan akun yang valid.
- Pastikan aplikasi menyimpan token dan masuk ke dashboard.

### 3. Lihat Katalog Buku

- Pastikan daftar buku tampil.
- Coba search dan filter kategori.
- Periksa stok tersedia pada card atau detail buku.

### 4. Pinjam Buku

- Buka detail buku dengan stok tersedia.
- Tekan tombol pinjam.
- Jika backend mengembalikan `PENDING`, tunggu sampai UI menerima status final.

### 5. Lihat Buku Yang Sedang Dipinjam

- Masuk ke halaman pinjaman aktif.
- Pastikan transaksi borrow yang berhasil muncul di daftar.

### 6. Kembalikan Buku

- Tekan aksi return pada pinjaman aktif.
- Jika backend mengembalikan `RETURN_PENDING`, tunggu sampai status final diterima.

### 7. Lihat History

- Buka halaman history.
- Pastikan status seperti `PENDING`, `ACTIVE`, `RETURNED`, atau `CANCELLED` dirender dengan benar.

---

## Penerapan SOLID

### Single Responsibility Principle

Setiap bagian kode punya tanggung jawab yang jelas:

- `presentation` menangani state UI, interaksi user, dan rendering halaman.
- `domain` menyimpan model inti dan kontrak repository.
- `data` menangani DTO, parsing response, remote data source, dan implementasi repository.
- `bootstrap` merakit dependency aplikasi.

### Open/Closed Principle

Kode dibuat mudah diperluas tanpa mengubah banyak logic lama:

- Feature baru dapat menambah repository implementation atau BLoC baru tanpa mengubah layer lain secara besar.
- Widget umum seperti button, text field, error state, dan status badge dipisah agar bisa dipakai ulang.
- Routing dan theme dipusatkan agar penambahan halaman tetap modular.

### Liskov Substitution Principle

Layer presentation bergantung pada abstraction repository, sehingga implementasi asli dapat diganti oleh mock/fake di test tanpa mengubah behavior yang diharapkan.

### Interface Segregation Principle

Interface dipisah per feature seperti auth, books, transactions, dan profile. Masing-masing BLoC atau Cubit hanya mengenal dependency yang memang dibutuhkan.

### Dependency Inversion Principle

Layer tingkat tinggi tidak bergantung langsung pada `Dio`, secure storage, atau detail API. Semua detail dihubungkan melalui constructor injection dari `AppBootstrap`.

---

## Struktur Folder

```text
lib/
  app/
    app.dart                 entrypoint widget aplikasi
    router/                  routing dan shell navigasi
    theme/                   warna, spacing, dan theme Material
  bootstrap/
    app_bootstrap.dart       perakitan dependency
  core/
    auth/                    auth state notifier
    constants/               konstanta aplikasi
    error/                   model exception aplikasi
    network/                 api client, interceptor, environment
    storage/                 secure storage service
    utils/                   polling dan refresh notifier
    widgets/                 widget reusable
  features/
    auth/                    login, register, splash, auth bloc
    books/                   katalog, detail buku, borrow
    transactions/            active loans, return, history
    profile/                 profil user dan logout
test/
  unit/                      unit test repository, dto, cubit, interceptor
  bloc/                      bloc test per feature
  widget/                    widget test halaman dan komponen
  flow/                      flow test auth dan transaksi
run_android.sh               helper adb reverse untuk Android fisik
```

---

## Testing Dan Kualitas Kode

Menjalankan semua test:

```bash
flutter test
```

Area yang ditest mencakup:

- DTO parsing untuk auth, buku, transaksi, dan profil.
- `AuthBloc`, `CatalogBloc`, `BookDetailBloc`, `ActiveLoansBloc`, `HistoryBloc`, dan `ProfileBloc`.
- `BorrowCubit` dan `ReturnCubit`, termasuk polling status transaksi.
- Widget katalog, detail buku, dan history card.
- Auth flow dan transaction flow.
- Auth interceptor dan remote data source tertentu.

Jika ingin menjalankan analisis statis:

```bash
flutter analyze
```

---

## Catatan Integrasi Backend

Aplikasi Flutter ini disiapkan untuk menggunakan backend dari repository terpisah.

Endpoint utama untuk mobile:

| Fitur mobile dari soal | Endpoint backend |
|---|---|
| Login | `POST /api/v1/auth/token` |
| Register | `POST /api/v1/auth/register` |
| Profil user | `GET /api/v1/users/me` |
| Katalog buku | `GET /api/v1/books` |
| Detail buku | `GET /api/v1/books/:id` |
| Peminjaman | `POST /api/v1/transactions/borrow` |
| Pengembalian | `POST /api/v1/transactions/:id/return` |
| Pinjaman aktif | `GET /api/v1/transactions/active` |
| History transaksi | `GET /api/v1/transactions/history` |
| Detail transaksi | `GET /api/v1/transactions/:id` |

Status code penting yang ditangani aplikasi mobile:

| Status | Arti |
|---|---|
| `400` | Validasi input gagal |
| `401` | Token tidak valid atau session habis |
| `404` | Buku atau transaksi tidak ditemukan |
| `409` | Konflik aturan bisnis, misalnya stok habis atau limit pinjam tercapai |
| `500` | Gangguan server atau response tidak sesuai ekspektasi |

---

## Batasan

- Repository ini hanya mencakup aplikasi Flutter, bukan backend, database, RabbitMQ, atau Docker Compose.
- Validasi final JWT, limit pinjam, stok, sinkronisasi antar service, dan denda tetap ditentukan oleh backend.
- Aplikasi mengasumsikan kontrak API backend tersedia dan konsisten dengan response DTO yang dipakai di layer `data`.
- UI-level pagination belum diimplementasikan karena tidak menjadi kebutuhan utama mobile pada `soal.md`.

---

## Troubleshooting

### Aplikasi Tidak Bisa Login Atau Memuat Data

Periksa hal berikut:

1. Backend sudah berjalan di port yang benar.
2. Jika memakai Android fisik, `adb reverse` sudah dijalankan.
3. Jika memakai IP lokal, pastikan `--dart-define=API_HOST=...` sesuai.

### Android Fisik Tidak Bisa Mengakses `localhost`

Jalankan:

```bash
adb reverse tcp:3000 tcp:3000
adb reverse tcp:3001 tcp:3001
adb reverse tcp:3002 tcp:3002
```

Atau gunakan helper:

```bash
./run_android.sh
```

### Borrow Atau Return Terlihat Lama Selesai

Hal ini bisa terjadi jika backend mengembalikan status async awal seperti `PENDING` atau `RETURN_PENDING`.

Yang dapat dicek:

1. Pastikan endpoint detail transaksi backend bisa diakses.
2. Pastikan backend worker async sedang berjalan normal.
3. Periksa apakah status transaksi benar-benar belum final dari backend.

### Token Terlihat Hilang Setelah Restart App

Periksa apakah `flutter_secure_storage` dapat berjalan normal di device/emulator yang digunakan dan tidak ada proses uninstall/clear app data sebelum pengujian.
