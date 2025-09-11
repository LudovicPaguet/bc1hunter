package tools

import (
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"os"
)

func HasGumroadSubscription(email string) bool {
	authToken := os.Getenv("GUMROAD_API_TOKEN")     
	productId := os.Getenv("GUMROAD_PRODUCT_ID")   

	if authToken == "" || productId == "" {
		fmt.Println("❌ Token ou product ID manquant.")
		return false
	}

	encodedEmail := url.QueryEscape(email)
	apiUrl := fmt.Sprintf("https://api.gumroad.com/v2/sales?email=%s&product_id=%s", encodedEmail, productId)

	req, err := http.NewRequest("GET", apiUrl, nil)
	if err != nil {
		fmt.Println("❌ Erreur lors de la création de la requête :", err)
		return false
	}

	req.Header.Set("Authorization", "Bearer "+authToken)

	client := &http.Client{}
	resp, err := client.Do(req)
	if err != nil {
		fmt.Println("❌ Erreur d’appel API :", err)
		return false
	}
	defer resp.Body.Close()

	if resp.StatusCode != 200 {
		fmt.Printf("❌ Statut HTTP %d reçu\n", resp.StatusCode)
		return false
	}

	var result map[string]interface{}
	if err := json.NewDecoder(resp.Body).Decode(&result); err != nil {
		fmt.Println("❌ Erreur de parsing JSON :", err)
		return false
	}

	sales, ok := result["sales"].([]interface{})
	return ok && len(sales) > 0
}
 