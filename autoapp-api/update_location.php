<?php
include 'db.php';
header('Content-Type: application/json');

$data = json_decode(file_get_contents("php://input"), true);

$driver_id = $data['driver_id'];
$lat = $data['lat'];
$lng = $data['lng'];
$location_tag = $data['location_tag'];

$sql = "
INSERT INTO driver_locations (driver_id, lat, lng, location_tag, is_online, updated_at)
VALUES (?, ?, ?, ?, 1, NOW())
ON DUPLICATE KEY UPDATE
  lat = VALUES(lat),
  lng = VALUES(lng),
  location_tag = VALUES(location_tag),
  is_online = 1,
  updated_at = NOW()
";

$stmt = $conn->prepare($sql);
$stmt->bind_param("idds", $driver_id, $lat, $lng, $location_tag);
$success = $stmt->execute();

echo json_encode(["success" => $success]);
?>
