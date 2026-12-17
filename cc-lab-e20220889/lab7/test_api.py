import requests

url = "https://npuejw16c3.execute-api.us-east-1.amazonaws.com/v1"

fruit = {
    "name": "Banana",
    "color": "Yellow",
    "flavor": "Sweet"
}

# Test POST
post = requests.post(f"{url}/fruit", json=fruit)
assert post.status_code == 200, post.text
print("POST: Passed")

# Test GET
get = requests.get(
    f"{url}/fruit/Banana",
    params={"color": "Yellow"}
)

assert get.status_code == 200, get.text

data = get.json()["Item"]

assert data["Name"]["S"] == "Banana"
assert data["Color"]["S"] == "Yellow"
assert data["Flavor"]["S"] == "Sweet"

print("GET: Passed")
print("All assertions passed!")