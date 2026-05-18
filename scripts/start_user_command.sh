#!/usr/bin/env bash
set -eo pipefail

# Runtime configuration (can be overridden by environment variables).
WS_DIR="${WS_DIR:-/home/robot/d1_ws}"
ROS_DISTRO_NAME="${ROS_DISTRO_NAME:-humble}"
ROS_DOMAIN_ID_VALUE="${ROS_DOMAIN_ID_VALUE:-}"
ROS_LOCALHOST_ONLY_VALUE="${ROS_LOCALHOST_ONLY_VALUE:-0}"
NODE_NAMESPACE="${NODE_NAMESPACE:-/d15020000}"
PARAM_FILE="${PARAM_FILE:-}"
START_MODE="${START_MODE:-run}"
RMW_IMPLEMENTATION_VALUE="${RMW_IMPLEMENTATION_VALUE:-}"

# ROS setup scripts may access unset vars internally; avoid nounset failures.
set +u
source "/opt/ros/${ROS_DISTRO_NAME}/setup.bash"
# Some robot stacks ship additional environment hooks in /opt/d1_ros2.
if [[ -f "/opt/d1_ros2/setup.bash" ]]; then
  source "/opt/d1_ros2/setup.bash"
fi
source "${WS_DIR}/install/setup.bash"
set -u

if [[ -n "${ROS_DOMAIN_ID_VALUE}" ]]; then
  export ROS_DOMAIN_ID="${ROS_DOMAIN_ID_VALUE}"
fi
export ROS_LOCALHOST_ONLY="${ROS_LOCALHOST_ONLY_VALUE}"
if [[ -n "${RMW_IMPLEMENTATION_VALUE}" ]]; then
  export RMW_IMPLEMENTATION="${RMW_IMPLEMENTATION_VALUE}"
fi

if [[ -z "${PARAM_FILE}" ]]; then
  PKG_PREFIX="$(ros2 pkg prefix user_command)"
  INSTALLED_PARAM_FILE="${PKG_PREFIX}/share/user_command/config/param.yaml"
  SRC_PARAM_FILE="$(find "${WS_DIR}/src" -path "*/user_command/config/param.yaml" | head -n1 || true)"
  if [[ -f "${INSTALLED_PARAM_FILE}" ]]; then
    PARAM_FILE="${INSTALLED_PARAM_FILE}"
  elif [[ -n "${SRC_PARAM_FILE}" ]]; then
    PARAM_FILE="${SRC_PARAM_FILE}"
  else
    PARAM_FILE="${WS_DIR}/src/user_command/config/param.yaml"
  fi
fi

if [[ ! -f "${PARAM_FILE}" ]]; then
  echo "[start_user_command] param file not found: ${PARAM_FILE}" >&2
  exit 1
fi

if [[ "${START_MODE}" == "launch" ]]; then
  exec ros2 launch user_command user_command.launch.py \
    robot_ns:="${NODE_NAMESPACE}" \
    params_file:="${PARAM_FILE}"
fi

if [[ "${NODE_NAMESPACE}" == "/" ]]; then
  exec ros2 run user_command user_command_node --ros-args --params-file "${PARAM_FILE}"
else
  exec ros2 run user_command user_command_node --ros-args --params-file "${PARAM_FILE}" -r "__ns:=${NODE_NAMESPACE}"
fi
