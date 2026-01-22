#!/bin/bash

# Check if xdotool is installed
if ! command -v xdotool &> /dev/null; then
    echo "xdotool is required but not installed. Install with: sudo apt install xdotool"
    exit 1
fi

# Check if xclip is installed
if ! command -v xclip &> /dev/null; then
    echo "xclip is required but not installed. Install with: sudo apt install xclip"
    exit 1
fi

# Get delay and typing speed from arguments or use defaults
delay=${1:-5}
typing_speed=${2:-100}
speed_unit="ms"

# Check if we're using microseconds (specified as an integer followed by "us")
if [[ "$typing_speed" == *"us" ]]; then
    # Extract the number part
    typing_speed=${typing_speed%us}
    speed_unit="us"
elif [[ "$typing_speed" == *"µs" ]]; then
    # Extract the number part
    typing_speed=${typing_speed%µs}
    speed_unit="us"
fi

# Check for stdin pipe
if [ -p /dev/stdin ]; then
    # Piped input
    echo "Reading text from pipe..."
    text=$(cat)
    
    if [ -z "$text" ]; then
        echo "No text received from pipe."
        exit 1
    fi
    
    echo "Text received from pipe."
else
    # No piped input, use clipboard
    echo "Getting text from clipboard..."
    text=$(xclip -o -selection clipboard 2>/dev/null)
    
    if [ -z "$text" ]; then
        echo "Clipboard is empty. Copy some text first or pipe content to this script."
        echo "Usage: $0 [delay_seconds] [typing_speed]"
        echo "  delay_seconds: Time to wait before typing (default: 5)"
        echo "  typing_speed: Delay between keystrokes, can be specified in ms or us:"
        echo "     - 100 or 100ms: 100 milliseconds"
        echo "     - 100us: 100 microseconds"
        echo ""
        echo "Examples:"
        echo "  $0                     # Use clipboard, 5s delay, 100ms typing speed"
        echo "  $0 3 50                # Use clipboard, 3s delay, 50ms typing speed"
        echo "  $0 5 100us             # Use clipboard, 5s delay, 100µs typing speed"
        echo "  echo 'text' | $0       # Pipe text, 5s delay, 100ms typing speed"
        echo "  cat file.txt | $0 10   # Pipe file content, 10s delay, 100ms typing speed"
        exit 1
    fi
    
    echo "Text copied from clipboard."
fi

echo "You have $delay seconds to focus the window where you want to type..."
sleep $delay

echo "Now typing with ${typing_speed}${speed_unit} delay between keystrokes..."
echo "$text" | while IFS= read -r line || [ -n "$line" ]; do
    if [ "$speed_unit" = "us" ]; then
        xdotool type --delay "$typing_speed" --window 0 "$line"
    else
        xdotool type --delay "$typing_speed" "$line"
    fi
    xdotool key Return
done

echo "Typing complete!"