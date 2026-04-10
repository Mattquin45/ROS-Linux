#! /usr/bin/bash

# include the functions library
source ./robot_functions.bash

# robot statistics

# this is an infinite while loop - use ctrl+c to break
echo "Running Robot Statistics with Bash Script..."
echo "Press Ctrl+C to Terminate..."

# main while loop for naive obstacle avoider
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
while :
do
  # print distance covered since start
  dist=$(get_odom_distance)
  echo "Covered distance is $dist meters"
  # print current direction of robot
  curdir=$(get_odom_direction)
  echo "Current direction is $curdir"
  # print odom position x, y, z
  odom_x=$(get_odom_position_x)
  echo "Odom x position = $odom_x"
  odom_y=$(get_odom_position_y)
  echo "Odom y position = $odom_y"
  odom_z=$(get_odom_position_z)
  echo "Odom z position = $odom_z"
  # print odom orientation r, p, y
  odom_r=$(get_odom_orientation_r)
  echo "Odom r position = $odom_r"
  odom_p=$(get_odom_orientation_p)
  echo "Odom p position = $odom_p"
  odom_yaw=$(get_odom_orientation_y)
  echo "Odom yaw position = $odom_yaw"


  # Fast Bot does not have IMU
  # print imu angular velocity x, y, z
  
  # ...
  # print imu linear acceleration x, y, z
  # ...

  # print a divider line to show iteration is complete
  echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
done

# End of Code