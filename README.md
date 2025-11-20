# 📝 Todo List Smart Contract (Solidity)

A simple and clean **on-chain Todo List** written in Solidity.  
This project is part of my learning journey in blockchain development.

Each user can create and manage their own tasks directly on the blockchain.

---

## 🚀 Features

- Create tasks with a description  
- Each task has a **stable unique ID (`id`)**  
- Mark tasks as completed  
- Update existing tasks  
- Delete tasks  
- Retrieve all your tasks  
- Emits events for every action  
- Tasks are isolated per user (no cross-access)

---

## 📦 Contract Details

- **Language:** Solidity `0.8.24`  
- **License:** MIT  
- **Contract Name:** `TodoList`  
- **Main Struct:**
  ```solidity
  struct Task {
      uint256 id;
      string description;
      bool completed;
      uint256 createdAt;
  }
  ```
- **Storage Model:**
  ```solidity
  mapping(address => Task[]) private tasks;
  mapping(address => mapping(uint256 => uint256)) private indexOfTaskId;
  ```
- **Events:**
  - `TaskCreated(uint256 id, string description, address user)`
  - `TaskUpdated(uint256 id, string newDescription, address user)`
  - `TaskCompleted(uint256 id, address user)`
  - `TaskDeleted(uint256 id, address user)`

---

## 🧠 How IDs Work

Each task gets a **unique ID** (`id`) using `nextTaskId`:

- IDs are assigned: `0, 1, 2, 3, ...`
- IDs **do not change**, even if you delete tasks.
- The contract keeps a mapping from `taskId` → **array index**:
  ```solidity
  mapping(address => mapping(uint256 => uint256)) private indexOfTaskId;
  ```
- When you call:
  ```solidity
  completeTask(taskId);
  updateTask(taskId, "New text");
  deleteTask(taskId);
  ```
  you always pass the **task ID**, not the array index.

When deleting a task, the contract:

1. Moves the **last task in the array** into the deleted position  
2. Updates its index in `indexOfTaskId`  
3. Pops the array  

This keeps storage compact while maintaining valid IDs.

---

## 📚 Learning Goals

Building this project helped me practice:

- Structs and arrays  
- Nested mappings (`address => mapping(uint256 => uint256)`)  
- Using stable IDs vs. array indices  
- Modifiers  
- Events and logs  
- State-changing vs. view functions  
- Basic CRUD logic in Solidity  
- Error handling with `require`  

---

## 🛠 How It Works

Each user has their own list of tasks stored on-chain.

### Example Flow (in Remix):

1. Call:
   ```solidity
   createTask("Study Solidity");
   ```
   Suppose this creates task with `id = 0`.

2. Call:
   ```solidity
   createTask("Review mappings");
   ```
   This creates task with `id = 1`.

3. Mark the first task as completed:
   ```solidity
   completeTask(0);
   ```

4. Update the second task:
   ```solidity
   updateTask(1, "Review mappings and modifiers");
   ```

5. Delete task with id `0`:
   ```solidity
   deleteTask(0);
   ```

Even after deletions and reordering in the array, you always interact with tasks using their **ID**.

---

## 📁 Project Structure

```
/
├── contracts/
│   └── TodoList.sol
└── README.md
```

---

## 🧪 How to Test (Optional)

You can deploy and test the contract using:

- **Remix IDE**
  - Create a new file `TodoList.sol`
  - Paste the contract code
  - Compile with Solidity `0.8.24`
  - Deploy and interact with:
    - `createTask`
    - `getMyTasks`
    - `completeTask`
    - `updateTask`
    - `deleteTask`
- Or integrate later into a Hardhat / Foundry project

---

## 📜 License

MIT License.  
Feel free to fork, reuse, or extend this contract!

---

## ✨ Author

Alejandro — Blockchain Developer 🚀
