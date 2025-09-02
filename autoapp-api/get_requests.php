<?php
include 'db.php';
header('Content-Type: application/json');

// Group similar lat/lng points (optional aggregation)
$sql = "
SELECT lat, lng, COUNT(*) as total
FROM student_requests
WHERE created_at >= NOW() - INTERVAL 3 MINUTE
GROUP BY lat, lng
";

$result = $conn->query($sql);
$requests = [];

while ($row = $result->fetch_assoc()) {
    $requests[] = $row;
}

echo json_encode($requests);
?>
