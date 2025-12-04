#!/bin/sh

# Improved text-to-speech wrapper for macOS 'say' command
# Provides interactive prompts for message, voice, and output options

# Colors and formatting
BOLD='\033[1m'
DIM='\033[2m'
BLUE='\033[34m'
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
CYAN='\033[36m'
RESET='\033[0m'

clear

# Print header
printf "${BOLD}${CYAN}"
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                   macOS Text-to-Speech Tool                    ║"
echo "╚════════════════════════════════════════════════════════════════╝"
printf "${RESET}\n"

# Function to check if a voice exists
voice_exists() {
    say -v ? | grep -q "^$1"
}

# Function to display error and exit
error_exit() {
    printf "${RED}✗ Error:${RESET} $1\n" >&2
    exit 1
}

# Function to print section header
print_section() {
    printf "\n${BOLD}${BLUE}▸ $1${RESET}\n"
}

# Prompt for message
print_section "Input"
printf "  ${DIM}Enter your message (or press Enter to use a file):${RESET}\n  "
read message
echo ""

# If no message, prompt for input file
if [ -z "$message" ]; then
    printf "  ${DIM}Enter the path to input file:${RESET}\n  "
    read ifile
    echo ""

    if [ -z "$ifile" ]; then
        error_exit "No message or input file provided."
    fi

    # Check if input file exists and is readable
    if [ ! -f "$ifile" ]; then
        error_exit "File '$ifile' does not exist."
    fi

    if [ ! -r "$ifile" ]; then
        error_exit "File '$ifile' is not readable."
    fi

    printf "  ${GREEN}✓${RESET} Using file: ${DIM}$ifile${RESET}\n"
fi

# Prompt for output file
print_section "Output"
printf "  ${DIM}Save audio to file (blank to skip):${RESET}\n  "
read ofile
echo ""

# Check if output file already exists
if [ -n "$ofile" ]; then
    # Add .aiff extension if not present
    case "$ofile" in
        *.aiff|*.AIFF) ;;
        *) ofile="${ofile}.aiff" ;;
    esac

    if [ -f "$ofile" ]; then
        printf "  ${YELLOW}⚠ Warning:${RESET} File '$ofile' already exists.\n"
        printf "  ${DIM}Overwrite? (y/n):${RESET} "
        read overwrite
        if [ "$overwrite" != "y" ] && [ "$overwrite" != "Y" ]; then
            printf "\n  ${DIM}Operation cancelled.${RESET}\n"
            exit 0
        fi
    fi
    printf "  ${GREEN}✓${RESET} Will save to: ${DIM}$ofile${RESET}\n"
else
    printf "  ${DIM}No output file - will only speak${RESET}\n"
fi

# Display available voices
print_section "Voice Selection"
printf "  ${DIM}Available voices:${RESET}\n\n"
say -v ? | awk '{printf "    %s\n", $0}'
echo ""
printf "  ${DIM}Which voice? (blank for default):${RESET}\n  "
read voice
echo ""

# Set default voice or validate chosen voice
if [ -z "$voice" ]; then
    voice="Samantha"
    printf "  ${GREEN}✓${RESET} Using default voice: ${BOLD}$voice${RESET}\n"
else
    if ! voice_exists "$voice"; then
        printf "  ${YELLOW}⚠ Warning:${RESET} Voice '$voice' not found. Using default 'Samantha'.\n"
        voice="Samantha"
    else
        printf "  ${GREEN}✓${RESET} Using voice: ${BOLD}$voice${RESET}\n"
    fi
fi

# Perform text-to-speech based on input type
print_section "Processing"

if [ -z "$ifile" ]; then
    # Speaking from message
    printf "  ${CYAN}♪${RESET} Speaking message...\n\n"

    if [ -z "$ofile" ]; then
        # Just speak
        if ! say -v "$voice" "$message"; then
            error_exit "Failed to speak message."
        fi
    else
        # Speak and save
        if say -v "$voice" -o "$ofile" "$message"; then
            say -v "$voice" "$message"
            say -v Alex "Audio has been saved."
            printf "\n  ${GREEN}✓${RESET} Saved to: ${DIM}$ofile${RESET}\n"
        else
            error_exit "Failed to save audio file."
        fi
    fi
else
    # Speaking from file
    printf "  ${CYAN}♪${RESET} Speaking from file...\n\n"

    if [ -z "$ofile" ]; then
        # Just speak
        if ! say -v "$voice" -f "$ifile"; then
            error_exit "Failed to speak from file."
        fi
    else
        # Speak and save
        if say -v "$voice" -f "$ifile" -o "$ofile"; then
            say -v Alex "Audio has been saved."
            printf "\n  ${GREEN}✓${RESET} Saved to: ${DIM}$ofile${RESET}\n"
        else
            error_exit "Failed to save audio file."
        fi
    fi
fi

printf "\n${BOLD}${GREEN}✓ Done!${RESET}\n\n"






