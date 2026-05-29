# Redis ACL Permission Fix

## Issue

Celery worker fails with error:
```
kombu.exceptions.OperationalError: No permissions to access a channel
redis.exceptions.NoPermissionError: No permissions to access a channel
```

## Root Cause

Redis ACL (Access Control List) blocks pub/sub channel access. The default user has `resetchannels` which denies access to all channels. Celery requires pub/sub access for worker communication.

## Solution

Grant the Redis default user permission to access all channels:

```bash
# Connect to Redis and grant channel permissions
redis-cli -h localhost -p 6379 -a quantmind2026 ACL SETUSER default "resetchannels" "&*"

# Persist the changes
redis-cli -h localhost -p 6379 -a quantmind2026 CONFIG REWRITE
```

## Verification

Check that ACL now includes `&*` (all channels allowed):

```bash
redis-cli -h localhost -p 6379 -a quantmind2026 ACL LIST

# Should show: user default on ... ~* &* +@all
#                                        ^^^ This is important
```

## For Docker Deployment

If using Docker Compose, add this to `docker-compose.yml` Redis service:

```yaml
redis:
  image: redis:7-alpine
  command: >
    redis-server
    --requirepass quantmind2026
    --appendonly yes
    --acl-file /usr/local/etc/redis/users.acl
  volumes:
    - ./redis-acl/users.acl:/usr/local/etc/redis/users.acl
```

Create `redis-acl/users.acl`:
```
user default on >quantmind2026 ~* &* +@all
```

## Alternative: Disable Celery Mingle (Not Recommended)

If you can't modify Redis ACL, disable Celery worker discovery (loses some monitoring features):

```python
# In celery config
worker_disable_rate_limits = True
worker_send_task_events = False
worker_prefetch_multiplier = 1
```

## Quick Fix for Local Development

For local development only, you can run Redis without ACL:

```bash
# Stop Redis
brew services stop redis

# Start without password (local only!)
redis-server --port 6379

# Update .env
# REDIS_PASSWORD=
```

**⚠️ WARNING**: Never disable ACL in production!

## Reference

- [Redis ACL Documentation](https://redis.io/docs/manual/security/acl/)
- [Celery with Redis](https://docs.celeryproject.org/en/stable/getting-started/backends-and-brokers/redis.html)
