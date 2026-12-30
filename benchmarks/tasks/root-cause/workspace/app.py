import config

settings = config.load("app.conf")
print(f"Connecting to {settings['db_url']} as {settings['user']}")
