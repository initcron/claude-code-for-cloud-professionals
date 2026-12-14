import json

import pika
from django.conf import settings


def publish(routing_key, body):
    conn = pika.BlockingConnection(pika.URLParameters(settings.BROKER_URL))
    ch = conn.channel()
    ch.basic_publish(exchange="orders", routing_key=routing_key, body=json.dumps(body))
    conn.close()


def consume_confirmations(callback):
    """Queue consumer: sends the confirmation SMS. Run by systemd (ops/app1/kk-worker.service)."""
    conn = pika.BlockingConnection(pika.URLParameters(settings.BROKER_URL))
    ch = conn.channel()
    ch.basic_consume(queue="order-confirmations", on_message_callback=callback, auto_ack=True)
    ch.start_consuming()
