#!/bin/bash
# One-time bench + site setup inside the `bench` container. Safe to re-run.
set -e
cd /home/frappe/frappe-bench
if [ ! -d apps/frappe ]; then
  # ponytail: frappe `develop` matches erpnext develop (17.0.0-dev); use version-16 only with a v16 checkout
  bench init --skip-redis-config-generation --frappe-branch develop --no-procfile /tmp/b
  cp -a /tmp/b/. . && rm -rf /tmp/b
fi
bench set-config -g db_host db
bench set-config -g redis_cache redis://redis:6379
bench set-config -g redis_queue redis://redis:6379
bench set-config -g redis_socketio redis://redis:6379
[ -d apps/erpnext ] || bench get-app --soft-link /workspace
if [ ! -d sites/dev.localhost ]; then
  bench new-site dev.localhost --mariadb-root-password 123 --admin-password admin \
    --install-app erpnext --set-default
  bench --site dev.localhost set-config developer_mode 1
  bench --site dev.localhost set-config mute_emails 1
fi
echo "Ready. Start with: bench start   (http://localhost:8000, Administrator/admin)"
