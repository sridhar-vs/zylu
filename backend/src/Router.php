<?php
declare(strict_types=1);

final class Router
{
    /** @var array<int, array{method:string, regex:string, params:array<int,string>, handler:callable, auth:bool}> */
    private array $routes = [];

    public function add(string $method, string $pattern, callable $handler, bool $auth = true): void
    {
        $segments = preg_split('/(\{[a-zA-Z_]+\})/', $pattern, -1, PREG_SPLIT_DELIM_CAPTURE) ?: [];
        $regex = '^';
        $params = [];

        foreach ($segments as $segment) {
            if (preg_match('/^\{([a-zA-Z_]+)\}$/', $segment, $m)) {
                $regex .= '(?P<' . $m[1] . '>[^/]+)';
                $params[] = $m[1];
            } else {
                $regex .= preg_quote($segment, '#');
            }
        }

        $this->routes[] = [
            'method' => $method,
            'regex' => '#' . $regex . '$#',
            'params' => $params,
            'handler' => $handler,
            'auth' => $auth,
        ];
    }

    public function dispatch(string $method, string $path): void
    {
        $path = '/' . trim($path, '/');
        if ($path === '//') {
            $path = '/';
        }

        $allowedMethods = [];

        foreach ($this->routes as $route) {
            if (!preg_match($route['regex'], $path, $matches)) {
                continue;
            }

            if ($route['method'] !== $method) {
                $allowedMethods[] = $route['method'];
                continue;
            }

            $params = [];
            foreach ($route['params'] as $name) {
                $params[$name] = $matches[$name] ?? null;
            }

            $user = null;
            if ($route['auth']) {
                $user = Auth::requireUser();
            }

            $body = self::parseBody($method);
            ($route['handler'])($params, $body, $user);
            return;
        }

        if ($allowedMethods !== []) {
            header('Allow: ' . implode(', ', array_unique($allowedMethods)));
            Response::error('Method not allowed.', 405);
            return;
        }

        Response::error('Endpoint not found.', 404);
    }

    private static function parseBody(string $method): ?array
    {
        if (!in_array($method, ['POST', 'PUT', 'PATCH'], true)) {
            return null;
        }

        $raw = file_get_contents('php://input');
        if ($raw === false || trim($raw) === '') {
            return null;
        }

        $decoded = json_decode($raw, true);
        if (!is_array($decoded)) {
            Response::error('Request body must be valid JSON.', 400);
            return null;
        }

        return $decoded;
    }
}
