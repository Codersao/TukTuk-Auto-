<?php
include "auth.php";
include "config.php";

// Fetch users
$sql = "SELECT id, name, phone, department, approved, dp_url FROM users ORDER BY id DESC";
$result = $conn->query($sql);
?>

<!DOCTYPE html>
<html>
<head>
  <title>Admin Dashboard</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      background: #f2f6fc;
      margin: 0;
      padding: 20px;
    }

    h1 {
      text-align: center;
      color: #333;
    }

    a.logout {
      float: right;
      padding: 8px 12px;
      background-color: #ff5555;
      color: white;
      text-decoration: none;
      border-radius: 4px;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      background: white;
      margin-top: 30px;
      box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    }

    th, td {
      padding: 12px;
      text-align: center;
      border-bottom: 1px solid #eee;
    }

    th {
      background-color: #0077cc;
      color: white;
    }

    tr:hover {
      background-color: #f1f1f1;
    }

    .dp {
      width: 40px;
      height: 40px;
      border-radius: 50%;
      object-fit: cover;
    }

    .active {
      color: green;
      font-weight: bold;
    }

    .suspended {
      color: red;
      font-weight: bold;
    }

    button {
      padding: 5px 10px;
      background-color: #ff7700;
      color: white;
      border: none;
      border-radius: 4px;
      cursor: pointer;
    }

    button:hover {
      background-color: #cc5c00;
    }
  </style>
</head>
<body>

  <h1>Admin Panel</h1>
  <a href="logout.php" class="logout">Logout</a>

  <?php if ($result && $result->num_rows > 0): ?>
    <table>
      <thead>
        <tr>
          <th>DP</th>
          <th>Name</th>
          <th>Phone</th>
          <th>Dept</th>
          <th>Status</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <?php while ($row = $result->fetch_assoc()): ?>
          <tr>
            <td>
              <?php if (!empty($row['dp_url'])): ?>
                <img src="<?= $row['dp_url'] ?>" class="dp">
              <?php else: ?>
                <img src="default.png" class="dp">
              <?php endif; ?>
            </td>
            <td><?= htmlspecialchars($row['name']) ?></td>
            <td><?= htmlspecialchars($row['phone']) ?></td>
            <td><?= htmlspecialchars($row['department']) ?></td>
            <td class="<?= $row['approved'] ? 'active' : 'suspended' ?>">
              <?= $row['approved'] ? 'Active' : 'Suspended' ?>
            </td>
            <td>
              <?php if ($row['approved']): ?>
                <form method="POST" action="suspend.php" style="display:inline;">
                  <input type="hidden" name="id" value="<?= $row['id'] ?>">
                  <button type="submit">Suspend</button>
                </form>
              <?php else: ?>
                <form method="POST" action="approve.php" style="display:inline;">
                  <input type="hidden" name="id" value="<?= $row['id'] ?>">
                  <button style="background: green;">Approve</button>
                </form>
              <?php endif; ?>
            </td>
          </tr>
        <?php endwhile; ?>
      </tbody>
    </table>
  <?php else: ?>
    <p style="text-align:center; margin-top: 50px; font-size: 18px; color: #777;">No user data found.</p>
  <?php endif; ?>

</body>
</html>
