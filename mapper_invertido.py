#!/usr/bin/env python3
import sys
import os
import re

filepath = os.environ.get('mapreduce_map_input_file', 'archivo_desconocido')
filename = os.path.basename(filepath)

for line in sys.stdin:
    line = re.sub(r'[^a-zA-Z0-9\s]', '', line.lower())
    words = line.split()
    
    for word in words:
        if word:
            print(f"{word}\t{filename}")

