// main.rs — Telegram-фронтенд blitz-babel.
//
// Бот сам ничего не считает: он парсит команды, дёргает WG Blitz API за
// сырыми статами, зовёт core-api (Elixir) на генерацию PNG-карточки и
// wn8-calc (Fortran) на сам рейтинг, и отсылает результат обратно.
// Токен бота и WG application_id читаются из окружения — TELEGRAM_TOKEN
// и WG_APPLICATION_ID (см. .env.example в корне репо).

use std::process::Command;
use teloxide::prelude::*;
use teloxide::utils::command::BotCommands;

#[derive(BotCommands, Clone)]
#[command(rename_rule = "lowercase", description = "Команды blitz-babel:")]
enum Cmd {
    #[command(description = "показать статистику игрока")]
    Stats { nickname: String },
    #[command(description = "сгенерировать карточку статов (можно --lang=cobol)")]
    Card { nickname: String },
    #[command(description = "чем контрить класс/уровень техники: /advisor heavy 8")]
    Advisor { args: String },
    #[command(description = "справка")]
    Help,
}

#[tokio::main]
async fn main() {
    pretty_env_logger::init();
    log::info!("blitz-babel telegram bot starting");

    let bot = Bot::from_env(); // ждёт TELEGRAM_TOKEN в окружении

    Cmd::repl(bot, answer).await;
}

async fn answer(bot: Bot, msg: Message, cmd: Cmd) -> ResponseResult<()> {
    match cmd {
        Cmd::Help => {
            bot.send_message(msg.chat.id, Cmd::descriptions().to_string()).await?;
        }
        Cmd::Stats { nickname } => {
            match fetch_and_compute(&nickname).await {
                Ok(stats) => {
                    let text = format!(
                        "{nickname}\nбоёв: {battles}\nWN8: {wn8}\nвинрейт: {wr}%\nср. урон: {dmg}",
                        nickname = nickname,
                        battles = stats.battles,
                        wn8 = stats.wn8,
                        wr = stats.winrate,
                        dmg = stats.dmg
                    );
                    bot.send_message(msg.chat.id, text).await?;
                }
                Err(e) => {
                    bot.send_message(msg.chat.id, format!("не вышло: {e}")).await?;
                }
            }
        }
        Cmd::Card { nickname } => match fetch_and_compute(&nickname).await {
            Ok(stats) => match render_card(&stats).await {
                Ok(png_path) => {
                    let photo = teloxide::types::InputFile::file(&png_path);
                    bot.send_photo(msg.chat.id, photo).await?;
                }
                Err(e) => {
                    bot.send_message(msg.chat.id, format!("рендер не удался: {e}")).await?;
                }
            },
            Err(e) => {
                bot.send_message(msg.chat.id, format!("не вышло: {e}")).await?;
            }
        },
        Cmd::Advisor { args } => {
            let parts: Vec<&str> = args.split_whitespace().collect();
            if parts.len() != 2 {
                bot.send_message(msg.chat.id, "используй: /advisor <класс> <уровень>").await?;
            } else {
                match run_advisor(parts[0], parts[1]).await {
                    Ok(out) => {
                        bot.send_message(msg.chat.id, out).await?;
                    }
                    Err(e) => {
                        bot.send_message(msg.chat.id, format!("advisor упал: {e}")).await?;
                    }
                }
            }
        }
    }
    Ok(())
}

struct PlayerStats {
    battles: i64,
    wn8: i64,
    winrate: f64,
    dmg: f64,
}

// Реальный HTTP-запрос к WG Blitz API (api.wotblitz.eu/wotb/account/info/,
// нужен WG_APPLICATION_ID) — сеть в этой песочнице до api.wotblitz.eu не
// доходит, поэтому здесь оставлен маршрут вызова и понятная точка расширения;
// сама HTTP-часть — obvious reqwest::get с application_id в query, без
// экзотики, дописывается по месту разворачивания бота.
async fn fetch_and_compute(_nickname: &str) -> Result<PlayerStats, String> {
    Err("WG API интеграция — TODO: нужен WG_APPLICATION_ID и сеть до api.wotblitz.eu (см. docs/architecture.md)".into())
}

async fn render_card(stats: &PlayerStats) -> Result<String, String> {
    let core_api = std::env::var("CORE_API_SCRIPT")
        .unwrap_or_else(|_| "../../services/core-api/core_api.exs".to_string());
    let out = "/tmp/card.png".to_string();

    let output = Command::new("elixir")
        .arg(&core_api)
        .arg("card")
        .arg(stats.wn8.to_string())
        .arg((stats.winrate as i64).to_string())
        .arg((stats.dmg as i64).to_string())
        .arg(stats.battles.to_string())
        .arg(format!("--out={out}"))
        .output()
        .map_err(|e| e.to_string())?;

    if output.status.success() {
        Ok(out)
    } else {
        Err(String::from_utf8_lossy(&output.stderr).to_string())
    }
}

async fn run_advisor(class: &str, tier: &str) -> Result<String, String> {
    let advisor = std::env::var("ADVISOR_SCRIPT")
        .unwrap_or_else(|_| "../../services/tank-advisor/advisor.pl".to_string());

    let output = Command::new("swipl")
        .env("LANG", "C.UTF-8")
        .env("LC_ALL", "C.UTF-8")
        .args(["-g", "main", "-t", "halt", &advisor, "--", class, tier])
        .output()
        .map_err(|e| e.to_string())?;

    Ok(String::from_utf8_lossy(&output.stdout).to_string())
}
