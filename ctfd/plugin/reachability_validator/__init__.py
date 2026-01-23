from flask import Blueprint, jsonify
import os
import socket

def load(app):
    reachability_bp = Blueprint('reachability', __name__)

    @reachability_bp.route('/admin/validate', methods=['GET'])
    def validate():
        target = os.environ.get("TARGET_IP", "0.0.0.0")
        
        try:
            # We try to connect to port 22 (SSH) since it's a Linux machine
            # We set a 3-second timeout so it doesn't hang
            socket.setdefaulttimeout(3)
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            s.connect((target, 22))
            s.close()
            status = "success"
            msg = f"Connection successful! {target} is reachable on port 22."
        except Exception as e:
            status = "fail"
            msg = f"Connection failed to {target}. Reason: {str(e)}"

        return jsonify({
            "status": status,
            "message": msg,
            "target_ip": target
        })

    app.register_blueprint(reachability_bp)
    print("[*] Reachability Plugin: Socket-based validator loaded.")