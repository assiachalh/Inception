all: up

up:
	docker compose -f srcs/docker-compose.yml up -d --build

down:
	docker compose -f srcs/docker-compose.yml down

clean: down
	docker system prune -af

fclean: clean
	sudo rm -rf /home/vboxuser/data/wordpress/*
	sudo rm -rf /home/vboxuser/data/mariadb/*

re: fclean up

.PHONY: all up down clean fclean re