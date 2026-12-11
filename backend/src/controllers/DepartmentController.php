<?php
declare(strict_types=1);

final class DepartmentController
{
    public function index(array $params, ?array $body): void
    {
        $rows = Database::pdo()->query(
            'SELECT d.id, d.name, d.code, COUNT(e.id) AS employee_count
             FROM departments d
             LEFT JOIN employees e ON e.department_id = d.id
             GROUP BY d.id, d.name, d.code
             ORDER BY d.name'
        )->fetchAll();

        Response::json([
            'data' => array_map(static fn (array $row): array => [
                'id' => (int) $row['id'],
                'name' => $row['name'],
                'code' => $row['code'],
                'employee_count' => (int) $row['employee_count'],
            ], $rows),
        ]);
    }
}
