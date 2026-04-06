resource "aws_lambda_function" "thumbnail" {
  function_name = "photo-gallery-thumbnail-generator"
  role = aws_iam_role.lambda_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.11"
  timeout = 30

  filename = "../lambda.zip"
  source_code_hash = filebase64sha256("../lambda.zip")

  environment {
    variables = {
        BUCKET = aws_s3_bucket.photos.bucket
    }
  }
}

resource "aws_lambda_permission" "allow_s3" {
  statement_id = "AllowS3Invoke"
  action = "lambda:InvokeFunction"
  function_name = aws_lambda_function.thumbnail.function_name
  principal = "s3.amazonaws.com"
  source_arn = aws_s3_bucket.photos.arn
}

resource "aws_s3_bucket_notification" "trigger_lambda" {
  bucket = aws_s3_bucket.photos.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.thumbnail.arn
    events = ["s3:ObjectCreated:*"]
    filter_prefix = "originals/"
  }
  depends_on = [ aws_lambda_permission.allow_s3 ]
}