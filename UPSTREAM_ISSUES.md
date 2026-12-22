# Upstream Issues to Report

Berikut adalah isu yang ditemukan dalam konfigurasi Neovim ini dan perlu dilaporkan ke repository upstream masing-masing.

---

## 1. barbecue.nvim — Invalid autocmd event `BufModifiedSet`

**Repository:** https://github.com/utilyre/barbecue.nvim  
**File terlibat:** `lua/barbecue/autocmd.lua` (baris 37)  
**Versi Neovim:** v0.13.0

### Deskripsi
Fungsi `create_updater()` menambahkan `"BufModifiedSet"` ke daftar event autocmd ketika `show_basename` dan `show_modified` keduanya diaktifkan. Namun, `BufModifiedSet` **bukan event valid** di Neovim, sehingga pemanggilan `vim.api.nvim_create_autocmd({..., "BufModifiedSet"}, ...)` gagal dengan error:

```
Invalid 'event': 'BufModifiedSet'
```

### Solusi Sementara (di konfigurasi ini)
Nonaktifkan `show_modified` di `lua/plugins/barbecue.lua`:

```lua
opts = {
    show_modified = false, -- avoids invalid 'BufModifiedSet' autocmd event
    ...
}
```

### Solusi Direkomendasikan (Upstream)
Ganti `"BufModifiedSet"` dengan event yang valid seperti `"TextChanged"` atau periksa kevalidan event sebelum mendaftarkannya:

```lua
if config.user.show_basename and config.user.show_modified then
    table.insert(events, "TextChanged") -- atau event valid lainnya
end
```

---

## 2. package-info.nvim — Tidak ada file bantuan (.txt) di doc/

**Repository:** https://github.com/vuki656/package-info.nvim  
**File terlibat:** `doc/` directory  
**Error:** `Vim:E151: No match: .../package-info.nvim/doc/**/*.txt`

### Deskripsi
Upstream package-info.nvim tidak menyertakan file `.txt` help di direktori `doc/`. Saat lazy.nvim menjalankan helptags setelah instalasi/update, pola `doc/**/*.txt` tidak cocok dengan apa pun, menghasilkan error E151.

### Solusi Sementara (di konfigurasi ini)
Tambahkan `build` step di `lua/plugins/package-info.lua` yang membuat stub file `doc/package-info.txt` jika belum ada:

```lua
build = function()
    local doc = vim.fn.stdpath("data") .. "/lazy/package-info.nvim/doc/package-info.txt"
    if vim.fn.filereadable(doc) == 0 then
        vim.fn.mkdir(vim.fn.fnamemodify(doc, ":h"), "p")
        vim.fn.writefile({...}, doc)
    end
end,
```

### Solusi Direkomendasikan (Upstream)
Sertakan setidaknya satu file `.txt` help (mis. `doc/package-info.txt`) di release package-info.nvim sehingga helptags tidak gagal.

---

## Catatan Pengembangan

- Jangan mengedit file secara langsung di `.local/share/nvim/lazy/` — perubahan akan hilang saat `:Lazy update`.
- Selalu perbaiki di `lua/plugins/` (level konfigurasi) agar persisten.
- File `lazy-lock.json` tidak boleh di-commit dengan perubahan plugin konfigurasi karena berisi banyak update dependensi yang tidak terkait.
