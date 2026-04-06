import os
import io
import logging
import boto3
from PIL import Image

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")

BUCKET = os.environ.get("BUCKET")
THUMB_SIZE = (300, 300)

def lambda_handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = record["s3"]["object"]["key"]

        # Safety: only process originals
        if not key.startswith("originals/"):
            logger.info(f"Skipping non-original object: {key}")
            continue

        try:
            # Download original
            response = s3.get_object(Bucket=bucket, Key=key)
            image_bytes = response["Body"].read()

            img = Image.open(io.BytesIO(image_bytes))
            img.thumbnail(THUMB_SIZE)

            # Prepare thumbnail key
            filename = os.path.basename(key)
            thumb_key = f"thumbnails/{filename}"

            # Save thumbnail to buffer
            buffer = io.BytesIO()
            img.save(buffer, format=img.format)
            buffer.seek(0)

            # Upload thumbnail
            s3.put_object(
                Bucket=bucket,
                Key=thumb_key,
                Body=buffer,
                ContentType=response.get("ContentType", "image/jpeg")
            )

            logger.info(f"Thumbnail created: {thumb_key}")

        except Exception as e:
            logger.error(f"Error processing {key}: {e}")
            raise
