#!/usr/bin/env bash
#
# This script uses 

# check if the -h or -c flags passed to args or detect any unknown flag
while : ; do
    case $1 in
      -h | --help | -\?)
        usage
        exit 0
        ;;
      
      -k | --kill)
        killInsteadOfMinimizing=true
        shift
        ;;

      --)  # End of all options
        shift
        break
        ;;

      -* | --*)
        echo "Unknown option $1"
        shift
        ;;

      *)  # no more options. Stop while loop
        break
        ;;
    esac
done

function usage {
  echo 
  echo "Usage: $(basename $0) [options] <command> <window name>"
  echo "Options:"
  echo " -k | --kill   Kill window instead of minimizing."
  echo " -h | --help   Show this message."
}

# Validate <command> param
type "$1" > /dev/null
isInPathResult=$?
if [ -z "$1" ] ; then
  echo "The <command> parameter is missing."
  usage
  exit 1
elif [ $isInPathResult -ne 0 -a ! -e "$1" ] ; then
  echo "The $1 application isn't found."
  exit 1
elif [ $isInPathResult -ne 0 -a -e "$1" -a ! -x "$1" ] ; then
  echo "$1 isn't executable."
  usage
  exit 1
else
  commandLine=$1
fi

# Validate <window name> param
if [ -z "$2" ] ; then
  echo "The <window name> parameter is missing."
  usage
  exit 1
else
  windowName=$2
fi

# Check if xdotool is available
type "xdotool" > /dev/null
if [ $? -ne 0 ] ; then
  echo "xdotool isn't available. Check if you have rights to use this tool or try to install it."
  echo "If you are using the apt-get package manager then use following command to install xdotool:"
  echo "    sudo apt-get install xdotool"
fi

# Look if window is active
echo "xdotool search \"$windowName\""
xdotool search --name "$windowName" > /dev/null
if [ $? -ne 0 ] ; then
  echo "Window with name \"$windowName\" isn't found."
  echo "Execute command \"$commandLine\"."
  $commandLine &
else
  #check if window is minimised to tray (like Mozilla Thunderbird).
  echo "Check if window is minimised to tray."
  xdotool search --name "$windowName" windowfocus > /dev/null
  if [ $? -ne 0 ] ; then
    echo "Window with name \"$windowName\" is minimised to tray."
    echo "Execute command \"$commandLine\"."
    $commandLine &
  elif [ $killInsteadOfMinimizing ] ; then
    echo "Kill window \"$windowName\"."
    xdotool search "$windowName" windowkill > /dev/null
  else
    echo "Minimize window \"$windowName\"."
    xdotool search --name "$windowName" windowminimize > /dev/null
  fi
fi
