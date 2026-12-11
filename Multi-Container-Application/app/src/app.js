import express from "express";

import todoRoutes from "./routes/todo.routes.js";
import errorHandler from "./middleware/errorHandler.js";

const app = express();

app.use(express.json({ limit: "10kb" }));

// Health check
app.get("/health", (req, res) => {
  res.status(200).json({
    success: true,
    message: "Todo API is running",
  });
});

// Todo endpoints
app.use("/todos", todoRoutes);

// Unknown routes
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Route ${req.method} ${req.originalUrl} not found`,
  });
});

// Central error handler
app.use(errorHandler);

export default app;
