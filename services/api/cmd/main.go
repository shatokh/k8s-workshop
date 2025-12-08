package main

import (
	"context"
	"fmt"
	"net/http"
	"os"

	"github.com/go-chi/chi/v5"
	"github.com/redis/go-redis/v9"
)

// Middleware для CORS
func corsMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// Разрешаем любые источники (для локальной разработки)
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type")

		// Обработка preflight-запросов (OPTIONS)
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusOK)
			return
		}

		next.ServeHTTP(w, r)
	})
}

func main() {
	// Redis адрес через переменную окружения (для docker-compose)
	redisAddr := "redis:6379"
	if env := os.Getenv("REDIS_ADDR"); env != "" {
		redisAddr = env
	}

	// Создаём Redis клиент
	rdb := redis.NewClient(&redis.Options{
		Addr:     redisAddr,
		Password: "",
		DB:       0,
	})

	// Создаём роутер
	r := chi.NewRouter()

	// Добавляем CORS middleware
	r.Use(corsMiddleware)

	// Ping endpoint
	r.Get("/ping", func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte("pong"))
	})

	// Session тест с Redis
	r.Get("/session", func(w http.ResponseWriter, r *http.Request) {
		ctx := context.Background()
		err := rdb.Set(ctx, "user_session", "hello", 0).Err()
		if err != nil {
			w.WriteHeader(http.StatusInternalServerError)
			w.Write([]byte("redis error"))
			return
		}
		val, err := rdb.Get(ctx, "user_session").Result()
		if err != nil {
			w.WriteHeader(http.StatusInternalServerError)
			w.Write([]byte("redis error"))
			return
		}
		w.Write([]byte("session=" + val))
	})

	// Healthcheck
	r.Get("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("ok"))
	})

	// Лог запуска сервера
	fmt.Println("🚀 API running on :8080, Redis at", redisAddr)

	// Запуск HTTP сервера
	if err := http.ListenAndServe(":8080", r); err != nil {
		panic(err)
	}
}
