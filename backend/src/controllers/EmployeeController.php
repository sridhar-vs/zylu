<?php
declare(strict_types=1);

final class EmployeeController
{
    private const SELECT = "SELECT e.*, d.name AS department_name,
        TIMESTAMPDIFF(MONTH, e.joining_date, CURDATE()) AS tenure_months,
        (e.status = 'active' AND e.joining_date < DATE_SUB(CURDATE(), INTERVAL 5 YEAR)) AS is_highlighted
        FROM employees e
        JOIN departments d ON d.id = e.department_id";

    private const STATUSES = ['active', 'inactive', 'on_leave'];

    public function index(array $params, ?array $body): void
    {
        $search = trim((string) ($_GET['search'] ?? ''));
        $status = trim((string) ($_GET['status'] ?? ''));
        $departmentId = (int) ($_GET['department_id'] ?? 0);
        $onlyHighlighted = ($_GET['highlighted'] ?? '') === '1';
        $sort = (string) ($_GET['sort'] ?? 'name');
        $page = max(1, (int) ($_GET['page'] ?? 1));
        $perPage = (int) ($_GET['per_page'] ?? 10);
        $perPage = max(1, min(100, $perPage));

        $where = [];
        $bindings = [];

        if ($search !== '') {
            $where[] = "(e.first_name LIKE :s1 OR e.last_name LIKE :s2 OR CONCAT(e.first_name, ' ', e.last_name) LIKE :s3
                        OR e.email LIKE :s4 OR e.employee_code LIKE :s5 OR e.designation LIKE :s6)";
            $like = '%' . $search . '%';
            foreach (['s1', 's2', 's3', 's4', 's5', 's6'] as $key) {
                $bindings[$key] = $like;
            }
        }

        if (in_array($status, self::STATUSES, true)) {
            $where[] = 'e.status = :status';
            $bindings['status'] = $status;
        }

        if ($departmentId > 0) {
            $where[] = 'e.department_id = :department_id';
            $bindings['department_id'] = $departmentId;
        }

        if ($onlyHighlighted) {
            $where[] = "e.status = 'active' AND e.joining_date < DATE_SUB(CURDATE(), INTERVAL 5 YEAR)";
        }

        $whereSql = $where === [] ? '' : ' WHERE ' . implode(' AND ', $where);

        $sortMap = [
            'name' => 'e.first_name ASC, e.last_name ASC',
            'tenure' => 'e.joining_date ASC',
            'joining' => 'e.joining_date DESC',
            'salary' => 'e.salary DESC',
        ];
        $orderBy = $sortMap[$sort] ?? $sortMap['name'];

        $pdo = Database::pdo();
        $countStmt = $pdo->prepare('SELECT COUNT(*) FROM employees e' . $whereSql);
        $countStmt->execute($bindings);
        $total = (int) $countStmt->fetchColumn();

        $lastPage = max(1, (int) ceil($total / $perPage));
        $page = min($page, $lastPage);
        $offset = ($page - 1) * $perPage;

        $sql = self::SELECT . $whereSql . ' ORDER BY ' . $orderBy . ' LIMIT :limit OFFSET :offset';
        $stmt = $pdo->prepare($sql);
        foreach ($bindings as $key => $value) {
            $stmt->bindValue(':' . $key, $value, is_int($value) ? PDO::PARAM_INT : PDO::PARAM_STR);
        }
        $stmt->bindValue(':limit', $perPage, PDO::PARAM_INT);
        $stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
        $stmt->execute();

        $employees = array_map([$this, 'mapEmployee'], $stmt->fetchAll());

