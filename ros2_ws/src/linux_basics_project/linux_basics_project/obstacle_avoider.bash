#! /usr/bin/bash

# include the functions library
source ./robot_functions.bash

# naive obstacle avoider

# this is an infinite while loop - use ctrl+c to break
echo "Running Naive Obstacle Avoider with Bash Script..."
echo "Press Ctrl+C to Terminate..."

# make sure that the robot is stopped initially
# set linear velocity to zero here
set_cmd_vel_angular  0.0
# set angular velocity to zero here
set_cmd_vel_linear  0.0

# set obstacle avoidance distance threshold
threshold=0.300

# your own function definitions, if you have any
# ...
# ...
# ...

# main while loop for naive obstacle avoider
echo "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
while :
do
  # get all the five scan ranges
  # get the left scan range
    l_range=$(get_scan_left_ray_range)
    echo "left range: $l_range meters"
  # get the front left scan range
    fl_range=$(get_scan_front_left_ray_range)
  # get the front scan range
    f_range=$(get_scan_front_ray_range)
  # get the front right scan range
    fr_range=$(get_scan_front_right_ray_range)
  # get the right scan range
    r_range=$(get_scan_right_ray_range)
    echo "right range: $r_range meters"

  # check if the three frontal scan ranges are less than threshold
  # check if front left scan is less than threshold
    fleft_free=$(echo "$fl_range > $threshold" | bc -l)
    echo "Frontleft_free: $fleft_free"

  # check if front scan is less than threshold
  f_free=$(echo "$f_range > $threshold" | bc -l)
    echo "Front_free: $f_free"
  # check if front right scan is less than threshold
  fright_free=$(echo "$fr_range > $threshold" | bc -l)
    echo "Frontright_free: $fright_free"

  # provide conditions for 8 different cases of frontal scan ranges
  # if front left is not free and front is not free and front right is not free
   if [[ "$fleft_free" == "0" && "$f_free" == "0" && "$fright_free" == "0" ]]; then
    echo "all blocked angles"
    # decide direction to turn based on left and right scan ranges
    # if left scan range is more than right scan range
       if (( $(echo "$l_range > $r_range" | bc -l ) )); then
        echo "Turning left"
        set_cmd_vel_angular  0.942477
    # if left scan range is less than right scan range
      # turn right
       else
        echo "Turning right"
        set_cmd_vel_angular  -0.942477
       fi
        sleep 1.5
        set_cmd_vel_angular 0.000
  # elif front left is not free and front is not free and front right is free
    # turn right
   elif [[ "$fleft_free" == "0" &&  "$f_free" == "0" && "$fright_free" == "1" ]]; then
        echo "Turning right"
        set_cmd_vel_angular  -0.942477
        sleep 1.5
        set_cmd_vel_angular 0.000
  # elif front left is not free and front is free and front right is not free
    # move forward for roughly (front range - threshold) meters
   elif [[ "$fleft_free" == "0" && "$f_free" == "1" && "$fright_free" == "0" ]]; then
        echo "moving foward"
        move_dist=$(echo "$f_range - $threshold" | bc -l)
    # calculate time with fixed speed of 0.1 m/s
        move_time=$(echo "$move_dist / 0.100" | bc -l)
    # subtract 1 second for parameter setting delay
        move_time=$(echo "$move_time - 1.000" | bc -l)
    #special case where there is small wiggle room to move foward
    #Instead of moving foward a half second, we check if the move time is in the negatives or not 
    #if not, then keep moving like normal,
        if (( $(echo "$move_time > 0" | bc -l) )); then
        set_cmd_vel_linear 0.100 
        sleep $move_time
        set_cmd_vel_linear 0.000

        fi
  # elif front left is not free and front is free and front right is free
    # turn right
   elif [[ "$fleft_free" == "0" &&  "$f_free" == "1" && "$fright_free" == "1" ]]; then
        echo "Turning right"
        set_cmd_vel_angular  -0.5
        sleep 1.5
        set_cmd_vel_angular 0.000
  # elif front left is free and front is not free and front right is not free
    # turn left
   elif [[ "$fleft_free" == "1" &&  "$f_free" == "0" && "$fright_free" == "0" ]]; then
        echo "Turning left"
        set_cmd_vel_angular  0.5
        
        sleep 1.5
        set_cmd_vel_angular 0.000
  # elif front left is free and front is not free and front right is free
    # decide direction to turn based on left and right scan ranges
    # if left scan range is more than right scan range
      # turn left
   elif [[ "$fleft_free" == "1" &&  "$f_free" == "0" && "$fright_free" == "1" ]]; then
        echo "choosing better side"
        if (( $(echo "$l_range > $r_range" | bc -l ) )); then
            echo "Turning left"
            set_cmd_vel_angular  0.942477
    # if left scan range is less than right scan range
      # turn right
        else
            echo "Turning right"
            set_cmd_vel_angular  -0.942477 
        
        fi
        sleep 1.5
        set_cmd_vel_angular 0.000
  # elif front left is free and front is free and front right is not free
    # turn left
   elif [[ "$fleft_free" == "1" &&  "$f_free" == "1" && "$fright_free" == "0" ]]; then
        echo "Turning left"
        set_cmd_vel_angular  0.5
        sleep 1.5
        set_cmd_vel_angular 0.000

  # else
    # if front left is free and front is free and front right is free
    # move forward for roughly (front range - threshold) meters
   else 
        echo "going foward"
        move_dist=$(echo "$f_range - $threshold" | bc -l)
    # calculate time with fixed speed of 0.1 m/s
        move_time=$(echo "$move_dist / 0.100" | bc -l)
    # subtract 1 second for parameter setting delay
        move_time=$(echo "$move_time - 1.000" | bc -l)
    #special case where there is small wiggle room to move foward
    #Instead of moving foward a half second, we check if the move time is in the negatives or not 
    #if not, then keep moving like normal,
        if (( $(echo "$move_time > 0" | bc -l) )); then
        set_cmd_vel_linear 0.100 
        sleep $move_time
        set_cmd_vel_linear 0.000
        else
    #if it is in the negatives, the command will give an error that its below 0
    #to prevent that, we then do angle lidar checks again to keep moving foward.
            if (( $(echo "$l_range > $r_range" | bc -l) )); then
                echo "Too close to move foward turning left"
                set_cmd_vel_angular 0.942477
            else
                echo "Too close to move foward, turning right"
                set_cmd_vel_angular -0.942477
            fi
            sleep 1.5
            set_cmd_vel_angular 0.000
        fi
   fi

  echo "------------------------------------------------"
  # print a divider line to show iteration is complete
done

# End of Code
