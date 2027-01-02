config() {
  NEW="$1"
  # Drop the .new extension
  OLD="${NEW%.new}"

  # If there's no config file by that name, mv it over:
  if [ ! -r $OLD ]; then
    mv $NEW $OLD
  elif [ "$(cat $OLD | md5sum)" = "$(cat $NEW | md5sum)" ]; then
    # toss the redundant copy
    rm $NEW
  fi
  # Otherwise, we leave the .new copy for the admin to consider...
}

for file in etc/slackpkg/templates/*.new; do
  [ -f "$file" ] || continue
  config $file
done
for file in usr/share/lxc/templates/*.new; do
  [ -f "$file" ] || continue
  config $file
done
for file in etc/lxc/*.new; do
  [ -f "$file" ] || continue
  config $file
done
for file in etc/rc.d/*.new; do
  [ -f "$file" ] || continue
  config $file
done
for file in etc/default/*.new; do
  [ -f "$file" ] || continue
  config $file
done
