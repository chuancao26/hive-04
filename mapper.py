#!/usr/bin/env python3
import sys
import re

for line in sys.stdin:
    line = re.sub(r'[^a-zA-Z0-9\s]', '', line).lower()
    
    words = line.split()
    
    for word in words:
        if word.strip():
            print(f"{word}\t1")
