.PHONY: up down restart install wp shell logs db clean

# Запуск контейнеров
up:
	docker-compose up -d
	@echo "✅ Сайт доступен: http://localhost:80"

# Остановка контейнеров
down:
	docker-compose down

# Перезапуск
restart:
	docker-compose restart

# Установка Bedrock через Docker
install:
	@echo "📦 Создание Bedrock проекта через Docker..."
	docker run --rm -v $(PWD):/app -w /app composer:latest create-project roots/bedrock src
	@echo "✅ Bedrock установлен в папку src"
	@echo "⚠️  Не забудьте настроить src/.env"

# Альтернативная установка через docker-compose
install-local:
	@echo "📦 Создание Bedrock проекта..."
	docker-compose run --rm -v $(PWD):/app -w /app php composer create-project roots/bedrock /tmp/bedrock
	docker-compose run --rm -v $(PWD):/app -w /app php sh -c "cp -r /tmp/bedrock/* /app/src/ && rm -rf /tmp/bedrock"
	@echo "✅ Bedrock установлен"

# WP-CLI команды
wp:
	docker-compose exec php wp $(cmd)

# Доступ к контейнеру PHP
shell:
	docker-compose exec php bash

# Просмотр логов
logs:
	docker-compose logs -f

# Доступ к MySQL
db:
	docker-compose exec mysql mysql -uwordpress -psecretpass123 wordpress

# Дамп базы данных
db-dump:
	docker-compose exec mysql mysqldump -uwordpress -psecretpass123 wordpress > dump.sql
	@echo "✅ Дамп сохранен в dump.sql"

# Импорт базы данных
db-import:
	docker-compose exec -T mysql mysql -uwordpress -psecretpass123 wordpress < dump.sql
	@echo "✅ База импортирована из dump.sql"

# Очистка всего
clean:
	docker-compose down -v
	sudo rm -rf src/
	@echo "✅ Проект очищен"

# Полная переустановка
reset: clean install up
	@echo "✅ Проект переустановлен"

# Настройка прав после установки
fix-permissions:
	sudo chown -R $(shell id -u):$(shell id -g) src/
	@echo "✅ Права исправлены"

# Инициализация проекта с нуля
init:
	@echo "🚀 Инициализация проекта..."
	docker-compose up -d mysql
	@echo "⏳ Ждем запуск MySQL..."
	sleep 15
	docker run --rm -v $(PWD):/app -w /app composer:latest create-project roots/bedrock src
	@echo "📝 Настройка .env..."
	cp src/.env.example src/.env
	sed -i 's/database_name/wordpress/g' src/.env
	sed -i 's/database_user/wordpress/g' src/.env
	sed -i 's/database_password/secretpass123/g' src/.env
	sed -i 's/localhost/mysql:3306/g' src/.env
	sed -i 's|http://example.com|http://localhost|g' src/.env
	sed -i 's|/wp/wp-admin|http://localhost/wp|g' src/.env
	@echo "🔑 Генерация ключей безопасности..."
	docker-compose run --rm php wp dotenv salts regenerate --path=/var/www/html
	@echo "🐳 Запуск всех контейнеров..."
	docker-compose up -d
	@echo "⏳ Ждем готовности..."
	sleep 10
	@echo "📦 Установка WordPress..."
	docker-compose exec php wp core install \
		--url="http://localhost" \
		--title="WordPress Site" \
		--admin_user=admin \
		--admin_password=admin123 \
		--admin_email=admin@example.com \
		--path=/var/www/html
	@echo ""
	@echo "✅ ПРОЕКТ ГОТОВ!"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "🌐 Сайт: http://localhost"
	@echo "🔧 Админка: http://localhost/wp/wp-admin"
	@echo "👤 Логин: admin"
	@echo "🔑 Пароль: admin123"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
