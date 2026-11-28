echo
echo "-----------------------------------------"
echo "Done!"
echo "-----------------------------------------"

echo
echo "If hostname needs to be set consider"
echo "sudo scutil --set ComputerName newname"
echo "sudo scutil --set LocalHostName newname"
echo "sudo scutil --set HostName newname"

if command -v git-mob >/dev/null; then
  echo
  echo "For pair and mob programming, git-mob is installed. https://github.com/rkotze/git-mob"
  echo "Add your co-authors to ~/.git-coauthors, then start a session with: git mob <initials>"
fi

if command -v git-duet >/dev/null; then
  echo
  echo "For pair programming, git-duet is installed. https://github.com/git-duet/git-duet"
  echo "To configure your pairs, edit ~/.git-authors"
fi

privacy_notes_run

smoke_run

post_install_run

echo
echo "After checking the above output for any problems, open a new terminal window to make use of all the installed tools."
echo "Rebooting is only necessary for keyboard repeat settings to work."

echo
