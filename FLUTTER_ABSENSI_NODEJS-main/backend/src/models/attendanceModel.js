const knex = require("../db");

const AttendanceModel = {
  async getAll() {
    // [PERBAIKAN KRUSIAL]
    // Gunakan DATE_FORMAT langsung di SQL.
    // Ini mencegah Node.js menggeser tanggal karena perbedaan jam (Timezone).
    const rows = await knex("attendance_records")
      .select(
        "id",
        knex.raw("DATE_FORMAT(date, '%Y-%m-%d') as date"), // Output sudah pasti string "2025-12-07"
        "present_member_ids_json"
      )
      .orderBy("date", "desc");

    return rows.map((r) => {
      return {
        id: r.id,
        date: r.date, // Langsung pakai string dari SQL, jangan di-new Date() lagi!
        presentMemberIds:
          typeof r.present_member_ids_json === "string"
            ? JSON.parse(r.present_member_ids_json)
            : r.present_member_ids_json,
      };
    });
  },

  async getByDate(dateStr) {
    // Gunakan DATE_FORMAT untuk pencocokan yang presisi
    const row = await knex("attendance_records")
      .select(
        "id",
        knex.raw("DATE_FORMAT(date, '%Y-%m-%d') as date"),
        "present_member_ids_json"
      )
      .whereRaw("DATE_FORMAT(date, '%Y-%m-%d') = ?", [dateStr])
      .first();

    if (!row) return null;

    return {
      id: row.id,
      date: row.date,
      presentMemberIds:
        typeof row.present_member_ids_json === "string"
          ? JSON.parse(row.present_member_ids_json)
          : row.present_member_ids_json,
    };
  },

  async create(dateStr, presentMemberIds) {
    const json = JSON.stringify(presentMemberIds);
    await knex("attendance_records").insert({
      date: dateStr,
      present_member_ids_json: json,
    });
    return this.getByDate(dateStr);
  },

  async updateByDate(dateStr, presentMemberIds) {
    const json = JSON.stringify(presentMemberIds);

    const result = await knex("attendance_records")
      .whereRaw("DATE_FORMAT(date, '%Y-%m-%d') = ?", [dateStr])
      .update({ present_member_ids_json: json });

    // Return null jika tidak ada yang terupdate (tanggal salah)
    if (!result) return null;

    return this.getByDate(dateStr);
  },

  async deleteByDate(dateStr) {
    const rowsDeleted = await knex("attendance_records")
      .whereRaw("DATE_FORMAT(date, '%Y-%m-%d') = ?", [dateStr])
      .del();
    return rowsDeleted;
  },
};

module.exports = AttendanceModel;
