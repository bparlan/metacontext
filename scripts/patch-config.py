#!/usr/bin/env python3
"""patch-config.py

Patches ~/.omp/agent/config.yml with default OMP infrastructure settings.
Does NOT overwrite user customizations; merges provider/multiplexer settings.
"""

import sys
from pathlib import Path

DEFAULT_CONFIG = {
    "setupVersion": 3,
    "symbolPreset": "nerd",
    "personality": "pragmatic",
    "multiplexer": {
        "enabled": True,
        "type": "orca",
        "layout": "main-vertical",
    },
    "behavior": {
        "concise": True,
        "thinking": "medium",
        "subagent": {
            "prefer_visible_panes": True,
            "default_mode": "parallel_panes",
        },
    },
}

def merge(defaults, existing):
    result = dict(existing)
    for key, value in defaults.items():
        if key not in result:
            result[key] = value
        elif isinstance(value, dict) and isinstance(result[key], dict):
            result[key] = merge(value, result[key])
    return result

def main(config_path_str: str):
    config_path = Path(config_path_str).expanduser()
    
    if not config_path.exists():
        print(f"Creating new config at {config_path}")
        config_path.parent.mkdir(parents=True, exist_ok=True)
        existing = {}
    else:
        print(f"Patching existing config at {config_path}")
        import yaml
        with open(config_path, "r") as f:
            existing = yaml.safe_load(f) or {}

    merged = merge(DEFAULT_CONFIG, existing)

    with open(config_path, "w") as f:
        yaml.safe_dump(merged, f, sort_keys=False)

    print("Config patched successfully.")

if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else "~/.omp/agent/config.yml"
    main(target)
