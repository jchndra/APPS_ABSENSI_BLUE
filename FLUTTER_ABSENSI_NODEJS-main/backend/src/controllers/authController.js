const UserModel = require("../models/userModel");
const bcrypt = require("bcryptjs");

const AuthController = {
  // POST /api/login
  async login(req, res) {
    try {
      const { username, password } = req.body || {};
      if (!username || !password)
        return res
          .status(400)
          .json({ error: "Username dan password diperlukan" });

      const user = await UserModel.getByUsername(username);
      if (!user)
        return res.status(401).json({ error: "Username atau password salah" });

      const match = await bcrypt.compare(password, user.password_hash);
      if (!match)
        return res.status(401).json({ error: "Username atau password salah" });

      return res.json({
        ok: true,
        user: {
          id: user.id,
          username: user.username,
          role: user.role,
          full_name: user.full_name,
          profile_picture: user.profile_picture,
        },
      });
    } catch (err) {
      return res.status(500).json({ error: err.message });
    }
  },

  // PUT /api/profile/update
  async updateProfile(req, res) {
    try {
      // Kita sekarang menerima old_password juga
      const { id, full_name, username, password, old_password } = req.body;

      if (!id) {
        return res.status(400).json({ error: "User ID diperlukan" });
      }

      // Ambil data user saat ini dari database untuk pengecekan
      const currentUser = await UserModel.getById(id);
      if (!currentUser) {
        return res.status(404).json({ error: "User tidak ditemukan" });
      }

      const updateData = {};

      // Update Nama & Username jika ada
      if (full_name !== undefined) updateData.full_name = full_name;
      if (username !== undefined) updateData.username = username;

      // LOGIKA GANTI PASSWORD (DENGAN VALIDASI PASSWORD LAMA)
      if (password && password.trim() !== "") {
        // 1. Cek apakah user mengirim password lama
        if (!old_password) {
          return res
            .status(400)
            .json({ error: "Password lama wajib diisi untuk keamanan" });
        }

        // 2. Cek apakah password lama BENAR
        const isMatch = await bcrypt.compare(
          old_password,
          currentUser.password_hash
        );
        if (!isMatch) {
          return res.status(401).json({ error: "Password lama salah!" });
        }

        // 3. Jika benar, enkripsi password BARU
        const salt = await bcrypt.genSalt(10);
        updateData.password_hash = await bcrypt.hash(password, salt);
      }

      // Jalankan update ke database
      const updatedUser = await UserModel.update(id, updateData);

      // Hapus password hash agar tidak terekspos
      delete updatedUser.password_hash;

      return res.json({
        ok: true,
        message: "Profil berhasil diperbarui",
        user: updatedUser,
      });
    } catch (err) {
      console.error("Update Error:", err);
      return res.status(500).json({ error: err.message });
    }
  },

  // POST /api/profile/upload-photo (Tetap ada, meski belum dipakai di frontend)
  async uploadPhoto(req, res) {
    try {
      const { id } = req.body;
      const file = req.file;

      if (!id || !file) {
        return res
          .status(400)
          .json({ error: "ID user dan file foto diperlukan" });
      }

      const photoPath = `uploads/${file.filename}`;
      await UserModel.update(id, { profile_picture: photoPath });

      res.json({
        ok: true,
        message: "Foto berhasil diupload",
        photo_url: photoPath,
      });
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  },
};

module.exports = AuthController;
