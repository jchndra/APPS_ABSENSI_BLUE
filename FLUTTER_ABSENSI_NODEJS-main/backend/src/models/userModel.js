const knex = require("../db");

const UserModel = {
  async create({ username, password_hash, role = "admin", full_name, email }) {
    // Dimodifikasi untuk menerima full_name dan email saat create (opsional)
    const [id] = await knex("users").insert({
      username,
      password_hash,
      role,
      full_name,
      email,
    });
    return this.getById(id);
  },

  async getById(id) {
    return knex("users").where({ id }).first();
  },

  async getByUsername(username) {
    return knex("users").where({ username }).first();
  },

  async update(id, changes) {
    // Fungsi ini akan menjalankan: UPDATE users SET ... WHERE id = ...
    await knex("users").where({ id }).update(changes);
    return this.getById(id);
  },

  async remove(id) {
    return knex("users").where({ id }).del();
  },
};

module.exports = UserModel;
