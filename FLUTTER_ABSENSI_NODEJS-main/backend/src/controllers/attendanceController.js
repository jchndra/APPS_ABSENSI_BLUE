const AttendanceModel = require("../models/attendanceModel");
const MemberModel = require("../models/memberModel");

const AttendanceController = {
  async list(req, res) {
    try {
      const records = await AttendanceModel.getAll();
      const members = await MemberModel.getAll();
      const enriched = records.map((r) => ({
        ...r,
        presentMembersDetails: r.presentMemberIds
          .map((id) => members.find((m) => m.id === id))
          .filter(Boolean),
      }));
      res.json(enriched);
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  },

  async getByDate(req, res) {
    try {
      const { date } = req.params;
      const rec = await AttendanceModel.getByDate(date);
      if (!rec) return res.status(404).json({ error: "not found" });
      const members = await MemberModel.getAll();
      res.json({
        ...rec,
        presentMembersDetails: rec.presentMemberIds
          .map((id) => members.find((m) => m.id === id))
          .filter(Boolean),
      });
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  },

  async create(req, res) {
    try {
      const { date, presentMemberIds } = req.body;
      console.log(`[CREATE] Request date: ${date}`); // DEBUG LOG
      if (!date || !presentMemberIds)
        return res
          .status(400)
          .json({ error: "date and presentMemberIds required" });

      const created = await AttendanceModel.create(date, presentMemberIds);
      res.status(201).json(created);
    } catch (err) {
      console.error("[CREATE] Error:", err);
      res.status(500).json({ error: err.message });
    }
  },

  async update(req, res) {
    try {
      const { date } = req.params;
      const { presentMemberIds } = req.body;
      console.log(`[UPDATE] Request for date: ${date}`); // DEBUG LOG

      if (!presentMemberIds)
        return res.status(400).json({ error: "presentMemberIds required" });

      const updated = await AttendanceModel.updateByDate(
        date,
        presentMemberIds
      );

      // --- VALIDASI PENTING ---
      if (!updated) {
        console.log(`[UPDATE] GAGAL! Tanggal ${date} tidak ditemukan di DB.`);
        // Kirim 404 agar Frontend tahu ini gagal!
        return res
          .status(404)
          .json({ error: "Gagal update: Data tidak ditemukan" });
      }

      console.log(`[UPDATE] SUKSES untuk tanggal ${date}`);
      res.json(updated);
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  },

  async remove(req, res) {
    try {
      const { date } = req.params;
      console.log(`[DELETE] Request for date: ${date}`); // DEBUG LOG

      if (!date) return res.status(400).json({ error: "date required" });

      const result = await AttendanceModel.deleteByDate(date);
      console.log(`[DELETE] Rows affected: ${result}`); // DEBUG LOG

      if (result === 0) {
        console.log(`[DELETE] GAGAL! Tanggal ${date} tidak ditemukan.`);
        return res.status(404).json({
          error: `Riwayat absensi tidak ditemukan untuk tanggal ${date}`,
        });
      }
      res.json({ ok: true, message: "Attendance record deleted successfully" });
    } catch (err) {
      console.error(`[DELETE] Error: ${err.message}`);
      res.status(500).json({ error: err.message });
    }
  },
};

module.exports = AttendanceController;
