<?php
declare(strict_types=1);

require __DIR__ . '/../src/Database.php';
require __DIR__ . '/../src/Response.php';
require __DIR__ . '/../src/Auth.php';
require __DIR__ . '/../src/Router.php';
require __DIR__ . '/../src/controllers/AuthController.php';
require __DIR__ . '/../src/controllers/EmployeeController.php';
require __DIR__ . '/../src/controllers/StatsController.php';
require __DIR__ . '/../src/controllers/DepartmentController.php';

$config = require dirname(__DIR__) . '/config.php';

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, Accept');
header('Access-Control-Max-Age: 86400');

if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

set_exception_handler(static function (Throwable $exception) use ($config): void {
    error_log((string) $exception);

    if ($exception instanceof PDOException && $exception->getCode() === '23000') {
        Response::error('That record conflicts with existing data.', 409);
        return;
    }

    Response::error(
        $config['debug'] ? $exception->getMessage() : 'Internal server error.',
        500
    );
});

$router = new Router();
$auth = new AuthController();
$employees = new EmployeeController();
$stats = new StatsController();
$departments = new DepartmentController();

$router->add('GET', '/api/health', static function (): void {
    Response::json(['status' => 'ok', 'time' => date('c')]);
}, false);
$router->add('POST', '/api/auth/login', [$auth, 'login'], false);
$router->add('GET', '/api/auth/me', [$auth, 'me']);
$router->add('POST', '/api/auth/logout', [$auth, 'logout']);

$router->add('GET', '/api/employees', [$employees, 'index']);
$router->add('GET', '/api/employees/{id}', [$employees, 'show']);
$router->add('POST', '/api/employees', [$employees, 'store']);
$router->add('PUT', '/api/employees/{id}', [$employees, 'update']);
$router->add('DELETE', '/api/employees/{id}', [$employees, 'destroy']);
$router->add('POST', '/api/employees/{id}/photo', [$employees, 'uploadPhoto']);

$router->add('GET', '/api/departments', [$departments, 'index']);
$router->add('GET', '/api/stats', [$stats, 'index']);

$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$router->dispatch($_SERVER['REQUEST_METHOD'] ?? 'GET', $path);
