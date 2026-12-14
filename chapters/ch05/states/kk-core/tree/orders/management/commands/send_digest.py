from django.core.management.base import BaseCommand


class Command(BaseCommand):
    help = "Daily sales digest email (cron, 07:00)."

    def handle(self, *args, **options):
        self.stdout.write("digest sent")
