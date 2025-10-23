# ============================================================
# GOOGLE CLOUD PLATFORM - STORAGE SERVICES (CLI DOCUMENTATION)
# Author : Aditya Wahyu Suhendar (122140235)
# Author : Edwin Darren Hasannudin (122140111)
# Project: E-Learning Platform Storage Architecture
# Services: Cloud Storage, Cloud SQL (MySQL), Memorystore (Redis)
# ============================================================

# ------------------------------
# [1] CLOUD STORAGE
# ------------------------------

# Set variabel proyek dan bucket
PROJECT_ID=$(gcloud config get-value project)
BUCKET_NAME="elearning-bucket-demo"
REGION="asia-southeast2"

# Membuat bucket baru
gsutil mb -l $REGION gs://$BUCKET_NAME/

# Membuat file contoh
echo "Hello from Aditya Wahyu - Cloud Storage Demo" > test.txt

# Upload file ke bucket
gsutil cp test.txt gs://$BUCKET_NAME/

# Menampilkan isi bucket
gsutil ls gs://$BUCKET_NAME/

# Membuat lifecycle policy (file akan dipindah ke NEARLINE setelah 30 hari)
cat > lifecycle_policy.json <<EOF
{
  "rule": [
    {
      "action": {"type": "SetStorageClass", "storageClass": "NEARLINE"},
      "condition": {"age": 30}
    }
  ]
}
EOF

# Menerapkan lifecycle policy ke bucket
gsutil lifecycle set lifecycle_policy.json gs://$BUCKET_NAME/

# ------------------------------
# [2] CLOUD SQL (MySQL)
# ------------------------------

# Script SQL untuk membuat database dan tabel
cat > schema.sql <<EOF
CREATE DATABASE elearning;
USE elearning;

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(100) UNIQUE,
  role ENUM('student','instructor','admin'),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE courses (
  course_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150),
  description TEXT,
  instructor_id INT,
  FOREIGN KEY (instructor_id) REFERENCES users(user_id)
);
EOF

# Script SQL untuk CRUD
cat > crud_test.sql <<EOF
USE elearning;

-- CREATE
INSERT INTO users (name,email,role)
VALUES ('Aditya Wahyu','aditya.122140235@itera.ac.id','student'),
       ('Edwin Darren','edwin.122140111@itera.ac.id','instructor');

INSERT INTO courses (title,description,instructor_id)
VALUES ('Cloud Storage Fundamentals','Dasar penyimpanan di GCP',2);

-- READ
SELECT * FROM users;
SELECT * FROM courses;

-- UPDATE
UPDATE users SET name='Aditya Wahyu Suhendar' WHERE user_id=1;

-- DELETE
DELETE FROM courses WHERE course_id=1;
EOF

# Menjalankan query di Cloud SQL Studio / Cloud Shell Query Editor (manual)

# Mengekspor database ke Cloud Storage
gcloud sql export sql elearning-db gs://$BUCKET_NAME/elearning-backup.sql \
  --database=elearning --project=$PROJECT_ID

# ------------------------------
# [3] MEMORYSTORE (REDIS)
# ------------------------------

# Menghubungkan ke Redis instance dari VM client (gunakan IP private)
redis-cli -h 10.125.71.117 -p 6379

# CRUD OPERATIONS
# CREATE
SET user:1 "Aditya Wahyu"

# READ
GET user:1

# UPDATE
SET user:1 "Aditya Wahyu Suhendar"
GET user:1

# DELETE
DEL user:1
GET user:1

# Menampilkan semua key yang tersimpan
KEYS *

# ------------------------------
# [4] MONITORING & LOGGING
# ------------------------------

# Monitoring dilakukan di GCP Console tab "Monitoring" pada Memorystore.
# Grafik menunjukkan peningkatan "Ops per second" saat menjalankan CRUD Redis.
# Tidak ada error ditemukan pada log instance.

# ------------------------------
# [5] CHALLENGES & SOLUTIONS
# ------------------------------

# 1. Error “Connection timed out” saat mengakses Redis
#    Solusi: Membuat VM client di region yang sama (asia-southeast2) agar bisa konek via VPC internal.

# 2. Error SQL “Syntax error at or near FOREIGN”
#    Solusi: Tambahkan perintah `USE elearning;` sebelum membuat tabel dengan foreign key.

# ============================================================
# END OF DOCUMENTATION
# ============================================================
