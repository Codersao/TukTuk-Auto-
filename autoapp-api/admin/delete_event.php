<?php
include 'db.php';
header('Content-Type: application/json');

// Only accept POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(["success" => false, "message" => "Invalid request"]);
    exit;
}

// Required fields
$id = $_POST['id'] ?? null;
$mediaUrl = $_POST['media_url'] ?? null;

if (!$id || !$mediaUrl) {
    echo json_encode(["success" => false, "message" => "Missing parameters"]);
    exit;
}

// Remove record from database
$deleteQuery = "DELETE FROM events WHERE id = ?";
$stmt = $conn->prepare($deleteQuery);
$stmt->bind_param("i", $id);

if ($stmt->execute()) {
    // Try to delete media file
    $filePath = str_replace("https://codersao.in/autoapp-api/", "", $mediaUrl);
    $fullPath = __DIR__ . "/" . $filePath;

    if (file_exists($fullPath)) {
        unlink($fullPath);
    }

    echo json_encode(["success" => true, "message" => "Event deleted successfully"]);
} else {
    echo json_encode(["success" => false, "message" => "Failed to delete event"]);
}

$stmt->close();
$conn->close();
?>
