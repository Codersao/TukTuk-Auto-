<?php
include 'db.php';
header('Content-Type: application/json');

$data = json_decode(file_get_contents("php://input"), true);
$student_id = $data['student_id'];
$lat = $data['lat'];
$lng = $data['lng'];

$stmt = $conn->prepare("INSERT INTO student_requests (student_id, lat, lng) VALUES (?, ?, ?)");
$stmt->bind_param("idd", $student_id, $lat, $lng);
$success = $stmt->execute();

echo json_encode(["success" => $success]);
?>
