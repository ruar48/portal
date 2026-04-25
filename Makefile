APP_ENV ?= dev
COMPOSE := APP_ENV=$(APP_ENV) docker compose

.PHONY: up down build logs ps sh artisan npm migrate seed test test-fresh

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down --remove-orphans

build:
	$(COMPOSE) build --pull

logs:
	$(COMPOSE) logs -f --tail=200

ps:
	$(COMPOSE) ps

sh:
	$(COMPOSE) exec app sh

artisan:
	$(COMPOSE) exec app php artisan $(cmd)

npm:
	$(COMPOSE) run --rm node npm $(cmd)

migrate:
	$(COMPOSE) exec app php artisan migrate --force

seed:
	$(COMPOSE) exec app php artisan db:seed --force

test:
	APP_ENV=testing $(COMPOSE) run --rm app php artisan test --env=testing

test-fresh:
	APP_ENV=testing $(COMPOSE) run --rm app php artisan migrate:fresh --seed --env=testing
