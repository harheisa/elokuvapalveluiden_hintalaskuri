from flask import Flask, jsonify
import json
import os

app = Flask(__name__)

# Reitti, joka hakee datan json-tiedostosta
@app.route('/api/services', methods=['GET'])
def get_services():
    try:
        with open('services.json', 'r') as f:
            data = json.load(f)
        return jsonify(data)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
