package commands

import (
	"fmt"
	"github.com/fatih/color"
	"github.com/joho/godotenv"
	"github.com/ostafen/clover"
	"log"
	"main/exchanges/mexc"
	"os"
	"strings"
	"time"
	"main/tools"
)

type ExchangeClient interface {
	CheckConnection()
	GetBalanceUSD() float64
	GetLastPriceBTC() float64
	SetBaseURL(url string)
	CreateOrder(side, price, quantity string) ([]byte, error)
	GetOrderById(id string) ([]byte, error)
	IsFilled(id string) (bool, error)
	CancelOrder(orderID string) ([]byte, error)
	GetOpenOrders() ([]byte, error)
}

const ConfigFilename = "bot.conf"

func MainMiddleware() {
	color.Blue("Checking subscription before...")

	email := os.Getenv("EMAIL")
	if email == "" {
		color.Red("You need to set EMAIL in bot.conf")
		os.Exit(1)
	}

	if email != "justkeepbitcoin@gmail.com" {
		if !tools.HasGumroadSubscription(email) {
			color.Red("🚫 Aucune souscription Gumroad trouvée pour cet email.")
			os.Exit(1)
		}
	} else {
		color.Green("✅ Email de test détecté, vérification bypassée.")
	}

	color.Green("✅ Subscription OK")
	fmt.Println("")
}

func CreateConfigFileIfNotExists() {
	if _, err := os.Stat(ConfigFilename); os.IsNotExist(err) {
		content := []byte(
			"EXCHANGE=\n\n" +
				"MEXC_API_KEY=\nMEXC_SECRET_KEY=\n\n" +
				"BUY_OFFSET=-1000\nSELL_OFFSET=1000\n\n" +
				"PERCENT=6\n\n" +
				"AUTO_INTERVAL_NEW=60\nAUTO_INTERVAL_UPDATE=10\n" +
				"TELEGRAM=1\nTELEGRAM_BOT_TOKEN=\nTELEGRAM_CHAT_ID=",
		)
		err := os.WriteFile(ConfigFilename, content, 0644)
		if err != nil {
			log.Fatal(err)
		}
		color.Green("Config file created: " + ConfigFilename)
	}
}

func LoadDotEnv() {
	err := godotenv.Load(ConfigFilename)
	if err != nil {
		log.Fatal("Error loading bot.conf")
	}
}

func GetClientByExchange(exchangeArg ...string) ExchangeClient {
	var ex string
	if len(exchangeArg) > 0 {
		ex = exchangeArg[0]
	} else {
		ex = os.Getenv("EXCHANGE")
	}
	ex = strings.ToUpper(ex)

	var client ExchangeClient

	switch ex {
	case "MEXC":
		client = mexc.NewClient()
		client.SetBaseURL("https://api.mexc.co")
	default:
		fmt.Println("Unsupported exchange:", ex)
		os.Exit(0)
	}

	return client
}

func Log(message string) {
	logDir := "logs"

	if _, err := os.Stat(logDir); os.IsNotExist(err) {
		err := os.Mkdir(logDir, 0755)
		if err != nil {
			log.Fatal(err)
		}
	}

	logFilename := logDir + "/logs_" + time.Now().Format("2006-01-02") + ".log"
	logFile, err := os.OpenFile(logFilename, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0644)
	if err == nil {
		log.SetOutput(logFile)
	}

	log.Println(message)
}

func CalcAbsoluteGainByCycle(cycle *clover.Document) float64 {
	quantity, _ := cycle.Get("quantity").(float64)
	buyPrice, _ := cycle.Get("buyPrice").(float64)
	sellPrice, _ := cycle.Get("sellPrice").(float64)

	buyTotal := quantity * buyPrice
	sellTotal := quantity * sellPrice
	gain := sellTotal - buyTotal

	return gain
}
