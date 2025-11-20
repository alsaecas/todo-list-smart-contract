// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

contract TodoList {

    // ─────────────────────────────────────────────────────────────
    // STRUCTS
    // ─────────────────────────────────────────────────────────────
    struct Task {
        uint256 id;
        string description;
        bool completed;
        uint256 createdAt;
    }

    // ─────────────────────────────────────────────────────────────
    // STATE VARIABLES
    // ─────────────────────────────────────────────────────────────
    mapping(address => Task[]) private tasks;

    // Mapping: user → taskId → array index
    mapping(address => mapping(uint256 => uint256)) private indexOfTaskId;

    uint256 public nextTaskId;

    // ─────────────────────────────────────────────────────────────
    // EVENTS
    // ─────────────────────────────────────────────────────────────
    event TaskCreated(uint256 indexed id, string description, address indexed user);
    event TaskCompleted(uint256 indexed id, address indexed user);
    event TaskUpdated(uint256 indexed id, string newDescription, address indexed user);
    event TaskDeleted(uint256 indexed id, address indexed user);

    // ─────────────────────────────────────────────────────────────
    // MODIFIERS
    // ─────────────────────────────────────────────────────────────
    modifier taskExists(uint256 taskId) {
        // We check if the mapping entry exists by verifying the array index is valid
        uint256 index = indexOfTaskId[msg.sender][taskId];
        require(index < tasks[msg.sender].length, "Task does not exist");
        require(tasks[msg.sender][index].id == taskId, "Task ID mismatch");
        _;
    }

    // ─────────────────────────────────────────────────────────────
    // USER FUNCTIONS
    // ─────────────────────────────────────────────────────────────

    /// Create a new task
    function createTask(string calldata description) external {
        uint256 newId = nextTaskId;

        tasks[msg.sender].push(
            Task({
                id: newId,
                description: description,
                completed: false,
                createdAt: block.timestamp
            })
        );

        // Save index of this task ID
        indexOfTaskId[msg.sender][newId] = tasks[msg.sender].length - 1;

        emit TaskCreated(newId, description, msg.sender);

        nextTaskId++;
    }

    /// Mark task as completed by real ID (not index)
    function completeTask(uint256 taskId) external taskExists(taskId) {
        uint256 index = indexOfTaskId[msg.sender][taskId];
        tasks[msg.sender][index].completed = true;

        emit TaskCompleted(taskId, msg.sender);
    }

    /// Update task description
    function updateTask(uint256 taskId, string calldata newDescription)
        external
        taskExists(taskId)
    {
        uint256 index = indexOfTaskId[msg.sender][taskId];
        tasks[msg.sender][index].description = newDescription;

        emit TaskUpdated(taskId, newDescription, msg.sender);
    }

    /// Delete task by real ID
    function deleteTask(uint256 taskId) external taskExists(taskId) {
        uint256 index = indexOfTaskId[msg.sender][taskId];
        uint256 lastIndex = tasks[msg.sender].length - 1;

        // If the deleted task is not the last one, swap
        if (index != lastIndex) {
            Task memory lastTask = tasks[msg.sender][lastIndex];

            // Move last task into deleted spot
            tasks[msg.sender][index] = lastTask;

            // Update mapping for moved task
            indexOfTaskId[msg.sender][lastTask.id] = index;
        }

        // Remove last element
        tasks[msg.sender].pop();

        // Remove taskId index
        delete indexOfTaskId[msg.sender][taskId];

        emit TaskDeleted(taskId, msg.sender);
    }

    /// View your tasks
    function getMyTasks() external view returns (Task[] memory) {
        return tasks[msg.sender];
    }
}