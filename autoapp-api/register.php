<?php
include 'db.php';
header('Content-Type: application/json');

// Decode JSON input
$data = json_decode(file_get_contents("php://input"), true);

// Extract and sanitize
$name       = $data['name'] ?? '';
$phone      = $data['phone'] ?? '';
$password   = password_hash($data['password'], PASSWORD_DEFAULT);
$dp_url     = $data['dp_url'] ?? '';
$gender     = $data['gender'] ?? '';
$department = $data['department'] ?? '';
$roll_no    = $data['roll_no'] ?? '';
$dob        = $data['dob'] ?? '';
$role       = $data['role'] ?? 'student';

// Prepare SQL with all fields
$sql = "INSERT INTO users (name, phone, password, dp_url, gender, department, roll_no, dob, role) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

$stmt = $conn->prepare($sql);
$stmt->bind_param("sssssssss", $name, $phone, $password, $dp_url, $gender, $department, $roll_no, $dob, $role);

// Execute and respond
if ($stmt->execute()) {
    echo json_encode(["success" => true, "message" => "Registered Successfully"]);
} else {
    echo json_encode(["success" => false, "message" => "Phone already used or database error"]);
}
?>
