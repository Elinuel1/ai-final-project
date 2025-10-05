import os
import boto3
from botocore.exceptions import ClientError

def upload_files_to_s3(folder_path, bucket_name, prefix=""):
    # Initialize S3 client
    s3_client = boto3.client('s3')

    # Check if the folder exists
    if not os.path.exists(folder_path):
        print(f"Error: The folder '{folder_path}' does not exist.")
        return

    # Walk through the directory
    for root, dirs, files in os.walk(folder_path):
        for filename in files:
            local_path = os.path.join(root, filename)
            
            # Calculate relative path for S3 key
            relative_path = os.path.relpath(local_path, folder_path)
            s3_key = os.path.join(prefix, relative_path).replace("\\", "/")

            try:
                # Upload the file to S3
                s3_client.upload_file(local_path, bucket_name, s3_key)
                print(f"✅ Successfully uploaded {relative_path} to {bucket_name}/{s3_key}")
            except ClientError as e:
                print(f"❌ Error uploading {relative_path}: {e}")

if __name__ == "__main__":
    # Use environment variables if available, otherwise defaults
    folder_path = os.environ.get("FOLDER_PATH", "/mnt/c/Users/Eli/Desktop/resumes")
    bucket_name = os.environ.get("BUCKET_NAME", "eli093-bedrock-kb-629843009214")
    prefix = os.environ.get("S3_PREFIX", "resumes")

    print(f"📂 Uploading from: {folder_path}")
    print(f"🪣 Bucket: {bucket_name}")
    print(f"📌 Prefix: {prefix}")

    upload_files_to_s3(folder_path, bucket_name, prefix)