        Response::json([
            'data' => $employees,
            'meta' => [
                'page' => $page,
                'per_page' => $perPage,
                'total' => $total,
                'last_page' => $lastPage,
            ],
        ]);
    }

    public function show(array $params, ?array $body): void
    {
        $employee = $this->fetchById((int) $params['id']);
        if ($employee === null) {
            Response::error('Employee not found.', 404);
            return;
        }
        Response::json(['data' => $employee]);
    }

    public function store(array $params, ?array $body): void
    {
        $body ??= [];
        [$data, $errors] = $this->validate($body);

        if ($errors !== []) {
            Response::error('Validation failed.', 422, $errors);
            return;
        }

        $statement = Database::pdo()->prepare(
            'INSERT INTO employees
             (employee_code, first_name, last_name, email, phone, department_id, designation,
              joining_date, status, salary)
             VALUES
             (:employee_code, :first_name, :last_name, :email, :phone, :department_id, :designation,
              :joining_date, :status, :salary)'
        );
        $statement->execute($data);

        $employee = $this->fetchById((int) Database::pdo()->lastInsertId());
        Response::json(['data' => $employee, 'message' => 'Employee created.'], 201);
    }

    public function update(array $params, ?array $body): void
    {
        $id = (int) $params['id'];
        if ($this->fetchById($id) === null) {
            Response::error('Employee not found.', 404);
            return;
        }

        $body ??= [];
        [$data, $errors] = $this->validate($body, $id);

        if ($errors !== []) {
            Response::error('Validation failed.', 422, $errors);
            return;
        }

        $statement = Database::pdo()->prepare(
            'UPDATE employees SET
                employee_code = :employee_code,
                first_name = :first_name,
                last_name = :last_name,
                email = :email,
                phone = :phone,
                department_id = :department_id,
                designation = :designation,
                joining_date = :joining_date,
                status = :status,
                salary = :salary
             WHERE id = :id'
        );
        $statement->execute($data + ['id' => $id]);

        Response::json(['data' => $this->fetchById($id), 'message' => 'Employee updated.']);
    }

    public function destroy(array $params, ?array $body): void
    {
        $id = (int) $params['id'];

        $statement = Database::pdo()->prepare('SELECT photo_path FROM employees WHERE id = :id');
        $statement->execute(['id' => $id]);
        $row = $statement->fetch();

        if (!$row) {
            Response::error('Employee not found.', 404);
            return;
        }

        Database::pdo()->prepare('DELETE FROM employees WHERE id = :id')->execute(['id' => $id]);
        $this->deletePhotoFile($row['photo_path'] ?? null);

        Response::json(['message' => 'Employee deleted.']);
    }

    public function uploadPhoto(array $params, ?array $body): void
    {
        $id = (int) $params['id'];
        $employee = $this->fetchById($id);
        if ($employee === null) {
            Response::error('Employee not found.', 404);
            return;
        }

        if (!isset($_FILES['photo']) || ($_FILES['photo']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            Response::error('Attach an image using the "photo" field.', 422);
            return;
        }

        $config = require dirname(__DIR__, 2) . '/config.php';
        $file = $_FILES['photo'];

        if ((int) $file['size'] > (int) $config['upload_max_bytes']) {
            Response::error('Image must be 2 MB or smaller.', 422);
            return;
        }

        $finfo = new finfo(FILEINFO_MIME_TYPE);
        $mime = (string) $finfo->file($file['tmp_name']);
        $extensions = [
            'image/jpeg' => 'jpg',
            'image/png' => 'png',
            'image/webp' => 'webp',
        ];

        if (!isset($extensions[$mime])) {
            Response::error('Only JPG, PNG or WebP images are allowed.', 422);
            return;
        }

        $uploadsDir = (string) $config['uploads_dir'];
        if (!is_dir($uploadsDir) && !mkdir($uploadsDir, 0775, true) && !is_dir($uploadsDir)) {
            Response::error('Could not create the uploads directory.', 500);
            return;
        }

        $filename = sprintf('emp%d_%s.%s', $id, bin2hex(random_bytes(6)), $extensions[$mime]);
        $destination = $uploadsDir . '/' . $filename;

        if (!move_uploaded_file($file['tmp_name'], $destination)) {
            Response::error('Could not save the uploaded image.', 500);
            return;
        }

        $existing = Database::pdo()->prepare('SELECT photo_path FROM employees WHERE id = :id');
        $existing->execute(['id' => $id]);
        $this->deletePhotoFile($existing->fetchColumn() ?: null);

        Database::pdo()
            ->prepare('UPDATE employees SET photo_path = :photo WHERE id = :id')
            ->execute(['photo' => $filename, 'id' => $id]);

        Response::json([
            'data' => $this->fetchById($id),
            'message' => 'Photo updated.',
        ]);
    }

    private function fetchById(int $id): ?array
    {
        if ($id <= 0) {
            return null;
        }

        $statement = Database::pdo()->prepare(self::SELECT . ' WHERE e.id = :id LIMIT 1');
        $statement->execute(['id' => $id]);
        $row = $statement->fetch();

        return $row ? $this->mapEmployee($row) : null;
    }

    private function mapEmployee(array $row): array
    {
        $months = max(0, (int) $row['tenure_months']);
        $years = intdiv($months, 12);
        $remainingMonths = $months % 12;

        if ($years === 0) {
            $tenureLabel = $months . 'm';
        } elseif ($remainingMonths === 0) {
            $tenureLabel = $years . 'y';
        } else {
            $tenureLabel = $years . 'y ' . $remainingMonths . 'm';
        }

        $employee = [
            'id' => (int) $row['id'],
            'employee_code' => $row['employee_code'],
            'first_name' => $row['first_name'],
            'last_name' => $row['last_name'],
            'full_name' => trim($row['first_name'] . ' ' . $row['last_name']),
            'email' => $row['email'],
            'phone' => $row['phone'],
            'department_id' => (int) $row['department_id'],
            'department_name' => $row['department_name'],
            'designation' => $row['designation'],
            'joining_date' => $row['joining_date'],
            'status' => $row['status'],
            'salary' => (float) $row['salary'],
            'photo_url' => $row['photo_path'] ? '/uploads/' . $row['photo_path'] : null,
            'tenure_months' => $months,
            'tenure_years' => round($months / 12, 1),
            'tenure_label' => $tenureLabel,
            'is_highlighted' => (int) $row['is_highlighted'] === 1,
            'created_at' => $row['created_at'],
            'updated_at' => $row['updated_at'],
        ];

        return $employee;
    }

    private function validate(array $body, ?int $ignoreId = null): array
    {
        $data = [
            'employee_code' => strtoupper(trim((string) ($body['employee_code'] ?? ''))),
            'first_name' => trim((string) ($body['first_name'] ?? '')),
            'last_name' => trim((string) ($body['last_name'] ?? '')),
            'email' => strtolower(trim((string) ($body['email'] ?? ''))),
            'phone' => trim((string) ($body['phone'] ?? '')),
            'department_id' => (int) ($body['department_id'] ?? 0),
            'designation' => trim((string) ($body['designation'] ?? '')),
            'joining_date' => trim((string) ($body['joining_date'] ?? '')),
            'status' => trim((string) ($body['status'] ?? '')),
            'salary' => $body['salary'] ?? 0,
        ];

        $errors = [];

        if ($data['employee_code'] === '') {
            $errors['employee_code'] = 'Employee code is required.';
        } elseif (!preg_match('/^[A-Z0-9_-]{3,20}$/', $data['employee_code'])) {
            $errors['employee_code'] = 'Use 3-20 letters, numbers, hyphens or underscores.';
        }

        if ($data['first_name'] === '') {
            $errors['first_name'] = 'First name is required.';
        } elseif (mb_strlen($data['first_name']) > 60) {
            $errors['first_name'] = 'First name is too long.';
        }

        if ($data['last_name'] === '') {
            $errors['last_name'] = 'Last name is required.';
        } elseif (mb_strlen($data['last_name']) > 60) {
            $errors['last_name'] = 'Last name is too long.';
        }

        if ($data['email'] === '') {
            $errors['email'] = 'Email is required.';
        } elseif (filter_var($data['email'], FILTER_VALIDATE_EMAIL) === false) {
            $errors['email'] = 'Enter a valid email address.';
        }

        if ($data['phone'] !== '' && !preg_match('/^[0-9+\-() ]{7,20}$/', $data['phone'])) {
            $errors['phone'] = 'Enter a valid phone number.';
        }

        if ($data['department_id'] <= 0) {
            $errors['department_id'] = 'Select a department.';
        } else {
            $department = Database::pdo()->prepare('SELECT id FROM departments WHERE id = :id LIMIT 1');
            $department->execute(['id' => $data['department_id']]);
            if (!$department->fetch()) {
                $errors['department_id'] = 'Selected department does not exist.';
            }
        }

        if ($data['designation'] === '') {
            $errors['designation'] = 'Designation is required.';
        } elseif (mb_strlen($data['designation']) > 100) {
            $errors['designation'] = 'Designation is too long.';
        }

        $date = DateTime::createFromFormat('!Y-m-d', $data['joining_date']);
        if ($data['joining_date'] === '' || $date === false || $date->format('Y-m-d') !== $data['joining_date']) {
            $errors['joining_date'] = 'Joining date must use YYYY-MM-DD.';
        } elseif ($data['joining_date'] > date('Y-m-d')) {
            $errors['joining_date'] = 'Joining date cannot be in the future.';
        }

        if (!in_array($data['status'], self::STATUSES, true)) {
            $errors['status'] = 'Status must be active, inactive or on_leave.';
        }

        if (!is_numeric($data['salary'])) {
            $errors['salary'] = 'Salary must be a number.';
        } else {
            $data['salary'] = round((float) $data['salary'], 2);
            if ($data['salary'] < 0 || $data['salary'] > 100000000) {
                $errors['salary'] = 'Salary must be between 0 and 100,000,000.';
            }
        }

        $pdo = Database::pdo();

        if (!isset($errors['employee_code'])) {
            $statement = $pdo->prepare(
                'SELECT id FROM employees WHERE employee_code = :code AND id <> :id LIMIT 1'
            );
            $statement->execute(['code' => $data['employee_code'], 'id' => $ignoreId ?? 0]);
            if ($statement->fetch()) {
                $errors['employee_code'] = 'This employee code is already in use.';
            }
        }

        if (!isset($errors['email'])) {
            $statement = $pdo->prepare(
                'SELECT id FROM employees WHERE email = :email AND id <> :id LIMIT 1'
            );
            $statement->execute(['email' => $data['email'], 'id' => $ignoreId ?? 0]);
            if ($statement->fetch()) {
                $errors['email'] = 'This email is already in use.';
            }
        }

        return [$data, $errors];
    }

    private function deletePhotoFile(?string $photoPath): void
    {
        if ($photoPath === null || $photoPath === '') {
            return;
        }

        $safeName = basename($photoPath);
        $path = dirname(__DIR__, 2) . '/public/uploads/' . $safeName;
        if (is_file($path)) {
            @unlink($path);
        }
    }
}
