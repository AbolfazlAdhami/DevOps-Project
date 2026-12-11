import mongoose from "mongoose";
import Todo from "../models/todo.model.js";
import asyncHandler from "../middleware/asyncHandler.js";

// GET /todos
export const getTodos = asyncHandler(async (req, res) => {
  const todos = await Todo.find().sort({ createdAt: -1 });

  res.status(200).json({
    success: true,
    count: todos.length,
    data: todos,
  });
});

// POST /todos
export const createTodo = asyncHandler(async (req, res) => {
  const { title, description, completed } = req.body;

  const todo = await Todo.create({
    title,
    description,
    completed,
  });

  res.status(201).json({
    success: true,
    data: todo,
  });
});

// GET /todos/:id
export const getTodoById = asyncHandler(async (req, res) => {
  const { id } = req.params;

  if (!mongoose.isValidObjectId(id)) {
    return res.status(400).json({
      success: false,
      message: "Invalid todo ID",
    });
  }

  const todo = await Todo.findById(id);

  if (!todo) {
    return res.status(404).json({
      success: false,
      message: "Todo not found",
    });
  }

  res.status(200).json({
    success: true,
    data: todo,
  });
});

// PUT /todos/:id
export const updateTodo = asyncHandler(async (req, res) => {
  const { id } = req.params;

  if (!mongoose.isValidObjectId(id)) {
    return res.status(400).json({
      success: false,
      message: "Invalid todo ID",
    });
  }

  const allowedFields = ["title", "description", "completed"];
  const updates = {};

  for (const field of allowedFields) {
    if (Object.hasOwn(req.body, field)) {
      updates[field] = req.body[field];
    }
  }

  if (Object.keys(updates).length === 0) {
    return res.status(400).json({
      success: false,
      message: "No valid update fields provided",
    });
  }

  const todo = await Todo.findByIdAndUpdate(id, updates, {
    new: true,
    runValidators: true,
  });

  if (!todo) {
    return res.status(404).json({
      success: false,
      message: "Todo not found",
    });
  }

  res.status(200).json({
    success: true,
    data: todo,
  });
});

// DELETE /todos/:id
export const deleteTodo = asyncHandler(async (req, res) => {
  const { id } = req.params;

  if (!mongoose.isValidObjectId(id)) {
    return res.status(400).json({
      success: false,
      message: "Invalid todo ID",
    });
  }

  const todo = await Todo.findByIdAndDelete(id);

  if (!todo) {
    return res.status(404).json({
      success: false,
      message: "Todo not found",
    });
  }

  res.status(200).json({
    success: true,
    message: "Todo deleted successfully",
  });
});
