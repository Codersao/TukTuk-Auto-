<?php
$host = "localhost";
$user = "cxA";
$pass = "jx";
$db   = "xxxx";

$conn = new mysqli($host, $user, $pass, $db);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
?>
