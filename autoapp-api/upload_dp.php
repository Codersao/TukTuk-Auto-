<?php
header("Content-Type: application/json");

$uploadDir = "dp/";
$allowedTypes = ['image/jpeg', 'image/png', 'image/webp', 'image/gif'];

if (isset($_FILES['dp']) && $_FILES['dp']['error'] === UPLOAD_ERR_OK) {
    $fileTmpPath = $_FILES['dp']['tmp_name'];
    $fileName = basename($_FILES['dp']['name']);
    $fileType = mime_content_type($fileTmpPath);

    // Validate image type
    if (!in_array($fileType, $allowedTypes)) {
        echo json_encode([
            "success" => false,
            "message" => "Invalid file type. Only JPG, PNG, WEBP, and GIF are allowed.",
            "file_type" => $fileType
        ]);
        exit;
    }

    // Create folder if not exists
    if (!file_exists($uploadDir)) {
        mkdir($uploadDir, 0755, true);
    }

    // Create unique filename
    $uniqueName = uniqid() . "_" . preg_replace("/[^a-zA-Z0-9.]/", "_", $fileName);
    $filePath = $uploadDir . $uniqueName;

    if (move_uploaded_file($fileTmpPath, $filePath)) {
        echo json_encode([
            "success" => true,
            "dp_url" => "https://codersao.in/autoapp-api/$filePath"
        ]);
    } else {
        echo json_encode([
            "success" => false,
            "message" => "Upload failed: Unable to move file"
        ]);
    }
} else {
    echo json_encode([
        "success" => false,
        "message" => "No file received or upload error",
        "error_code" => $_FILES['dp']['error'] ?? 'not set'
    ]);
}
