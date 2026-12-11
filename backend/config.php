<?php
declare(strict_types=1);

return [
    'db' => [
        'host' => getenv('DB_HOST') ?: '127.0.0.1',
        'port' => getenv('DB_PORT') ?: '3306',
        'name' => getenv('DB_NAME') ?: 'employee_mgmt',
        'user' => getenv('DB_USER') ?: 'root',
        'pass' => getenv('DB_PASS') ?: '',
    ],
    'uploads_dir' => __DIR__ . '/public/uploads',
    'upload_max_bytes' => 2 * 1024 * 1024,
    'token_ttl_days' => 7,
    'debug' => getenv('APP_DEBUG') !== '0',
];
