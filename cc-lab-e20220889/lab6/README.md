# Cloud Lab 6 — S3 Events with AWS Lambda

## Student information

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** BUN_SENGLEANG
- **Bucket name:** `my-bucket-638252938850`
- **Date completed:** 14 December 2026

## Files sorted by type

I uploaded one CSV file, one JSON file, and `hello.txt`. The Lambda function sorted them into the `csv/`, `json/`, and `txt/` folders.

![Uploaded file moved into its type folder](images/01-s3-organized.png)

## CloudWatch logs

![CloudWatch log events showing the file counts](images/02-cloudwatch-logs.png)

## Function code

The function code is in [lambda_function.py](lambda_function.py). It reads the S3 event, copies the uploaded file into a folder named for its extension, deletes the original, counts files by folder, and prints the counts to CloudWatch Logs.

## Questions

### 1. What happens after I click Upload?

1. Amazon S3 stores the uploaded object and generates a PUT event.
2. The S3 event notification invokes the `educative-lambda-function` Lambda function.
3. AWS Lambda runs the Python code using its execution role.
4. The function sorts the object in S3, counts the files, and prints the counts.
5. Amazon CloudWatch Logs stores the function's output so it can be viewed.

The services involved are Amazon S3, AWS Lambda, and Amazon CloudWatch Logs. IAM provides the execution role and its permissions.

### 2. Why use PUT events instead of All object create events?

PUT matches the upload operation used in this lab. All object create events also includes other creation methods, such as copying an object or completing a multipart upload, and could invoke the function for those operations too.

### 3. Which two permissions does `LabRole` need?

1. **S3 access:** permissions to read, list, write/copy, and delete objects (`s3:GetObject`, `s3:ListBucket`, `s3:PutObject`, and `s3:DeleteObject`).
2. **CloudWatch Logs access:** permissions to create log groups and streams and publish log events (`logs:CreateLogGroup`, `logs:CreateLogStream`, and `logs:PutLogEvents`).

### 4. Who runs the code, and what do you pay for?

AWS Lambda runs the code when S3 invokes it; there is no server to start or stop. Charges are mainly based on Lambda requests and execution duration. S3 storage and requests, and CloudWatch Logs ingestion and storage, may also incur charges.

## Clean up

- [x] Lambda function deleted.
- [x] S3 bucket emptied and deleted.
