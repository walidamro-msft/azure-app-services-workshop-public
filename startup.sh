#!/bin/bash
# Serves the static workshop site on Linux App Service (optional; the deploy workflow sets an equivalent startup command).
cd /home/site/wwwroot
python3 -m http.server "${PORT:-8000}" --bind 0.0.0.0
