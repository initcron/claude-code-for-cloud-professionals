import json
import urllib.request

from django.conf import settings
from django.http import JsonResponse

from orders.queue import publish


def checkout(request):
    order = json.loads(request.body)
    req = urllib.request.Request(settings.PAYMENT_GATEWAY_URL + "/charge", data=request.body, method="POST")
    with urllib.request.urlopen(req, timeout=10) as resp:
        payment = json.loads(resp.read())
    publish("order.confirmed", {"order_id": order["id"], "payment_id": payment["id"]})
    return JsonResponse({"status": "ok"})


def order_status(request, order_id):
    return JsonResponse({"order_id": order_id, "status": "unknown"})


def health(request):
    return JsonResponse({"ok": True})
