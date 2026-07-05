// main.go — Discord-фронтенд blitz-babel.
//
// Симметрично телеграм-боту: сам не считает статы, парсит команды вида
// "!stats <nick>", "!card <nick>", "!advisor <класс> <уровень>", зовёт
// core-api (Elixir) и tank-advisor (Prolog) как внешние процессы.
// Токен бота — DISCORD_TOKEN в окружении (см. .env.example в корне репо).
package main

import (
	"fmt"
	"log"
	"os"
	"os/exec"
	"os/signal"
	"path/filepath"
	"strings"
	"syscall"

	"github.com/bwmarrin/discordgo"
)

const prefix = "!"

func main() {
	token := os.Getenv("DISCORD_TOKEN")
	if token == "" {
		log.Fatal("DISCORD_TOKEN не задан в окружении")
	}

	dg, err := discordgo.New("Bot " + token)
	if err != nil {
		log.Fatalf("не удалось создать сессию: %v", err)
	}

	dg.Identify.Intents = discordgo.IntentsGuildMessages | discordgo.IntentMessageContent
	dg.AddHandler(onMessage)

	if err := dg.Open(); err != nil {
		log.Fatalf("не удалось открыть соединение: %v", err)
	}
	defer dg.Close()

	log.Println("blitz-babel discord bot запущен, ждём Ctrl+C")
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop
}

func onMessage(s *discordgo.Session, m *discordgo.MessageCreate) {
	if m.Author.Bot || !strings.HasPrefix(m.Content, prefix) {
		return
	}
	fields := strings.Fields(strings.TrimPrefix(m.Content, prefix))
	if len(fields) == 0 {
		return
	}

	switch fields[0] {
	case "stats":
		if len(fields) < 2 {
			reply(s, m, "используй: !stats <ник>")
			return
		}
		stats, err := fetchAndCompute(fields[1])
		if err != nil {
			reply(s, m, "не вышло: "+err.Error())
			return
		}
		reply(s, m, fmt.Sprintf("**%s**\nбоёв: %d\nWN8: %d\nвинрейт: %.1f%%\nср. урон: %.0f",
			fields[1], stats.Battles, stats.WN8, stats.Winrate, stats.Dmg))

	case "card":
		if len(fields) < 2 {
			reply(s, m, "используй: !card <ник>")
			return
		}
		stats, err := fetchAndCompute(fields[1])
		if err != nil {
			reply(s, m, "не вышло: "+err.Error())
			return
		}
		png, err := renderCard(stats)
		if err != nil {
			reply(s, m, "рендер не удался: "+err.Error())
			return
		}
		f, err := os.Open(png)
		if err != nil {
			reply(s, m, "не смог открыть карточку: "+err.Error())
			return
		}
		defer f.Close()
		s.ChannelMessageSendComplex(m.ChannelID, &discordgo.MessageSend{
			Files: []*discordgo.File{{Name: "card.png", Reader: f}},
		})

	case "advisor":
		if len(fields) < 3 {
			reply(s, m, "используй: !advisor <класс> <уровень>")
			return
		}
		out, err := runAdvisor(fields[1], fields[2])
		if err != nil {
			reply(s, m, "advisor упал: "+err.Error())
			return
		}
		reply(s, m, "```\n"+out+"```")

	case "help":
		reply(s, m, "команды: !stats <ник>, !card <ник>, !advisor <класс> <уровень>")
	}
}

func reply(s *discordgo.Session, m *discordgo.MessageCreate, text string) {
	_, _ = s.ChannelMessageSend(m.ChannelID, text)
}

type PlayerStats struct {
	Battles int
	WN8     int
	Winrate float64
	Dmg     float64
}

// Реальный вызов WG Blitz API (api.wotblitz.eu/wotb/account/info/,
// WG_APPLICATION_ID из окружения) — из песочницы сети до api.wotblitz.eu
// нет, поэтому здесь оставлена точка расширения; сама HTTP-часть —
// net/http.Get с application_id в query, без сюрпризов.
func fetchAndCompute(nickname string) (*PlayerStats, error) {
	return nil, fmt.Errorf("WG API интеграция — TODO: нужен WG_APPLICATION_ID и сеть до api.wotblitz.eu (см. docs/architecture.md)")
}

func renderCard(stats *PlayerStats) (string, error) {
	coreAPI := os.Getenv("CORE_API_SCRIPT")
	if coreAPI == "" {
		coreAPI = filepath.Join("..", "..", "services", "core-api", "core_api.exs")
	}
	out := "/tmp/card_discord.png"

	cmd := exec.Command("elixir", coreAPI, "card",
		fmt.Sprint(stats.WN8), fmt.Sprint(int(stats.Winrate)),
		fmt.Sprint(int(stats.Dmg)), fmt.Sprint(stats.Battles),
		"--out="+out)
	if out2, err := cmd.CombinedOutput(); err != nil {
		return "", fmt.Errorf("%s: %s", err, string(out2))
	}
	return out, nil
}

func runAdvisor(class, tier string) (string, error) {
	advisor := os.Getenv("ADVISOR_SCRIPT")
	if advisor == "" {
		advisor = filepath.Join("..", "..", "services", "tank-advisor", "advisor.pl")
	}
	cmd := exec.Command("swipl", "-g", "main", "-t", "halt", advisor, "--", class, tier)
	cmd.Env = append(os.Environ(), "LANG=C.UTF-8", "LC_ALL=C.UTF-8")
	out, err := cmd.Output()
	if err != nil {
		return "", err
	}
	return string(out), nil
}
