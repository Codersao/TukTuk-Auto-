<?php
include 'db.php';

$res = mysqli_query($conn, "SELECT * FROM events ORDER BY created_at DESC");
$rows = [];

while($row = mysqli_fetch_assoc($res)) {
  $rows[] = $row;
}

echo json_encode($rows);
?>
