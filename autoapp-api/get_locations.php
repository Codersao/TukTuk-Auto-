<?php
include 'db.php';
header('Content-Type: application/json');

$sql = "
SELECT u.name, u.phone, d.lat, d.lng, d.location_tag, d.is_online
FROM driver_locations d
JOIN users u ON d.driver_id = u.id
WHERE u.role = 'driver' 
  AND u.approved = 1
  AND d.updated_at > NOW() - INTERVAL 20 SECOND
";

$result = $conn->query($sql);
$drivers = [];

while ($row = $result->fetch_assoc()) {
    $drivers[] = $row;
}

echo json_encode($drivers);
?>
