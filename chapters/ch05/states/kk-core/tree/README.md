# kk-core

TODO: write this properly

Order system for KiranaKart. A Django app with a worker.
Run it with python manage.py runserver, settings in kkcore/settings.py.
The worker is started by systemd on app1, see ops/ for exports.
Database is MySQL on db1, host name from DB_HOST.
Orders come in through orders/views.py and go on a queue.
Nobody remembers who set up the nightly cron job.
Last edited three years ago.
