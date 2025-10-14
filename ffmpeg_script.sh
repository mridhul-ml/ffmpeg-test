#!/bin/bash

input="./test-reports/data"

echo "Processing and replacing videos in $input ..."

for f in "$input"/*.webm; do
    echo "Processing $(basename "$f") ..."
    tempfile="${f%.*}_temp.webm"
    echo "Temporary file: $tempfile"

    # Run ffmpeg and capture exit status
    ffmpeg -y -i "$f" -vf "mpdecimate,setpts=N/FRAME_RATE/TB" -c:v libvpx-vp9 -b:v 1M -c:a libopus "$tempfile"
    status=$?

    # Check exit status and file size
    if [ $status -eq 0 ] && [ -f "$tempfile" ] && [ $(stat -c%s "$tempfile") -gt 1000 ]; then
        mv -f "$tempfile" "$f"
        echo "Replaced $(basename "$f") successfully."
    else
        echo "FFmpeg failed for $(basename "$f"). File not replaced."
        rm -f "$tempfile"
    fi
done

echo "Done! All successful files replaced with optimized versions."
 