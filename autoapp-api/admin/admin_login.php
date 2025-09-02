<?php
session_start();
if ($_POST['email'] === 'admin@codersao.in' && $_POST['password'] === 'admin123') {
    $_SESSION['admin'] = true;
    header('Location: dashboard.php');
    exit;
}
?>

<!DOCTYPE html>
<html>
<head><title>Admin Login</title></head>
<body>
  <h2>Admin Login</h2>
  <form method="post">
    <input type="text" name="email" placeholder="Email"><br><br>
    <input type="password" name="password" placeholder="Password"><br><br>
    <button type="submit">Login</button>
  </form>
</body>
</html>
