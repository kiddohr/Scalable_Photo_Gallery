resource "aws_s3_bucket" "photos" {
  bucket = "photo-gallery-${random_id.bucket_id.hex}"

  tags = {
    Name = "photo-gallery-bucket"
  }
}

resource "random_id" "bucket_id" {
  byte_length = 4
}

resource "aws_s3_bucket_public_access_block" "block_public" {
  bucket = aws_s3_bucket.photos.id

  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}

