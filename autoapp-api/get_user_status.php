<?php
include "db.php";
$data = json_decode(file_get_contents("php://input"), true);
$id = $data['id'];

$q = mysqli_query($con, "SELECT approved FROM students WHERE id='$id'");
if ($row = mysqli_fetch_assoc($q)) {
    echo json_encode(["approved" => $row['approved']]);
} else {
    echo json_encode(["approved" => 0]);
}
?>
