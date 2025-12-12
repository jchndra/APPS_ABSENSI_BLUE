-- Script untuk membersihkan dan reset database attendance_records
-- Jalankan di phpMyAdmin atau MySQL client

-- Hapus semua data dari attendance_records
DELETE FROM attendance_records;

-- Reset AUTO_INCREMENT
ALTER TABLE attendance_records AUTO_INCREMENT = 1;

-- Verifikasi struktur tabel
-- Pastikan date column adalah DATE type dan memiliki UNIQUE constraint
SHOW CREATE TABLE attendance_records;

-- Verifikasi data setelah delete
SELECT * FROM attendance_records;
