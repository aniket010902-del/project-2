############################

# S3 STATIC WEBSITE (SINGLE BUCKET)

############################



resource "aws_s3_bucket" "website" {

  bucket = var.bucket_name

}



# Recommended: keep ownership with bucket owner (avoids ACL issues)

resource "aws_s3_bucket_ownership_controls" "website" {

  bucket = aws_s3_bucket.website.id



  rule {

    object_ownership = "BucketOwnerPreferred"

  }

}



# Disable "Block Public Access" so website can be public

resource "aws_s3_bucket_public_access_block" "website" {

  bucket = aws_s3_bucket.website.id



  block_public_acls = false

  ignore_public_acls = false

  block_public_policy = false

  restrict_public_buckets = false

}



# Enable Static Website Hosting

resource "aws_s3_bucket_website_configuration" "website" {

  bucket = aws_s3_bucket.website.id



  index_document {

    suffix = "index.html"

  }



  error_document {

    key = "error.html"

  }

}



# Bucket policy to allow public read of objects

resource "aws_s3_bucket_policy" "public_read" {

  bucket = aws_s3_bucket.website.id



  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Sid = "PublicReadGetObject"

        Effect = "Allow"

        Principal = "*"

        Action = ["s3:GetObject"]

        Resource = ["${aws_s3_bucket.website.arn}/*"]

      }

    ]

  })



  depends_on = [aws_s3_bucket_public_access_block.website]

}



############################

# UPLOAD WEBSITE FILES

############################



resource "aws_s3_object" "index" {

  bucket = aws_s3_bucket.website.id

  key = "index.html"

  source = "${path.module}/website/index.html"

  content_type = "text/html"

}



resource "aws_s3_object" "error" {

  bucket = aws_s3_bucket.website.id

  key = "error.html"

  source = "${path.module}/website/error.html"

  content_type = "text/html"

}



############################

# OUTPUTS

############################



output "s3_bucket_name" {

  value = aws_s3_bucket.website.bucket

}



output "website_endpoint" {

  value = aws_s3_bucket_website_configuration.website.website_endpoint

}



output "website_url" {

  value = "http://${aws_s3_bucket_website_configuration.website.website_endpoint}"

}
