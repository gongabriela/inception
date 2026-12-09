COMPOSE = docker compose -f srcs/docker-compose.yml
DATA = /home/ggoncalv/data

all: up

up:
	mkdir -p $(DATA)/mariadb $(DATA)/wordpress
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs

ps:
	$(COMPOSE) ps

fclean:
	$(COMPOSE) down -v --rmi all
	sudo rm -rf $(DATA)/mariadb $(DATA)/wordpress

re: fclean all

.PHONY: all up down logs ps fclean re
