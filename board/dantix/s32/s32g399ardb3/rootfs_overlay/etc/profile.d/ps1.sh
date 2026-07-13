#!/bin/sh
# Set a more informative prompt for interactive login shells
if [ -n "$PS1" ]; then
    if [ -n "$BASH" ]; then
        export PS1='\u@\h:\w\$ '
    else
        export PS1="$(id -un)@$(hostname -s):\w\$ "
    fi
fi
