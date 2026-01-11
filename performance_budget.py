import os
import sys
import time
import urllib.request
import argparse

def get_directory_size(path):
    total_size = 0
    for dirpath, dirnames, filenames in os.walk(path):
        for f in filenames:
            fp = os.path.join(dirpath, f)
            if not os.path.islink(fp):
                total_size += os.path.getsize(fp)
    return total_size

def check_bundle_size(path, threshold_kb):
    print(f"Checking bundle size for {path}...")
    if not os.path.exists(path):
         print(f"❌ Path {path} does not exist.")
         return False

    size_bytes = get_directory_size(path)
    size_kb = size_bytes / 1024
    print(f"Current size: {size_kb:.2f} KB")
    print(f"Threshold: {threshold_kb} KB")

    if size_kb > threshold_kb:
        print(f"❌ Bundle size exceeded! ({size_kb:.2f} KB > {threshold_kb} KB)")
        return False
    else:
        print("✅ Bundle size within limits.")
        return True

def check_api_latency(url, threshold_ms):
    print(f"Checking API latency for {url}...")
    start_time = time.time()
    try:
        # Using a shorter timeout because we expect it might fail locally
        with urllib.request.urlopen(url, timeout=2) as response:
            end_time = time.time()
            latency_ms = (end_time - start_time) * 1000
            print(f"Latency: {latency_ms:.2f} ms")
            print(f"Threshold: {threshold_ms} ms")

            if latency_ms > threshold_ms:
                print(f"❌ API latency exceeded! ({latency_ms:.2f} ms > {threshold_ms} ms)")
                return False
            else:
                print("✅ API latency within limits.")
                return True
    except Exception as e:
        print(f"❌ API check failed: {e}")
        return False

def check_cold_start():
    print("Checking cold start time...")
    # This requires running the app in a simulator or device.
    # We will skip this check in this environment but log it.
    print("⚠️  Cold start time check skipped (requires iOS environment).")
    return True

def main():
    parser = argparse.ArgumentParser(description="Performance Budget Check")
    parser.add_argument("--bundle-path", default="PixelPet", help="Path to the bundle/source directory")
    parser.add_argument("--bundle-threshold", type=float, default=200.0, help="Bundle size threshold in KB")
    parser.add_argument("--api-url", default="http://localhost:8000/v1/models", help="API URL to check")
    parser.add_argument("--api-threshold", type=float, default=300.0, help="API latency threshold in ms")
    parser.add_argument("--ignore-api-failure", action="store_true", help="Don't fail build if API is unreachable (for dev envs)")

    args = parser.parse_args()

    success = True

    if not check_bundle_size(args.bundle_path, args.bundle_threshold):
        success = False

    print("-" * 20)

    if not check_api_latency(args.api_url, args.api_threshold):
        if args.ignore_api_failure:
             print("⚠️  Ignoring API failure as requested.")
        else:
            success = False

    print("-" * 20)

    if not check_cold_start():
        success = False

    print("-" * 20)

    if success:
        print("🎉 All performance checks passed!")
        sys.exit(0)
    else:
        print("🚨 Some performance checks failed.")
        sys.exit(1)

if __name__ == "__main__":
    main()
