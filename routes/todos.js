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

    // Filters
    if (req.query.completed === "true") filter.completed = true;
    if (req.query.completed === "false") filter.completed = false;

    if (req.query.priority) {
      const p = String(req.query.priority).toLowerCase();
      if (["low", "medium", "high"].includes(p)) filter.priority = p;
    }

    // Sorting
    const allowedSort = new Set(["createdAt", "dueDate", "priority", "title"]);
    const sortBy = allowedSort.has(req.query.sortBy) ? req.query.sortBy : "createdAt";
    const order = req.query.order === "asc" ? 1 : -1;

    // Priority sort needs custom order (high > medium > low)
    // We can do a simple workaround: sort by a computed order in memory if needed,
    // but better is storing numeric priority later. For now:
    let todos = await Todo.find(filter).sort({ [sortBy]: order });

    // If user requested priority sort, enforce high/medium/low ordering
    if (sortBy === "priority") {
      const rank = { high: 3, medium: 2, low: 1 };
      todos = todos.sort((a, b) => (rank[a.priority] - rank[b.priority]) * order);
    }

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
    const { title, notes, dueDate, priority } = req.body;

    if (!title || typeof title !== "string") {
      return res.status(400).json({ message: "title is required (string)" });
    }

    const cleanPriority = priority ? String(priority).toLowerCase() : undefined;
    if (cleanPriority && !["low", "medium", "high"].includes(cleanPriority)) {
      return res.status(400).json({ message: "priority must be low, medium, or high" });
    }

    const todo = await Todo.create({
      title: title.trim(),
      notes,
      dueDate: dueDate ? new Date(dueDate) : null,
      priority: cleanPriority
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
    const { title, notes, completed, dueDate, priority } = req.body;

    const updates = {};

    if (title !== undefined) updates.title = String(title).trim();
    if (notes !== undefined) updates.notes = notes;

    // Complete Task button uses this
    if (completed !== undefined) updates.completed = Boolean(completed);

    // Deadline
    if (dueDate !== undefined) updates.dueDate = dueDate ? new Date(dueDate) : null;

    // Priority
    if (priority !== undefined) {
      const p = String(priority).toLowerCase();
      if (!["low", "medium", "high"].includes(p)) {
        return res.status(400).json({ message: "priority must be low, medium, or high" });
      }
      updates.priority = p;
    }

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

router.patch("/:id/toggle", async (req, res, next) => {
  try {
    const todo = await Todo.findById(req.params.id);
    if (!todo) return res.status(404).json({ message: "Todo not found" });

    todo.completed = !todo.completed;
    await todo.save();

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
