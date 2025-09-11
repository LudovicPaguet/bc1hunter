package main

import (
	"fmt"
	"github.com/ostafen/clover"
	"main/commands"
	"main/database"
	"os"
	"slices"
	"main/tools"
)

func menu() {
	fmt.Println("")
	fmt.Println("Bc1hunter - BOT SPOT - v1 - beta")
	fmt.Println("")
	fmt.Println("--new			-n		Start new cycle")
	fmt.Println("--update		-u		Update running cycles")
	fmt.Println("--server		-s		Start local server")
	fmt.Println("--cancel		-c		Cancel cycle by id - Example: -c 123")
	fmt.Println("--auto			-a		Mode auto")
	fmt.Println("--clear 		-cl		Clear range (start end) - Example: -cl 12 36")
	fmt.Println("--export		-e		Export CSV file")
	fmt.Println("")
}

func initialize() error {
	commands.CreateConfigFileIfNotExists()
	commands.LoadDotEnv()

	_, err := database.InitDatabase()
	email := os.Getenv("EMAIL")
	if email != "justkeepbitcoin@gmail.com" {
		if !tools.HasGumroadSubscription(email) {
			fmt.Println("🚫 Aucune souscription Gumroad trouvée pour cet email.")
			os.Exit(1)
		}
	} else {
		fmt.Println("✅ Email de test détecté, vérification bypassée.")
	}
	
	if err != nil {
		panic(err)
	}

	return nil
}

func main() {
	err := initialize()
	if err != nil {
		panic("Error initializing database: %v")
	}

	// Ensure database is closed when program exits
	defer func() {
		if err := database.CloseDatabase(); err != nil {
			fmt.Printf("Error closing database: %v\n", err)
		}
	}()

	args := os.Args[1:]

	actions := map[string]func(){
		"--new":    commands.New,
		"-n":       commands.New,
		"--update": commands.Update,
		"-u":       commands.Update,
		"--server": commands.Server,
		"-s":       commands.Server,
		"--cancel": commands.Cancel,
		"-c":       commands.Cancel,
		"--auto":   commands.Auto,
		"-a":       commands.Auto,
		"--clear":  commands.Clear,
		"-cl":      commands.Clear,
		"--export": func() { commands.Export(true) },
		"-e":       func() { commands.Export(true) },
	}

	for key, action := range actions {
		if slices.Contains(args, key) {
			action()
			return
		}
	}

	menu()
}
