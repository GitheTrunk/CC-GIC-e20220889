# Cloud Lab 3 Challenge — Secure S3 Bucket

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** `BUN_SENGLEANG`
- **AWS Region:** US East (N. Virginia) (`us-east-1`)
- **Bucket name:** `clab-datastore-e20220889`
- **Date completed:** 26 December 2026

## 1. Bucket

![S3 bucket contents](images/01-bucket-objects.png)

The bucket name starts with `clab-datastore` and is in `us-east-1`. The screenshot shows `private.txt` at the bucket root and the `public/` prefix.

## 2. Object ownership

The required screenshot for **Bucket owner preferred** ownership with **ACLs enabled** was not included in the provided evidence. Add `images/02-object-ownership.png` after capturing the S3 **Permissions → Object Ownership** page.

## 3. Public access policy

### Bucket policy

![Bucket policy](images/02-bucket-policy.png)

The policy file is [`bucket-policy.json`](bucket-policy.json). Its `Resource` value ends in `/public/*`, so the public read grant applies only to objects under the `public/` prefix.

### Public object test

![Public index page loaded from its object URL](images/03-public-object-access.png)

The `public/index.html` object loaded from its S3 object URL.

### Private object test

![Private object request denied](images/04-private-object-denied.png)

The root-level `private.txt` request returned `AccessDenied`.

## 4. Versioning

![Bucket versioning enabled](images/05-versioning-enabled.png)

Bucket versioning is enabled.

## 5. Lifecycle rule

![Lifecycle rule](images/06-lifecycle-rule.png)

The enabled `transition-noncurrent-versions` rule applies to all objects and transitions noncurrent versions to S3 Standard-IA after 30 days. It retains zero newest noncurrent versions.

## Questions

1. **Why turn off parts of Block Public Access, and why do objects outside `public/` remain safe?**  
   Block Public Access can prevent the bucket policy from granting public reads, so the relevant bucket-level blocks had to be disabled for the public content test. The policy grants `s3:GetObject` only for `arn:aws:s3:::clab-datastore-e20220889/public/*`. In my test, the root-level `private.txt` object returned `AccessDenied`.

2. **What is a noncurrent version? Give an example from your test.**  
   A noncurrent version is an older saved version of an object after a newer version is uploaded to the same key. The version-history screenshot shows `private.txt` with one current version; I did not upload a replacement, so the evidence does not show a noncurrent version from my test.

   ![Object version history](images/07-object-version-history-recommended.png)

3. **Why move noncurrent versions to S3 Standard-IA instead of deleting them?**  
   Standard-IA lowers storage cost for versions that are accessed infrequently while keeping them available if an older version needs to be recovered. Deleting the versions would remove that recovery history.

## Clean up

- [x] Confirm that all versions were removed and the S3 bucket was deleted.
