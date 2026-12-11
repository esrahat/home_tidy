"""Business logic.

`matcher` and `time_window` are pure functions over plain dataclasses, which
is what lets them be unit-tested without a database. `recommender` is the
only module here that touches a session, and `webhooks` the only one that
reaches the network.
"""
