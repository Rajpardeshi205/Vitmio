# Vitmio store
React (Vite) + Express + MariaDB (RDS) + S3 + Razorpay

## Run locally
1. `cp .env.example .env` and fill it in (Razorpay test keys, S3 bucket).
2. `docker compose up --build`, then open http://localhost:8080

## Upload a product image to S3
    curl -H "x-api-key: YOUR_ADMIN_KEY" -F "image=@cream.png" http://localhost:8080/api/products/1/image

## Use RDS
1. Create a MariaDB RDS instance in private subnets; allow port 3306 only from the app security group.
2. Load tables: `mariadb -h RDS_ENDPOINT -u admin -p --ssl < database/schema.sql`
3. Create the app user:
       CREATE USER 'vitmio'@'%' IDENTIFIED BY 'strong-password';
       GRANT SELECT, INSERT, UPDATE ON vitmio.* TO 'vitmio'@'%';
4. Set DB_HOST, DB_PASSWORD in .env. For TLS, mount the RDS CA bundle and set DB_CA.
5. The compose `db` service is for local use; remove it (and `depends_on`) on AWS.

## S3
Keep the bucket private (the API returns temporary image links). On EC2, give the instance role s3:GetObject and s3:PutObject on `arn:aws:s3:::BUCKET/products/*`.

## Payment
In Razorpay, add a webhook to https://YOUR_DOMAIN/api/webhook for `order.paid`. Use HTTPS in production.

## Before going live
Set real prices and stock. Stock is reduced on payment, not reserved. Add policy pages, order emails and rate limiting.

## Push to Git
    git init && git add . && git commit -m "Vitmio store"
    git branch -M main && git remote add origin REPO_URL && git push -u origin main
