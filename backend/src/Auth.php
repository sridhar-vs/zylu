<?php
declare(strict_types=1);

final class Auth
{
    public static function bearerToken(): ?string
    {
        $header = $_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '';
        if (preg_match('/^Bearer\s+([A-Za-z0-9]+)$/i', $header, $matches)) {
            return $matches[1];
        }
        return null;
    }

    public static function issueToken(int $userId): array
    {
        $config = require dirname(__DIR__) . '/config.php';
        $token = bin2hex(random_bytes(32));
        $hash = hash('sha256', $token);
        $expiresAt = (new DateTimeImmutable('now'))
            ->modify('+' . (int) $config['token_ttl_days'] . ' days')
            ->format('Y-m-d H:i:s');

        $pdo = Database::pdo();
        $pdo->prepare('DELETE FROM auth_tokens WHERE expires_at <= NOW()')->execute();
        $pdo->prepare(
            'INSERT INTO auth_tokens (user_id, token_hash, expires_at) VALUES (:user_id, :hash, :expires_at)'
        )->execute([
            'user_id' => $userId,
            'hash' => $hash,
            'expires_at' => $expiresAt,
        ]);

        return [$token, $expiresAt];
    }

    public static function userFromToken(?string $token): ?array
    {
        if ($token === null || $token === '') {
            return null;
        }

        $statement = Database::pdo()->prepare(
            'SELECT u.id, u.name, u.email, u.role, t.expires_at
             FROM auth_tokens t
             JOIN users u ON u.id = t.user_id
             WHERE t.token_hash = :hash AND t.expires_at > NOW()
             LIMIT 1'
        );
        $statement->execute(['hash' => hash('sha256', $token)]);
        $user = $statement->fetch();

        return $user ?: null;
    }

    public static function requireUser(): array
    {
        $user = self::userFromToken(self::bearerToken());
        if ($user === null) {
            Response::error('Unauthorized. Please sign in again.', 401);
            exit;
        }
        return $user;
    }

    public static function revokeCurrentToken(): void
    {
        $token = self::bearerToken();
        if ($token !== null) {
            Database::pdo()
                ->prepare('DELETE FROM auth_tokens WHERE token_hash = :hash')
                ->execute(['hash' => hash('sha256', $token)]);
        }
    }
}
