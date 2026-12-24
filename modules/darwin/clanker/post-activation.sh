clanker_home=@clankerHome@
clanker_user=@clankerUser@
workspace="@workspace@"

mkdir -p "$clanker_home/.ssh" "$workspace"
chown -R "$clanker_user":staff "$clanker_home" "$workspace"
chmod 700 "$clanker_home" "$clanker_home/.ssh"
chmod 750 "$workspace"
if [ ! -f "$clanker_home/.ssh/authorized_keys" ]; then
  : > "$clanker_home/.ssh/authorized_keys"
  chown "$clanker_user":staff "$clanker_home/.ssh/authorized_keys"
  chmod 600 "$clanker_home/.ssh/authorized_keys"
fi

# If Remote Login is restricted to specific users, add clanker alongside the
# primary admin account (macOS com.apple.access_ssh).
if dscl . -read /Groups/com.apple.access_ssh >/dev/null 2>&1; then
  members=$(dscl . -read /Groups/com.apple.access_ssh GroupMembership 2>/dev/null || true)
  if [[ "$members" != *"$clanker_user"* ]]; then
    if ! /usr/bin/dseditgroup -o edit -a "$clanker_user" -t user com.apple.access_ssh 2>/dev/null; then
      echo "warning: could not add $clanker_user to com.apple.access_ssh (grant manually in Remote Login settings)" >&2
    fi
  fi
fi