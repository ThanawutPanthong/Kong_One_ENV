# Rebuild และ restart
docker compose down
docker compose build
docker compose up -d

# รอให้ระบบพร้อม
sleep 10

# ทดสอบ login
curl -X POST http://localhost:8000/authen-service/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"john","password":"changeme"}'

# ทดสอบ protected service
TOKEN="your_token_here"
curl -H "Authorization: Bearer $TOKEN" http://localhost:8000/test-service

# ดู bypass configuration
curl http://localhost:8000/authen-service/auth/bypass-config

# ดู logs
docker compose logs -f authen-service