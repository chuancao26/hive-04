#!/usr/bin/env python3
import sys

current_word = None
current_files = set()

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
        
    parts = line.split('\t')
    if len(parts) != 2:
        continue
        
    word, filename = parts
    
    if current_word == word:
        current_files.add(filename)
    else:
        if current_word:
            total_docs = len(current_files)
            lista_str = ",".join(list(current_files))
            print(f"{current_word}\t{total_docs}\t{lista_str}")
            
        current_word = word
        current_files = set([filename])

if current_word:
    total_docs = len(current_files)
    lista_str = ",".join(list(current_files))
    print(f"{current_word}\t{total_docs}\t{lista_str}")

