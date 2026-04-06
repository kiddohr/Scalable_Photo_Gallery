from flask import Flask, request
import boto3
import os

app = Flask(__name__)
s3 = boto3.client("s3")

BUCKET = os.environ.get("S3_BUCKET")

@app.route("/")
def home():
    return "Photo Gallery Backend Running"

@app.route("/upload", methods=["POST"])
def upload():
    file = request.files["file"]
    key = f"originals/{file.filename}"
    s3.upload_fileobj(file, BUCKET, key)
    return {"message": "Upload successful"}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
