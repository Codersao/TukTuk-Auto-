CREATE DATABASE IF NOT EXISTS autoapp;
USE autoapp;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    phone VARCHAR(20) UNIQUE,
    role ENUM('student', 'driver'),
    password VARCHAR(255),
    dp_url TEXT,
    gender VARCHAR(10),
    department VARCHAR(100),
    roll_no VARCHAR(50),
    dob DATE,
    approved TINYINT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE driver_locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    driver_id INT,
    lat DOUBLE,
    lng DOUBLE,
    location_tag VARCHAR(100),
    is_online TINYINT DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (driver_id) REFERENCES users(id)
);


✅ 4. Requirements in your users table:
Make sure your users table has these columns:

sql
Copy
Edit
id (INT PRIMARY KEY)
name (VARCHAR)
phone (VARCHAR)
department (VARCHAR)
approved (TINYINT or INT)
dp_url (TEXT or VARCHAR)  -- to store user profile photo URL


✅ Required: Admin Table (in DB)
If you're using admin login, you should also have an admin table in your database:

sql
Copy
Edit
CREATE TABLE admin_users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL
);
You can insert an admin manually:

sql
Copy
Edit
INSERT INTO admin_users (username, password)
VALUES ('admin', SHA1('your_password_here'));
Or I can give you a secure hashed password setup with password_hash() in PHP.
INSERT INTO admins (name, phone, password)
VALUES ('Codersao Admin 2', '9876543210', SHA1('DontAsk123'));


///
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    phone VARCHAR(20) UNIQUE,
    role ENUM('student', 'driver'),
    password VARCHAR(255),
    dp_url TEXT,
    gender VARCHAR(10),
    department VARCHAR(100),
    roll_no VARCHAR(50),
    dob DATE,
    approved TINYINT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE driver_locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    driver_id INT,
    lat DOUBLE,
    lng DOUBLE,
    location_tag VARCHAR(100),
    is_online TINYINT DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (driver_id) REFERENCES users(id)
);
