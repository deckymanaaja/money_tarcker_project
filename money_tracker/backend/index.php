<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once __DIR__ . '/config.php';

$method = $_SERVER['REQUEST_METHOD'];
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$path = rtrim($path, '/');
$segments = explode('/', trim($path, '/'));
$id = null;

// Cari index 'api' dan 'transaksi' di path
$apiIndex = array_search('api', $segments);
$transaksiIndex = array_search('transaksi', $segments);

if ($apiIndex === false || $transaksiIndex === false) {
    http_response_code(404);
    echo json_encode(['error' => 'Endpoint tidak ditemukan']);
    exit;
}

if (isset($segments[$transaksiIndex + 1]) && is_numeric($segments[$transaksiIndex + 1])) {
    $id = (int) $segments[$transaksiIndex + 1];
}

try {
    switch ($method) {
        case 'GET':
            if ($id) {
                $stmt = $pdo->prepare("SELECT * FROM transaksi WHERE id = ?");
                $stmt->execute([$id]);
                $data = $stmt->fetch(PDO::FETCH_ASSOC);
                if ($data) {
                    echo json_encode($data);
                } else {
                    http_response_code(404);
                    echo json_encode(['error' => 'Data tidak ditemukan']);
                }
            } else {
                $stmt = $pdo->query("SELECT * FROM transaksi ORDER BY tanggal DESC");
                $data = $stmt->fetchAll(PDO::FETCH_ASSOC);
                echo json_encode($data ?: []);
            }
            break;

        case 'POST':
            $input = json_decode(file_get_contents('php://input'), true);
            if (!$input || !isset($input['judul'], $input['kategori'], $input['jumlah'], $input['tipe'], $input['tanggal'])) {
                http_response_code(400);
                echo json_encode(['error' => 'Data tidak lengkap']);
                exit;
            }
            $stmt = $pdo->prepare("INSERT INTO transaksi (judul, kategori, jumlah, tipe, tanggal) VALUES (?, ?, ?, ?, ?)");
            $stmt->execute([
                $input['judul'],
                $input['kategori'],
                $input['jumlah'],
                $input['tipe'],
                $input['tanggal'],
            ]);
            echo json_encode(['id' => (int) $pdo->lastInsertId(), 'message' => 'Berhasil disimpan']);
            break;

        case 'PUT':
            if (!$id) {
                http_response_code(400);
                echo json_encode(['error' => 'ID tidak valid']);
                exit;
            }
            $input = json_decode(file_get_contents('php://input'), true);
            if (!$input || !isset($input['judul'], $input['kategori'], $input['jumlah'], $input['tipe'], $input['tanggal'])) {
                http_response_code(400);
                echo json_encode(['error' => 'Data tidak lengkap']);
                exit;
            }
            $stmt = $pdo->prepare("UPDATE transaksi SET judul=?, kategori=?, jumlah=?, tipe=?, tanggal=? WHERE id=?");
            $stmt->execute([
                $input['judul'],
                $input['kategori'],
                $input['jumlah'],
                $input['tipe'],
                $input['tanggal'],
                $id,
            ]);
            echo json_encode(['message' => 'Berhasil diupdate']);
            break;

        case 'DELETE':
            if (!$id) {
                http_response_code(400);
                echo json_encode(['error' => 'ID tidak valid']);
                exit;
            }
            $stmt = $pdo->prepare("DELETE FROM transaksi WHERE id = ?");
            $stmt->execute([$id]);
            echo json_encode(['message' => 'Berhasil dihapus']);
            break;

        default:
            http_response_code(405);
            echo json_encode(['error' => 'Method tidak diizinkan']);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['error' => $e->getMessage()]);
}
