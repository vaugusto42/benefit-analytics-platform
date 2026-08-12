import boto3

def get_s3_client():
    """
    Creates and returns an authenticated AWS S3 Client.

    Credentials are resolved automatically by boto3
    from the local AWS config
    
    """
    return boto3.client("s3")
