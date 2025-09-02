<?php
include 'db.php';

$title = $_POST['title'] ?? '';
$file = $_FILES['media'] ?? null;

if (!$title || !$file) {
    echo json_encode(["success" => false, "message" => "Missing title or file"]);
    exit;
}

$uploadDir = "event_files/";
$ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
$allowed = ['jpg', 'jpeg', 'png', 'mp4', 'mov', 'webm'];

if (!in_array($ext, $allowed)) {
    echo json_encode(["success" => false, "message" => "Unsupported file type"]);
    exit;
}

$type = in_array($ext, ['mp4', 'mov', 'webm']) ? 'video' : 'image';
$uniqueName = uniqid("event_") . "." . $ext;
$targetFile = $uploadDir . $uniqueName;

if (!move_uploaded_file($file['tmp_name'], $targetFile)) {
    echo json_encode(["success" => false, "message" => "Failed to upload file"]);
    exit;
}

$mediaUrl = "https://codersao.in/autoapp-api/" . $targetFile;

$query = "INSERT INTO events (title, image_url, type) VALUES (?, ?, ?)";
$stmt = mysqli_prepare($conn, $query);
mysqli_stmt_bind_param($stmt, "sss", $title, $mediaUrl, $type);
mysqli_stmt_execute($stmt);

echo json_encode(["success" => true, "message" => "Event uploaded", "media_url" => $mediaUrl]);
?>
