const mongoose = require("mongoose");

const todoSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: true,
      trim: true,
      maxlength: 120
    },

    notes: {
      type: String,
      trim: true,
      maxlength: 2000
    },

    completed: {
      type: Boolean,
      default: false
    },

    // Task Deadline
    dueDate: {
      type: Date,
      default: null
    },

    // Task Priority
    priority: {
      type: String,
      enum: ["low", "medium", "high"],
      default: "medium"
    }
  },
  { timestamps: true }
);

// Optional but helpful for sorting/filtering performance later
todoSchema.index({ completed: 1, dueDate: 1 });
todoSchema.index({ priority: 1, createdAt: -1 });

module.exports = mongoose.model("Todo", todoSchema);
