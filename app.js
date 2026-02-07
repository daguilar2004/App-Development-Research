const express = require("express");
const cors = require("cors");
const todosRouter = require("./routes/todos");
const { errorHandler } = require("./middleware/errorHandler");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/health", (req, res) => {
  res.json({ ok: true });
});

app.use("/api/todos", todosRouter);

// Must be last
app.use(errorHandler);

module.exports = app;
