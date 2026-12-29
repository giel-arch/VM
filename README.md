# VM

GitHub Codespace yang diubah menjadi desktop Linux Ubuntu harian: **KDE Plasma** + aplikasi sehari-hari + remote control server **TigerVNC** dan **noVNC** (UI web), sehingga bisa dipakai dan diakses dari browser HP/Termux.

## Isi repo

- `.devcontainer/Dockerfile` — Ubuntu + KDE Plasma (X11) + aplikasi harian + Firefox + TigerVNC + noVNC.
- `.devcontainer/devcontainer.json` — konfigurasi Codespaces, auto-forward port 6080, dan menjalankan desktop otomatis saat codespace start.
- `.devcontainer/scripts/init-desktop.sh` — konfigurasi awal KDE (tanpa compositing, tanpa lock screen, browser default).
- `.devcontainer/scripts/start-desktop.sh` — start/stop/restart/status/logs remote desktop.

## Aplikasi yang terpasang

- **Desktop:** KDE Plasma 6 (sesi X11), Dolphin, Konsole, Kate, Ark, Gwenview, Okular, KCalc, Spectacle, System Settings, Breeze icon theme, font Noto.
- **Internet:** Firefox (paket `.deb` resmi dari repo Mozilla).
- **Office:** LibreOffice Writer, Calc, Impress (+ integrasi KDE).
- **Media:** VLC + plugin ekstra.
- **Utilitas:** htop, tree, zip/unzip, 7z, xclip, scrot, xdotool.
- **Remote:** TigerVNC (`Xtigervnc`, hanya mendengarkan di `127.0.0.1:5901`) + noVNC/websockify (`0.0.0.0:6080`).

## Membuat codespace

Prasyarat: GitHub CLI sudah login dan punya scope `codespace` (sekali saja):

```bash
gh auth refresh -h github.com -s codespace
```

Buat codespace:

```bash
gh codespace create -R giel-arch/VM -b main -m basicLinux32gb
```

Build pertama lebih lama (sekitar 5–15 menit) karena memasang KDE dan aplikasi desktop. Setelah selesai, lihat nama codespace:

```bash
gh cs list
```

## Mengakses UI desktop

Port `6080` otomatis diteruskan oleh Codespaces. Pilih salah satu cara berikut.

### Opsi A — tunnel lokal via `gh` (paling aman)

Di Termux/terminal lokal:

```bash
gh cs ports forward 6080:6080 -c NAMA_CODESPACE
```

Biarkan terminal tersebut tetap terbuka, lalu buka di browser:

```text
http://localhost:6080/vnc.html?autoconnect=1&resize=scale
```

Atau dari Termux:

```bash
termux-open-url 'http://localhost:6080/vnc.html?autoconnect=1&resize=scale'
```

### Opsi B — URL private Codespaces

```bash
gh cs ports -c NAMA_CODESPACE
```

Buka URL port 6080 yang muncul (biasanya `https://NAMA_CODESPACE-6080.app.github.dev`) di browser yang sudah login GitHub, lalu tambahkan `/vnc.html?autoconnect=1&resize=scale` di belakangnya. Karena visibility port-nya private, aksesnya memerlukan login GitHub.

> **Keamanan:** jangan ubah visibility port `6080` menjadi `public` kecuali Anda paham risikonya. Desktop VNC ini tanpa password dan mengandalkan autentikasi serta port private Codespaces.
>
> Untuk aplikasi VNC client biasa: jalankan `gh cs ports forward 5901:5901 -c NAMA_CODESPACE`, lalu sambungkan ke `localhost:5901` tanpa password.

## Perintah penting

| Tugas | Perintah |
| --- | --- |
| Cek status desktop | `gh cs ssh -c NAMA -- 'start-desktop.sh status'` |
| Restart desktop | `gh cs ssh -c NAMA -- 'start-desktop.sh restart'` |
| Stop desktop | `gh cs ssh -c NAMA -- 'start-desktop.sh stop'` |
| Lihat log desktop | `gh cs ssh -c NAMA -- 'start-desktop.sh logs'` |
| Ganti resolusi (contoh 1920x1080) | `gh cs ssh -c NAMA -- 'DESKTOP_GEOMETRY=1920x1080 start-desktop.sh restart'` |
| Hentikan codespace (hemat kuota) | `gh cs stop -c NAMA` |
| Hapus codespace | `gh cs delete -c NAMA` |
| Rebuild setelah edit Dockerfile | `gh cs rebuild -c NAMA` |

Desktop dijalankan otomatis oleh `postStartCommand` setiap kali codespace dinyalakan. Jika KDE belum siap, tunggu 10–30 detik lalu muat ulang halaman noVNC.

## Catatan

- Tidak ada audio dan tidak ada akselerasi GPU (software rendering), jadi aplikasi berat seperti video HD atau LibreOffice besar mungkin terasa kurang mulus di mesin 2 core.
- Jika butuh lebih kencang, ubah mesin ke `standardLinux32gb` (4 core, 16 GB RAM) lewat `gh cs edit -c NAMA -m standardLinux32gb` (memakai kuota 2x lebih cepat).
- Codespace Free memiliki kuota 120 core-hours dan 15 GB storage per bulan. Mesin 2 core berarti sekitar 60 jam running per bulan.
- Untuk menambah aplikasi lain, tambahkan nama paketnya di `.devcontainer/Dockerfile`, push ke GitHub, lalu tarik perubahan di dalam codespace dan rebuild:
  ```bash
  gh cs ssh -c NAMA -- 'cd /workspaces/VM && git pull'
  gh cs rebuild -c NAMA
  ```
- Repo ini memakai sesi X11 KDE Plasma (bukan Wayland) karena dijalankan di dalam container tanpa systemd.
