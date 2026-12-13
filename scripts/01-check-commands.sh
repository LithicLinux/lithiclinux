#!/bin/sh

pass=1

# $1 = command
check_command()
{
	if ! command -v $1 > /dev/null; then
		printf "01-check-commands.sh: command '%s' not found\n" "$1"
		pass=0
	fi
}

check_command 'curl'
check_command 'tar'
check_command 'git'
check_command 'make'
check_command 'cmake'
check_command 'ninja'

if [ "$pass" -eq 1 ]; then
	printf "01-check-commands.sh: all required commands found\n"
	exit 0
fi

exit 1
