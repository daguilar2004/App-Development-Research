function errorHandler(err, req, res, next) {
  console.error("ERROR:", err);

  // Invalid Mongo ObjectId, etc.
  if (err.name === "CastError") {
    return res.status(400).json({ message: "Invalid id format" });
  }

  // Mongoose schema validation errors
  if (err.name === "ValidationError") {
    return res.status(400).json({ message: err.message });
  }

  return res.status(500).json({ message: "Server error" });
}

module.exports = { errorHandler };
