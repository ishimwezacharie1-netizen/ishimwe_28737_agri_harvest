const fs = require("fs");

const input = "data/raw/yield_df.csv";

function parseCsvLine(line) {
  const values = [];
  let value = "";
  let quoted = false;

  for (let i = 0; i < line.length; i++) {
    const character = line[i];

    if (character === "\"") {
      if (quoted && line[i + 1] === "\"") {
        value += "\"";
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (character === "," && !quoted) {
      values.push(value);
      value = "";
    } else {
      value += character;
    }
  }

  values.push(value);
  return values;
}

const lines = fs.readFileSync(input, "utf8").split(/\r?\n/).filter((line) => line.trim());
const headers = parseCsvLine(lines[0]);
const rows = lines.slice(1).map(parseCsvLine);

const missing = {};
const distinct = {};

for (const header of headers) {
  const index = headers.indexOf(header);
  missing[header] = rows.filter((row) => row[index] === undefined || row[index].trim() === "").length;
  distinct[header] = new Set(rows.map((row) => row[index]).filter((value) => value && value.trim())).size;
}

const yearIndex = headers.indexOf("Year");
const areaIndex = headers.indexOf("Area");
const itemIndex = headers.indexOf("Item");
const distinctKeys = new Set(
  rows.map((row) => `${row[areaIndex]}|${row[itemIndex]}|${row[yearIndex]}`)
);

console.log(JSON.stringify({
  rowCount: rows.length,
  missing,
  distinct,
  duplicateAreaCropYearKeys: rows.length - distinctKeys.size
}, null, 2));
