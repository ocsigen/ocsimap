// Puts the accounts and the places of the tests in the database.
"use strict";
const { execFileSync } = require("node:child_process");
const path = require("node:path");

const database = {
  PGHOST: "localhost",
  PGPORT: "3000",
  PGDATABASE: "ocsimap",
  ...process.env,
};

module.exports = () => {
  for (const file of ["accounts.sql", "places.sql"]) {
    execFileSync("psql", ["-X", "-q", "-f", path.join(__dirname, file)], {
      env: database,
      stdio: ["ignore", "inherit", "inherit"],
    });
  }
};
