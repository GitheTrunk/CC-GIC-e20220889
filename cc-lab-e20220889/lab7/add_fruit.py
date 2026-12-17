import requests
import json

url = "https://npuejw16c3.execute-api.us-east-1.amazonaws.com/v1/fruit"

fruit = {
    "name": "Mango",
    "color": "Yellow",
    "flavor": "Sweet"
}

response = requests.post(url, json=fruit)

print("POST Status:", response.status_code)
print("POST Response:", json.dumps(response.json(), indent=4))

assert response.status_code == 200, "POST request failed!"

print("Fruit added successfully!")
