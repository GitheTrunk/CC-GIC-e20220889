import json
import requests

url = 'https://npuejw16c3.execute-api.us-east-1.amazonaws.com/v1'

fruit = 'Mango'
color = 'Yellow'

final_url = f'{url}/fruit/{fruit}'

response = requests.get(
    final_url,
    params={'color': color}
)

print("GET Status:", response.status_code)
print(json.dumps(response.json(), indent=4))