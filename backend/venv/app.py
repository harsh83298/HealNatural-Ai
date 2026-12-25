from flask import Flask, request, jsonify
from flask_cors import CORS
from pymongo import MongoClient
import bcrypt
from datetime import datetime
import logging

# ---------------- LOGGING ----------------
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# ---------------- APP ----------------
app = Flask(__name__)
CORS(app)

# ---------------- MONGODB ----------------
MONGO_URI = "mongodb+srv://sarweshchopade_db_user:Svc#9028@cluster0.p0dhnoz.mongodb.net/HealthCare?retryWrites=true&w=majority"
client = MongoClient(MONGO_URI)
db = client["HealthCare"]
users = db["users"]   # collection

# ---------------- SIGNUP ----------------
@app.route("/signup", methods=["POST"])
def signup():
    data = request.get_json()

    required = ["username", "email", "password", "dob", "gender"]
    for field in required:
        if field not in data:
            return jsonify({"success": False, "message": f"{field} required"}), 400

    # Check existing user
    if users.find_one({"$or": [
        {"username": data["username"]},
        {"email": data["email"]}
    ]}):
        return jsonify({"success": False, "message": "User already exists"}), 409

    hashed_pw = bcrypt.hashpw(
        data["password"].encode("utf-8"),
        bcrypt.gensalt()
    )

    user = {
        "username": data["username"],
        "email": data["email"],
        "password": hashed_pw,
        "dob": data["dob"],
        "gender": data["gender"],
        "created_at": datetime.utcnow()
    }

    users.insert_one(user)

    return jsonify({
        "success": True,
        "message": "User registered successfully"
    }), 201

# ---------------- LOGIN ----------------
@app.route("/login", methods=["POST"])
def login():
    data = request.get_json()

    if not data or "username" not in data or "password" not in data:
        return jsonify({"success": False, "message": "Username & password required"}), 400

    user = users.find_one({"username": data["username"]})

    if not user:
        return jsonify({"success": False, "message": "Invalid credentials"}), 401

    if bcrypt.checkpw(
        data["password"].encode("utf-8"),
        user["password"]
    ):
        return jsonify({
            "success": True,
            "message": "Login successful",
            "user": {
                "username": user["username"],
                "email": user["email"]
            }
        }), 200

    return jsonify({"success": False, "message": "Invalid credentials"}), 401

# ---------------- RUN ----------------
if __name__ == "__main__":
    app.run(debug=True)
