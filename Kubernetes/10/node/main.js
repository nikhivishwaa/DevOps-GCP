const express = require("express");

const app = express();

app.get("/health", (req, res) => {
  res.status(200).json({
    status: "main.js is healthy",
  });
});

app.get("/", (req, res) => {
  res.send("Express Running");
});

app.listen(3000, "0.0.0.0", () => {
  console.log("Server running");
});