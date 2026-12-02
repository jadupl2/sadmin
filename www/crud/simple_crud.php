<?php
session_start();

define('DATA_FILE', dirname(__DIR__, 2) . '/dat/simple_crud.json');

function h($value)
{
    return htmlspecialchars((string) $value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function open_records_file()
{
    $file = fopen(DATA_FILE, 'c+');
    if ($file === false) {
        throw new RuntimeException('Unable to open the records file.');
    }

    return $file;
}

function decode_records($file)
{
    rewind($file);
    $contents = stream_get_contents($file);
    if ($contents === false) {
        throw new RuntimeException('Unable to read the records file.');
    }
    if (trim($contents) === '') {
        return array();
    }

    $records = json_decode($contents, true);
    if (!is_array($records) || json_last_error() !== JSON_ERROR_NONE) {
        throw new RuntimeException('The records file contains invalid JSON.');
    }

    return $records;
}

function save_records($file, $records)
{
    $contents = json_encode($records, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    if ($contents === false) {
        throw new RuntimeException('Unable to encode the records.');
    }

    rewind($file);
    if (!ftruncate($file, 0)) {
        throw new RuntimeException('Unable to update the records file.');
    }

    $length = strlen($contents);
    $written = 0;
    while ($written < $length) {
        $count = fwrite($file, substr($contents, $written));
        if ($count === false || $count === 0) {
            throw new RuntimeException('Unable to write the records file.');
        }
        $written += $count;
    }

    if (!fflush($file)) {
        throw new RuntimeException('Unable to finish writing the records file.');
    }
}

function change_records($callback)
{
    $file = open_records_file();
    if (!flock($file, LOCK_EX)) {
        fclose($file);
        throw new RuntimeException('Unable to lock the records file.');
    }

    try {
        $records = decode_records($file);
        $result = $callback($records);
        if ($result === true) {
            save_records($file, $records);
        }
        return $result;
    } finally {
        flock($file, LOCK_UN);
        fclose($file);
    }
}

function read_records()
{
    $file = open_records_file();
    if (!flock($file, LOCK_SH)) {
        fclose($file);
        throw new RuntimeException('Unable to lock the records file.');
    }

    try {
        return decode_records($file);
    } finally {
        flock($file, LOCK_UN);
        fclose($file);
    }
}

if (!isset($_SESSION['simple_crud_token'])) {
    $_SESSION['simple_crud_token'] = bin2hex(random_bytes(32));
}

$token = $_SESSION['simple_crud_token'];
$errors = array();
$message = isset($_SESSION['simple_crud_message']) ? $_SESSION['simple_crud_message'] : '';
unset($_SESSION['simple_crud_message']);
$form = array('key' => '', 'name' => '', 'city' => '');
$editing = false;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $form['key'] = isset($_POST['key']) ? trim($_POST['key']) : '';
    $form['name'] = isset($_POST['name']) ? trim($_POST['name']) : '';
    $form['city'] = isset($_POST['city']) ? trim($_POST['city']) : '';
    $oldKey = isset($_POST['old_key']) ? (string) $_POST['old_key'] : '';
    $editing = $oldKey !== '';

    if (!isset($_POST['token']) || !hash_equals($token, (string) $_POST['token'])) {
        $errors[] = 'The form expired. Please try again.';
    } else {
        try {
            $action = isset($_POST['action']) ? $_POST['action'] : '';
            $result = change_records(function (&$records) use ($action, $form, $oldKey) {
                if ($action === 'save') {
                    if ($form['key'] === '' || $form['name'] === '' || $form['city'] === '') {
                        return 'Key, Name, and City are required.';
                    }
                    if (strlen($form['key']) > 50 || strlen($form['name']) > 100 || strlen($form['city']) > 100) {
                        return 'Key must be at most 50 characters; Name and City must be at most 100 characters.';
                    }
                    if ($oldKey !== '' && !array_key_exists($oldKey, $records)) {
                        return 'The record to edit was not found.';
                    }
                    if ($form['key'] !== $oldKey && array_key_exists($form['key'], $records)) {
                        return 'That Key already exists.';
                    }

                    if ($oldKey !== '' && $form['key'] !== $oldKey) {
                        unset($records[$oldKey]);
                    }
                    $records[$form['key']] = array(
                        'name' => $form['name'],
                        'city' => $form['city']
                    );
                    return true;
                }

                if ($action === 'delete') {
                    $deleteKey = isset($_POST['delete_key']) ? (string) $_POST['delete_key'] : '';
                    if ($deleteKey === '' || !array_key_exists($deleteKey, $records)) {
                        return 'The record to delete was not found.';
                    }
                    unset($records[$deleteKey]);
                    return true;
                }

                return 'Unknown action.';
            });

            if ($result === true) {
                $_SESSION['simple_crud_message'] = $action === 'delete' ? 'Record deleted.' : 'Record saved.';
                header('Location: ' . strtok($_SERVER['REQUEST_URI'], '?'), true, 303);
                exit;
            }
            $errors[] = $result;
        } catch (Exception $exception) {
            error_log('Simple CRUD error: ' . $exception->getMessage());
            $errors[] = 'Could not access the records file. Check that the dat directory is writable and the JSON file is valid.';
        }
    }
}

try {
    $records = read_records();
    if ($_SERVER['REQUEST_METHOD'] !== 'POST' && isset($_GET['edit'])) {
        $editKey = (string) $_GET['edit'];
        if (array_key_exists($editKey, $records)) {
            $form = array(
                'key' => $editKey,
                'name' => isset($records[$editKey]['name']) ? $records[$editKey]['name'] : '',
                'city' => isset($records[$editKey]['city']) ? $records[$editKey]['city'] : ''
            );
            $editing = true;
        } else {
            $errors[] = 'The record to edit was not found.';
        }
    }
} catch (Exception $exception) {
    error_log('Simple CRUD error: ' . $exception->getMessage());
    $records = null;
    $errors[] = 'Could not access the records file. Check that the dat directory is writable and the JSON file is valid.';
}
?>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Simple Key, Name, City CRUD</title>
    <style>
        body { font: 16px Arial, sans-serif; margin: 2rem auto; max-width: 900px; padding: 0 1rem; }
        label { display: block; margin: .75rem 0 .25rem; }
        input { box-sizing: border-box; max-width: 100%; padding: .45rem; width: 22rem; }
        button { cursor: pointer; margin-top: .75rem; padding: .45rem .8rem; }
        table { border-collapse: collapse; margin-top: 1.5rem; width: 100%; }
        th, td { border: 1px solid #ccc; padding: .55rem; text-align: left; }
        th { background: #f3f3f3; }
        .error { color: #a00; }
        .message { color: #075b18; }
        form.inline { display: inline; }
    </style>
</head>
<body>
    <h1>Key, Name, and City</h1>

    <?php if ($message !== ''): ?>
        <p class="message"><?= h($message) ?></p>
    <?php endif; ?>
    <?php foreach ($errors as $error): ?>
        <p class="error"><?= h($error) ?></p>
    <?php endforeach; ?>

    <h2><?= $editing ? 'Edit record' : 'Add record' ?></h2>
    <form method="post">
        <input type="hidden" name="token" value="<?= h($token) ?>">
        <input type="hidden" name="action" value="save">
        <?php if ($editing): ?>
            <input type="hidden" name="old_key" value="<?= h(isset($_POST['old_key']) ? $_POST['old_key'] : $form['key']) ?>">
        <?php endif; ?>
        <label for="key">Key</label>
        <input id="key" name="key" maxlength="50" required value="<?= h($form['key']) ?>">
        <label for="name">Name</label>
        <input id="name" name="name" maxlength="100" required value="<?= h($form['name']) ?>">
        <label for="city">City</label>
        <input id="city" name="city" maxlength="100" required value="<?= h($form['city']) ?>">
        <br>
        <button type="submit"><?= $editing ? 'Save changes' : 'Add record' ?></button>
        <?php if ($editing): ?>
            <a href="<?= h(strtok($_SERVER['REQUEST_URI'], '?')) ?>">Cancel</a>
        <?php endif; ?>
    </form>

    <h2>Records</h2>
    <table>
        <thead>
            <tr><th>Key</th><th>Name</th><th>City</th><th>Actions</th></tr>
        </thead>
        <tbody>
            <?php if (is_array($records)): ?>
                <?php foreach ($records as $key => $record): ?>
                    <tr>
                        <td><?= h($key) ?></td>
                        <td><?= h(isset($record['name']) ? $record['name'] : '') ?></td>
                        <td><?= h(isset($record['city']) ? $record['city'] : '') ?></td>
                        <td>
                            <a href="?edit=<?= rawurlencode((string) $key) ?>">Edit</a>
                            <form class="inline" method="post" onsubmit="return confirm('Delete this record?');">
                                <input type="hidden" name="token" value="<?= h($token) ?>">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="delete_key" value="<?= h($key) ?>">
                                <button type="submit">Delete</button>
                            </form>
                        </td>
                    </tr>
                <?php endforeach; ?>
                <?php if (count($records) === 0): ?>
                    <tr><td colspan="4">No records yet.</td></tr>
                <?php endif; ?>
            <?php else: ?>
                <tr><td colspan="4">Records are unavailable.</td></tr>
            <?php endif; ?>
        </tbody>
    </table>
</body>
</html>
