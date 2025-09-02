<?php
include 'db.php';
header('Content-Type: application/json');

$data = json_decode(file_get_contents("php://input"), true);
$driver_id = $data['driver_id'];
$approved = $data['approved']; // 1 or 0

$sql = "UPDATE users SET approved=? WHERE id=?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("ii", $approved, $driver_id);

if ($stmt->execute()) {
    echo json_encode(["success" => true]);
} else {
    echo json_encode(["success" => false]);
}
?>
