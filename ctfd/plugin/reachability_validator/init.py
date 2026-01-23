import os
import subprocess
from flask import Blueprint, jsonify
from CTFd.utils.decorators import admins_only

def load(app):
    # 1. Register a Blueprint for the plugin API
    reachability_bp = Blueprint('reachability', __name__)

    @reachability_bp.route('/admin/validate', methods=['GET'])
    @admins_only
    def validate_connectivity():
        # During manual testing, replace this with your Target IP
        # For the final version, this comes from Terraform via Env Var
        target_ip = os.environ.get("TARGET_IP", "127.0.0.1") 
        
        try:
            # -c 1: one packet, -W 1: 1 second timeout
            result = subprocess.run(
                ["ping", "-c", "1", "-W", "1", target_ip],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE
            )
            
            if result.returncode == 0:
                return jsonify({"status": "success", "message": f"Target {target_ip} is UP"})
            else:
                return jsonify({"status": "failure", "message": f"Target {target_ip} is DOWN"})
        except Exception as e:
            return jsonify({"status": "error", "message": str(e)})

    app.register_blueprint(reachability_bp)