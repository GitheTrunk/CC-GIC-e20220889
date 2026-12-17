# Cloud Lab 7 Submission — API Gateway and DynamoDB

| Item | Details |
|---|---|
| Student name | BUN Sengleang |
| Student ID | e20220889 |
| Learner Lab user name | BUN_SENGLEANG |
| Region | US East (N. Virginia) — `us-east-1` |
| Date completed | 17 December 2026 |

## 1. DynamoDB table

![Fruits table](images/01-dynamodb-table.png)

The `Fruits` table is Active. Its partition key is `Name` (String) and its sort key is `Color` (String).

## 2. Table items

![Items in the Fruits table](images/02-dynamodb-items.png)

The table contains Apple/Green, Apple/Red, and Lemon/Yellow records.

## 3. REST API resources

![API resources and methods](images/03-api-resources.png)

The `FruitsAPI` REST API exposes `POST /fruit` and `GET /fruit/{name}`.

## 4. GET mapping template

![GET mapping template](images/04-get-mapping-template.png)

The mapping template builds the DynamoDB `GetItem` request using the `name` path parameter and `color` query parameter.

## 5. POST /fruit

![POST request](images/05-post-request.png)

The POST client returned HTTP 200 and an empty JSON response (`{}`). The screenshot currently shows the successful POST result. **Before final submission, replace this evidence with one screenshot that also shows the request payload and the follow-up GET response, as required by the lab instructions.**

## 6. GET /fruit/{name}

![GET request](images/06-get-request.png)

The GET request returned HTTP 200 and the Mango item with Yellow color and Sweet flavor.

## 7. Stage and Invoke URL

![Stage v1](images/07-stage.png)

Stage: `v1`  
Invoke URL: `https://npuejw16c3.execute-api.us-east-1.amazonaws.com/v1`

## Scripts

- [populate_table.py](populate_table.py)
- [get_fruit.py](get_fruit.py)
- [add_fruit.py](add_fruit.py)

The Python scripts use the API Gateway Invoke URL above. `populate_table.py` uses the AWS SDK (`boto3`) and obtains credentials from the CloudShell environment or a local AWS CLI profile. No access keys or session tokens are stored in the scripts.

## Questions

1. **Why can `Apple / Red` and `Apple / Green` exist as separate DynamoDB items?**  
   DynamoDB uses a composite primary key made from the partition key (`Name`) and sort key (`Color`). The complete key combinations are different, so `Apple / Red` and `Apple / Green` are separate items even though they share the same partition-key value.

2. **Why does the API's GET method send a POST request to DynamoDB?**  
   The public API method is GET, but the AWS service integration calls DynamoDB's JSON service endpoint. DynamoDB actions such as `GetItem` are invoked using an HTTP POST request with the action identified by the `X-Amz-Target` header. The API Gateway method and the integration's HTTP method serve different purposes.

3. **What does a mapping template do?**  
   A mapping template transforms the incoming API request into the structure expected by the integrated AWS service. In the GET template, `$input.params('name')` reads the `{name}` path parameter and `$input.params('color')` reads the `color` query parameter. The template places both values under `Key`, with DynamoDB string attributes (`S`), and sets `TableName` to `Fruits`.

4. **What happens when `GET /fruit/Apple` is called without the `color` parameter? Why?**  
   The `color` query-string parameter is configured as required. If it is omitted, API Gateway rejects the request because it cannot build the complete composite key required by DynamoDB's `GetItem` action. The request must include a color, for example `?color=Red`.

5. **Give one advantage and one limit of direct API Gateway-to-DynamoDB integration.**  
   An advantage is that no application server or Lambda function needs to be maintained, reducing infrastructure and operational overhead. A limit is that business logic and request/response transformations are constrained by API Gateway mapping templates, making complex workflows harder to implement than in a dedicated application layer.

## Problems and how I solved them

The first POST test returned HTTP 500 because the Action name contained an accidental tab character before `PutItem`, which made the signed DynamoDB request URL invalid. I corrected the Action name to exactly `PutItem`, saved the integration request, redeployed the API, and tested again. The POST request then returned HTTP 200. The GET request also returned HTTP 200 and the expected item.

## AI note

A suggestion was to add assertions that check the returned fruit's name, color, and flavor rather than checking only the HTTP status. I verified the suggestion by running the client scripts against the deployed API and confirming that the response data matched the expected DynamoDB item.

## Clean up

- [x] `FruitsAPI` deleted.
- [x] `Fruits` table deleted.

The API and table are intentionally left in place until all required evidence has been captured and the submission has been checked.
