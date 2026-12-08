# Лабораторная: сквозной пайплайн — от коммита до деплоя

**Что делаем:** связываем всё, что изучили раньше (Git, Docker,
CI/CD, Artifactory), в одну рабочую цепочку и добавляем к ней
сканирование уязвимостей:

```
git push → GitHub Actions: lint → test → build → Trivy → push в GHCR
                                                        ↓
                            Artifactory (кэширует GHCR, staging → release)
                                                        ↓
                            docker compose pull → up → smoke-проверка
```

Без Kubernetes: деплоим локально через docker compose.

## Как работать

1. **Занятие 1** — папка `lesson1/`. Занятие вместе с преподавателем:
   он показывает шаг на экране, вы повторяете у себя. К концу
   занятия у каждого должна работать вся цепочка.
2. **Занятие 2** — папка `lesson2/`, задания `task01`…`task08` по порядку.
   Выполняете самостоятельно; после каждого блока преподаватель
   показывает эталонное решение и разбирает типичные ошибки.
3. В заданиях встречаются пропуски `____` и пометки `<ВПИШИТЕ ...>` —
   подставьте свои значения.
4. `templates/` — заготовки и сломанный workflow для задания 4.
5. В конце каждого README — что сдать в отчёт.
6. `slides.html` — презентация с теорией и схемой пайплайна
   (открыть в браузере).

## Подготовка

Нужно заранее:

- аккаунт на GitHub и персональный токен (classic) с правами
  `read:packages`, `write:packages` — создаём на занятии 1, шаг 0;
- Docker (Docker Desktop или colima);
- Python 3.10+ и `make`-подобный терминал;
- jfrog CLI — настроен ещё в artifactory-lab (`jf c show`).

## Оценка

lesson 2:

1 и 2 - 2 балла

3 - 4

4 - 5

5 - 6

6 - 7

7 - 8

8 - 9

lesson 1 и lesson 2 выполнены полностью - 10

## Про Jenkins

В пайплайне используем GitHub Actions. Аналог того же пайплайна
на Jenkins лежит в `jenkins-demo/` — преподаватель кратко покажет
его в конце занятия 1. Подробно Jenkins разбираем отдельно —
**на семинаре наставника**.

## Что сдаём

Один отчёт: по занятию 1 — скриншоты из шагов, по занятию 2 — артефакты
из каждого задания (см. раздел «В отчёт» в каждом README).

## Запуск решения

CI проверяет Python-код и запускает Trivy на том же образе, который
затем загружает в GHCR. Smoke-тест скачивает опубликованный образ и
проверяет HTTP-ответы `/health` и `/`. Пуш в `main` публикует
`sha-<полный хэш>` и `latest`. Пуш тега `v1.0.0` публикует
`sha-<полный хэш>-v1.0.0` и `1.0.0`, а `/` возвращает версию `1.0.0`.
Отдельный токен GHCR для стенда не нужен, образ открыт для чтения.

### Локальный реестр и деплой

При первом запуске создайте ключ для этого стенда. Сохраните тот же
ключ для дальнейших запусков с существующей базой Artifactory.

```bash
mkdir -p jcr-keys
(umask 077; test -f jcr-keys/master.key || openssl rand -hex 32 > jcr-keys/master.key)
docker compose up -d
```

В мастере на http://localhost:18082/ui/ примите соглашение JFrog и
укажите базовый URL `http://localhost:18081`. Настройте `jf c add
pipeline-lab` на http://localhost:18082 и войдите в реестр командой
`docker login localhost:18081` с учётными данными этого стенда.

Запустите `./scripts/configure-artifactory.sh`, чтобы создать
удалённый Docker-репозиторий `docker-ghcr` с URL `https://ghcr.io`,
виртуальный `docker` поверх него и два локальных репозитория
`docker-staging-local` и `docker-release-local`.

```bash
./scripts/promote.sh 1.0.0
APP_TAG=1.0.0 docker compose -f docker-compose.deploy.yml pull
APP_TAG=1.0.0 docker compose -f docker-compose.deploy.yml up -d
curl -fsS localhost:8080/health
curl -fsS localhost:8080/
docker compose -f docker-compose.deploy.yml ps
```

Для отката укажите уже опубликованный тег в `APP_TAG` и повторите
`pull` и `up -d`. Docker Compose скачает образ из release. CI
собирает образы под Linux/amd64, поэтому эта платформа указана в
файле деплоя и при загрузке образа для promotion.
