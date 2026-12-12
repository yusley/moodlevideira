SHELL := /bin/sh
COMPOSE := docker compose --project-name moodle --project-directory "$(CURDIR)" --file "$(CURDIR)/docker-compose.yml"

.PHONY: install up down restart status logs backup restore update healthcheck cron

install:
	sh scripts/install.sh

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) restart

status:
	$(COMPOSE) ps --all

logs:
	$(COMPOSE) logs --tail=100

backup restore update healthcheck:
	sh scripts/$@.sh

cron:
	$(COMPOSE) logs --tail=100 cron
