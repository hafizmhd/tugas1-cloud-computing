import os, time, requests, pymysql

LAT = os.getenv("LATITUDE", "-7.289")
LON = os.getenv("LONGITUDE", "112.7987")
TZ  = os.getenv("TZ_NAME", "Asia/Bangkok")
API = (f"https://api.open-meteo.com/v1/forecast"
       f"?latitude={LAT}&longitude={LON}"
       f"&hourly=temperature_2m,weather_code,precipitation_probability,is_day"
       f"&forecast_days=3&timezone={TZ.replace('/','%2F')}")

DB_HOST = os.getenv("DB_HOST")
DB_USER = os.getenv("DB_USER")
DB_PASS = os.getenv("DB_PASS")
DB_NAME = os.getenv("DB_NAME")
DELAY   = int(os.getenv("DELAY", "1800"))

def connect(db=None):
    return pymysql.connect(host=DB_HOST, user=DB_USER, password=DB_PASS,
                           database=db, autocommit=True, connect_timeout=5)

def fetch_json():
    r = requests.get(API, timeout=20)
    r.raise_for_status()
    return r.json()

def upsert(data):
    H = data["hourly"]
    rows = []
    for t, temp, code, prob, day in zip(H["time"], H["temperature_2m"], H["weather_code"], H["precipitation_probability"], H["is_day"]):
        ts = t.replace("T", " ")
        rows.append((ts, temp, code, prob, day))

    sql = """
      INSERT INTO weather_hourly (time, temperature_2m, weather_code, precipitation_probability, is_day)
      VALUES (%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE
        temperature_2m=VALUES(temperature_2m),
        weather_code=VALUES(weather_code),
        precipitation_probability=VALUES(precipitation_probability),
	is_day=VALUES(is_day)
    """
    with connect(DB_NAME).cursor() as c:
        c.executemany(sql, rows)

def main():
    connect(DB_NAME)
    while True:
        try:
            data = fetch_json()
            upsert(data)
            print("Upserted hourly weather rows.")
        except Exception as e:
            print("Error:", e)
        time.sleep(DELAY)

if __name__ == "__main__":
    main()
