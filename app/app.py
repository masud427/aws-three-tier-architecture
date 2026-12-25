import os
import json
import boto3
import psycopg2
from flask import Flask, jsonify

app = Flask(__name__)

def get_db_connection():
    client = boto3.client(
        "secretsmanager",
        region_name="eu-central-1"
    )

    response = client.get_secret_value(
        SecretId=os.environ["DB_SECRET_ARN"]
    )

    secret = json.loads(response["SecretString"])

    return psycopg2.connect(
        host=os.environ["DB_HOST"],
        database="postgres",
        user=secret["username"],
        password=secret["password"],
        port=5432,
        sslmode="require",
        connect_timeout=5
    )


@app.route("/")
def home():
    return jsonify({
        "message": "AWS Three-Tier Architecture",
        "status": "running"
    })


@app.route("/health")
def health():
    return jsonify({"status": "healthy"})


@app.route("/tasks")
def tasks():
    conn = get_db_connection()

    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "SELECT id, title, completed FROM tasks"
            )
            rows = cursor.fetchall()

        return jsonify([
            {
                "id": row[0],
                "title": row[1],
                "completed": row[2]
            }
            for row in rows
        ])
    finally:
        conn.close()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
