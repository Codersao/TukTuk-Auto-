<?php
session_start();
if (!isset($_SESSION['admin'])) {
    header('Location: admin_login.php');
    exit;
}
include '../db.php';

$result = $conn->query("SELECT * FROM users WHERE role='driver'");
?>

<!DOCTYPE html>
<html>
<head>
  <title>Driver Approval</title>
</head>
<body>
  <h2>All Drivers</h2>
  <table border="1" cellpadding="8">
    <tr>
      <th>Name</th><th>Phone</th><th>Approved</th><th>Status</th><th>Action</th>
    </tr>
    <?php while ($row = $result->fetch_assoc()) { ?>
      <tr>
        <td><?= $row['name'] ?></td>
        <td><?= $row['phone'] ?></td>
        <td><?= $row['approved'] ? '✅' : '❌' ?></td>
        <td><?= $row['is_online'] ? '🟢 Online' : '🔴 Offline' ?></td>
        <td>
          <?php if ($row['approved']) { ?>
            <a href="disapprove.php?id=<?= $row['id'] ?>">Disapprove</a>
          <?php } else { ?>
            <a href="approve.php?id=<?= $row['id'] ?>">Approve</a>
          <?php } ?>
        </td>
      </tr>
    <?php } ?>
  </table>
</body>
</html>
