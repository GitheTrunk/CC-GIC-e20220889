# Cloud Lab 3 Challenge — Secure S3 Bucket

- **Student name:** BUN Sengleang
- **Student ID:** e20220889
- **Learner Lab user name:** `BUN_SENGLEANG`
- **AWS Region:** US East (N. Virginia) (`us-east-1`)
- **Bucket name:** `clab-datastore-e20220889`
- **Date completed:** 26 December 2026

## 1. Bucket

![S3 bucket and its objects](images/01-bucket.png)

The bucket is named `clab-datastore-e20220889` and contains the `public/` prefix and root-level `private.txt` object.

## 2. Object ownership

![Bucket owner preferred ownership with ACLs enabled](images/02-object-ownership.png)

Object Ownership is set to **Bucket owner preferred**, and ACLs are enabled.

## 3. Public access policy

### Bucket policy

![Bucket policy granting public read only to public objects](images/03a-bucket-policy.png)

The policy is also included in [`bucket-policy.json`](bucket-policy.json). Its `Resource` value ends with `/public/*`, limiting the public `s3:GetObject` permission to objects under the `public/` prefix.

### Public object test

![Public index page](images/03b-public-object.png)

The `public/index.html` page loaded from its S3 object URL:

`https://clab-datastore-e20220889.s3.us-east-1.amazonaws.com/public/index.html`

The object URL uses the bucket's `us-east-1` regional S3 endpoint.

## 4. Versioning

![Bucket versioning enabled](images/04-versioning.png)

Bucket versioning is enabled.

## 5. Lifecycle rule

![Lifecycle rule for noncurrent versions](images/05-lifecycle.png)

The enabled `transition-noncurrent-versions` rule applies to the entire bucket. After 30 days, noncurrent versions transition to S3 Standard-IA; zero newest noncurrent versions are retained.

## Questions

1. **Why turn off parts of Block Public Access, and why do objects outside `public/` remain safe?**  
   Block Public Access can prevent the bucket policy from granting public reads, so the relevant bucket-level blocks had to be disabled for the public content test. The policy grants `s3:GetObject` only for `arn:aws:s3:::clab-datastore-e20220889/public/*`. The root-level `private.txt` test returned `AccessDenied`.

2. **What is a noncurrent version? Give an example from your test.**  
   A noncurrent version is an older saved version of an object after a newer version is uploaded to the same key. The additional version-history screenshot shows `private.txt` with one current version. I did not upload a replacement, so the evidence does not show a noncurrent version from my test.

   ![Recommended additional evidence: object version history](images/06-object-version-history-recommended.png)

3. **Why move noncurrent versions to S3 Standard-IA instead of deleting them?**  
   Standard-IA reduces storage cost for versions that are accessed infrequently while keeping them available for recovery. Deleting the versions would remove that recovery history.

## Clean up

- [x] Confirm that all object versions were removed and the S3 bucket was deleted.
