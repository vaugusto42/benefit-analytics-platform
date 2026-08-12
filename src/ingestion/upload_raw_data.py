from pathlib import Path
from botocore.exceptions import BotoCoreError, ClientError
from s3_client import get_s3_client


BUCKET_NAME = "benefit-analytics"
RAW_DATA_DIR = Path("data/raw")

DATASETS = [
    "clients",
    "users",
    "partners",
    "benefits",
    "events",
    "transactions",
]


def upload_dataset(s3, dataset_name):
    local_file = RAW_DATA_DIR / f"{dataset_name}.csv"

    if not local_file.exists():
        raise FileNotFoundError(
            f"Dataset not found: {local_file}"
        )

    s3_key = (
        f"raw/{dataset_name}/{dataset_name}.csv"
    )

    s3.upload_file(
        str(local_file),
        BUCKET_NAME,
        s3_key,
    )

    print(
        f"{dataset_name}: "
        f"{local_file} -> "
        f"s3://{BUCKET_NAME}/{s3_key}"
    )


def main():
    print("Uploading raw datasets to S3...\n")

    s3 = get_s3_client()

    try:
        for dataset in DATASETS:
            upload_dataset(
                s3,
                dataset,
            )

    except (BotoCoreError, ClientError) as exc:
        print(f"\nS3 upload failed: {exc}")
        raise

    print("\nUpload completed.")


if __name__ == "__main__":
    main()