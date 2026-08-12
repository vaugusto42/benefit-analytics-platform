from pathlib import Path
from botocore.exceptions import BotoCoreError, ClientError
from s3_client import get_s3_client

BUCKET_NAME = "benefit-analytics"
LOCAL_FILE = Path("test_s3.txt")
S3_KEY = "test/python_test.txt"


def upload_test_file():
    if not LOCAL_FILE.exists():
        raise FileNotFoundError(
            f"Local file not found: {LOCAL_FILE}"
        )

    s3 = get_s3_client()

    try:
        s3.upload_file(
            str(LOCAL_FILE),
            BUCKET_NAME,
            S3_KEY,
        )

    except (BotoCoreError, ClientError) as exc:
        print(f"S3 upload failed: {exc}")
        raise

    print(
        f"Upload completed: "
        f"s3://{BUCKET_NAME}/{S3_KEY}"
    )


if __name__ == "__main__":
    upload_test_file()