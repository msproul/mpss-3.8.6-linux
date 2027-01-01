#!/bin/bash


if [ -d builds ]
then
	echo "Getting ready to install Xeon Phi driver"
else
	echo "It appears that you may be in the wrong directory"
	exit 1
fi

KERNEL_RELEASE=$(uname -r)
BUILD_DIR="builds/$KERNEL_RELEASE"
DRIVER_FILE="mic.ko"
DRIVER_PATH="$BUILD_DIR/$DRIVER_FILE"
INSTALL_PATH="/lib/modules/$KERNEL_RELEASE/extra/$DRIVER_FILE"

if [ -d $BUILD_DIR ]
then
	if [ -f $DRIVER_PATH ]
	then
		echo "Installing $DRIVER_PATH for kernel $KERNEL_RELEASE"
		if sudo install -D -m 644 $DRIVER_PATH $INSTALL_PATH
		then
			echo "Running depmod for kernel $KERNEL_RELEASE"
			if sudo depmod -a $KERNEL_RELEASE
			then
				if modinfo -n mic
				then
					echo "Xeon Phi driver installation complete"
				else
					echo "ERROR: Unable to find the installed MIC driver"
					exit 1
				fi
			else
				echo "ERROR: depmod failed"
				exit 1
			fi
		else
			echo "ERROR: Driver installation failed"
			exit 1
		fi
	else
		echo "$DRIVER_PATH not found!!!!!"
		exit 1
	fi
else
	echo "$BUILD_DIR not found!!!!!"
	exit 1
fi
