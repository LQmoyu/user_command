#!/usr/bin/python3
#
# Copyright (c) 2023 Direct Drive Technology Co., Ltd. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node

def generate_launch_description():
    # Keep compatibility with ROBOT_NS while defaulting to d150 namespace.
    default_ns = os.environ.get('ROBOT_NS', '/d15020000')
    config = os.path.join(
        get_package_share_directory('user_command'),
        'config',
        'param.yaml'
    )
    ns = LaunchConfiguration('robot_ns')
    params_file = LaunchConfiguration('params_file')

    return LaunchDescription([
        DeclareLaunchArgument(
            'robot_ns',
            default_value=default_ns,
            description='Namespace for user_command node.'
        ),
        DeclareLaunchArgument(
            'params_file',
            default_value=config,
            description='Path to user_command parameter file.'
        ),
        Node(
            package='user_command',
            executable='user_command_node',
            name='user_command_node',
            namespace=ns,
            output='screen',
            parameters=[params_file]
        )
    ])
