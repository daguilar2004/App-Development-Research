const express = require("express");
const Todo = require("../models/Todo");

const router = express.Router();

/**
 * GET /api/todos
 * Optional query:
 *   ?completed=true|false
 */
router.get("/", async (req, res, next) => {
  try {
    const filter = {};

    if (req.query.completed === "true") filter.completed = true;
    if (req.query.completed === "false") filter.completed = false;

    const todos = await Todo.find(filter).sort({ createdAt: -1 });
    res.json(todos);
  } catch (err) {
    next(err);
  }
});

/**
 * GET /api/todos/:id
 */
router.get("/:id", async (req, res, next) => {
  try {
    const todo = await Todo.findById(req.params.id);
    if (!todo) return res.status(404).json({ message: "Todo not found" });
    res.json(todo);
  } catch (err) {
    next(err);
  }
});

/**
 * POST /api/todos
 * body: { title, notes?, dueDate? }
 */
router.post("/", async (req, res, next) => {
  try {
    const { title, notes, dueDate } = req.body;

    if (!title || typeof title !== "string") {
      return res.status(400).json({ message: "title is required (string)" });
    }

    const todo = await Todo.create({
      title: title.trim(),
      notes,
      dueDate: dueDate ? new Date(dueDate) : undefined
    });

    res.status(201).json(todo);
  } catch (err) {
    next(err);
  }
});

/**
 * PATCH /api/todos/:id
 * body can include: { title?, notes?, completed?, dueDate? }
 */
router.patch("/:id", async (req, res, next) => {
  try {
    const { title, notes, completed, dueDate } = req.body;

    const updates = {};
    if (title !== undefined) updates.title = String(title).trim();
    if (notes !== undefined) updates.notes = notes;
    if (completed !== undefined) updates.completed = Boolean(completed);
    if (dueDate !== undefined) updates.dueDate = dueDate ? new Date(dueDate) : null;

    const todo = await Todo.findByIdAndUpdate(
      req.params.id,
      { $set: updates },
      { new: true, runValidators: true }
    );

    if (!todo) return res.status(404).json({ message: "Todo not found" });
    res.json(todo);
  } catch (err) {
    next(err);
  }
});

/**
 * DELETE /api/todos/:id
 */
router.delete("/:id", async (req, res, next) => {
  try {
    const todo = await Todo.findByIdAndDelete(req.params.id);
    if (!todo) return res.status(404).json({ message: "Todo not found" });
    res.status(204).send();
  } catch (err) {
    next(err);
  }
});

module.exports = router;
