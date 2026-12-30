# Obrolin

Aplikasi chat untuk portofolio. Clean-room: meniru pola UI/UX umum, tanpa aset
atau nama resmi aplikasi lain.

Status: **Tahap 1 (struktur & model)**. Semua layar masih placeholder.

## Menjalankan

Butuh Flutter 3.50 atau lebih baru. Folder `android/` belum ada, jadi buat dulu
(berkas yang sudah ada tidak ditimpa):

```bash
flutter create . --platforms=android --project-name obrolin --org com.example
flutter pub get      # sekaligus generate l10n
flutter analyze
flutter test
flutter run
```

Build debug terbuka di daftar layar. Ikon serangga di halaman utama membawamu
kembali ke sana. Firebase belum diinisialisasi, jadi belum perlu
`google-services.json`.

## Struktur

```
lib/
  app/        app, router, theme, l10n, dev (daftar route)
  core/       firestore_refs, constants, extensions, utils
  data/       models, repositories (kontrak; implementasi menyusul)
  features/   auth, chats, chat_room, status, calls, contacts, settings, profile
  shared/     widgets
```

## Keputusan desain yang berbeda dari spek awal

| Keputusan | Alasan |
|---|---|
| `lastSeen`, `isOnline` pindah ke `presence/{uid}` | Rules tidak bisa menyembunyikan field tertentu dalam satu dokumen |
| Presence lewat Realtime Database + Cloud Function | `onDisconnect` hanya ada di Realtime Database |
| `fcmTokens` dihapus dari `users` | Dokumen user bisa dibaca orang lain; token ada di `devices/{uid}/tokens` |
| Koleksi baru `phoneIndex/{phone}` | Cari kontak lewat nomor tanpa membuka daftar semua user |
| Subkoleksi `chats/{id}/typing` | Dibutuhkan indikator mengetik |
| `chats.clearedAt` | "Hapus chat" per user |
| `privacy.status` | Dibutuhkan pengaturan privasi status |
| `mediaMeta.waveform`, `lat`, `lng` | Voice note dan pesan lokasi |
| `calls.participantIds` | Riwayat panggilan cukup satu query |
| `material_ui` | `package:flutter/material.dart` deprecated sejak 3.50 |

## Keterbatasan

- Privasi foto dan about hanya ditegakkan di client.
- Panggilan hanya UI dan state, tanpa audio/video (perlu WebRTC).
- Pencarian pesan difilter di client (Firestore tanpa full-text search).
- Tahap 4 butuh plan Blaze: Cloud Storage, SMS asli, dan Cloud Functions
  (push FCM + presence). Nomor uji Firebase tidak mengirim SMS.
