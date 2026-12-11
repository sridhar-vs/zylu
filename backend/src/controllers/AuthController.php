<?php
declare(strict_types=1);

final class AuthController
{
    public function login(array $params, ?array $body): void
    {
        $body ??= [];
        $email = strtolower(trim((string) ($body['email'] ?? '')));
        $password = (string) ($body['password'] ?? '');

        $fields = [];
        if ($email === '' || filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
            $fields['email'] = 'Enter a valid email address.';
        }
        if ($password === '') {
            $fields['password'] = 'Password is required.';
        }
        if ($fields !== []) {
            Response::error('Validation failed.', 422, $fields);
            return;
        }

        $statement = Database::pdo()->prepare(
            'SELECT id, name, email, role, password_hash FROM users WHERE email = :email LIMIT 1'
        );
        $statement->execute(['email' => $email]);
        $user = $statement->fetch();

        if (!$user || !password_verify($password, $user['password_hash'])) {
            Response::error('Invalid email or password.', 401);
            return;
        }

        [$token, $expiresAt] = Auth::issueToken((int) $user['id']);

        Response::json([
            'token' => $token,
            'token_type' => 'Bearer',
            'expires_at' => $expiresAt,
            'user' => $this->publicUser($user),
        ]);
    }

    public function me(array $params, ?array $body, ?array $user): void
    {
        Response::json(['user' => $this->publicUser($user ?? [])]);
    }

    public function logout(array $params, ?array $body): void
    {
        Auth::revokeCurrentToken();
        Response::json(['message' => 'Signed out.']);
    }

    private function publicUser(array $user): array
    {
        return [
            'id' => (int) ($user['id'] ?? 0),
            'name' => (string) ($user['name'] ?? ''),
            'email' => (string) ($user['email'] ?? ''),
            'role' => (string) ($user['role'] ?? ''),
        ];
    }
}
