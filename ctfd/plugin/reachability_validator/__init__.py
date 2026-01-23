from flask import Blueprint, jsonify
import os
import socket
import json

def load(app):
    reachability_bp = Blueprint('reachability', __name__)

    @reachability_bp.route('/admin/validate', methods=['GET'])
    def validate():
        # 1. Locate the config.json file created by Jenkins
        # It should be in the same folder as this __init__.py file
        config_path = os.path.join(os.path.dirname(__file__), 'config.json')
        
        target = "0.0.0.0" # Default fallback
        
        # 2. Try to read the IP from the file
        try:
            if os.path.exists(config_path):
                with open(config_path, 'r') as f:
                    data = json.load(f)
                    target = data.get("vulnerable_instance_ip", "0.0.0.0")
            else:
                return jsonify({"status": "fail", "message": "Config file missing. Did Jenkins run?"}), 500
        except Exception as e:
            return jsonify({"status": "error", "message": f"Error reading config: {str(e)}"}), 500

        # 3. Perform the connection test
        try:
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
    print("[*] Reachability Plugin: Loaded and reading from config.json")