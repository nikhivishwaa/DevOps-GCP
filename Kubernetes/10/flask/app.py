from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return "Hello from Flask on Kubernetes!"

@app.route("/bug")
def bug():
    lst = []
    while True:
        lst.append(1)
    return "This is a simple bug route!"

@app.route("/health")
def health():
    return jsonify(status=" app.py is healthy")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
