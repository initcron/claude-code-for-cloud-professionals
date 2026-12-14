import os

SECRET_KEY = os.environ.get("DJANGO_SECRET_KEY", "change-me")
DEBUG = False
INSTALLED_APPS = ["django.contrib.contenttypes", "orders"]
ROOT_URLCONF = "kkcore.urls"

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.mysql",
        "NAME": "kirana",
        "HOST": os.environ.get("DB_HOST", "db1.internal"),
        "USER": os.environ.get("DB_USER", "kk"),
        "PASSWORD": os.environ.get("DB_PASSWORD", ""),
    }
}

# Order confirmations go through RabbitMQ.
BROKER_URL = os.environ.get("BROKER_URL", "amqp://kk@mq1.internal:5672//")
PAYMENT_GATEWAY_URL = os.environ.get("PAYMENT_GATEWAY_URL", "https://api.payments.example/v2")
SMS_API_URL = "https://sms.example/send"
