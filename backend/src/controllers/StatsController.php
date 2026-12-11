<?php
declare(strict_types=1);

final class StatsController
{
    public function index(array $params, ?array $body): void
    {
        $pdo = Database::pdo();

        $summary = $pdo->query(
            "SELECT
                COUNT(*) AS total,
                COALESCE(SUM(status = 'active'), 0) AS active,
                COALESCE(SUM(status = 'inactive'), 0) AS inactive,
                COALESCE(SUM(status = 'on_leave'), 0) AS on_leave,
                COALESCE(SUM(status = 'active' AND joining_date < DATE_SUB(CURDATE(), INTERVAL 5 YEAR)), 0) AS highlighted,
                COALESCE(SUM(joining_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)), 0) AS recent_joiners,
                COALESCE(ROUND(AVG(TIMESTAMPDIFF(MONTH, joining_date, CURDATE())) / 12, 1), 0) AS avg_tenure_years
             FROM employees"
        )->fetch();

        $departments = $pdo->query(
            "SELECT d.id, d.name, COUNT(e.id) AS total,
                COALESCE(SUM(e.status = 'active'), 0) AS active,
                COALESCE(SUM(e.status = 'active' AND e.joining_date < DATE_SUB(CURDATE(), INTERVAL 5 YEAR)), 0) AS highlighted
             FROM departments d
             LEFT JOIN employees e ON e.department_id = d.id
             GROUP BY d.id, d.name
             ORDER BY d.name"
        )->fetchAll();

        Response::json([
            'data' => [
                'total' => (int) $summary['total'],
                'active' => (int) $summary['active'],
                'inactive' => (int) $summary['inactive'],
                'on_leave' => (int) $summary['on_leave'],
                'highlighted' => (int) $summary['highlighted'],
                'recent_joiners' => (int) $summary['recent_joiners'],
                'avg_tenure_years' => (float) $summary['avg_tenure_years'],
                'by_department' => array_map(static fn (array $row): array => [
                    'id' => (int) $row['id'],
                    'name' => $row['name'],
                    'total' => (int) $row['total'],
                    'active' => (int) $row['active'],
                    'highlighted' => (int) $row['highlighted'],
                ], $departments),
            ],
        ]);
    }
}
