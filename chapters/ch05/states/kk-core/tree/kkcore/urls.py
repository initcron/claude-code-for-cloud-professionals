from django.urls import path
from orders import views

urlpatterns = [
    path("checkout/", views.checkout),
    path("orders/<int:order_id>/", views.order_status),
    path("health/", views.health),
]
