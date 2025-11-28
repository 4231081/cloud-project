resource "aws_s3_bucket" "static_files" {
  bucket_prefix = "my-ecommerce-static-"
}

resource "aws_s3_bucket_public_access_block" "static_files" {
  bucket = aws_s3_bucket.static_files.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "uploads_folder" {
  bucket = aws_s3_bucket.static_files.id
  key    = "uploads/"
}
