<?php
include '../db.php';
$id = $_GET['id'];
$conn->query("UPDATE users SET approved=1 WHERE id=$id");
header('Location: dashboard.php');
?>
