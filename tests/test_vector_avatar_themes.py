import subprocess
import sys
import os

if __name__ == "__main__":
    test_path = os.path.join(os.path.dirname(__file__), "test_role_specific_avatars.py")
    res = subprocess.run([sys.executable, test_path])
    sys.exit(res.returncode)
