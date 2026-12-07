# Use ssh preferably, otherwise fallback to age key
if [[ -f ~/.ssh/fnox ]]; then
  export FNOX_AGE_KEY_FILE=~/.ssh/fnox
elif [[ -f ~/.config/fnox/age.txt ]]; then
  export FNOX_AGE_KEY=$(cat ~/.config/fnox/age.txt | grep "AGE-SECRET-KEY")
fi
