const fs = require("fs");
const path = require("path");

const rawPath = path.join(__dirname, "raw", "yield_df.csv");
const outputDirectory = path.join(__dirname, "processed");
const outputPath = path.join(outputDirectory, "yield_df_import.csv");

const content = fs.readFileSync(rawPath, "utf8");
const firstNewline = content.indexOf("\n");
if (firstNewline === -1) {
  throw new Error("The raw CSV does not contain a header and data rows.");
}

const rawHeader = content.slice(0, firstNewline).replace(/\r$/, "");
if (rawHeader !== ",Area,Item,Year,hg/ha_yield,average_rain_fall_mm_per_year,pesticides_tonnes,avg_temp") {
  throw new Error(`Unexpected raw CSV header: ${rawHeader}`);
}

const importHeader = [
  "SOURCE_INDEX",
  "AREA_NAME",
  "CROP_NAME",
  "OBSERVATION_YEAR",
  "YIELD_HG_HA_TEXT",
  "RAINFALL_TEXT",
  "PESTICIDE_TEXT",
  "TEMPERATURE_TEXT",
].join(",");

fs.mkdirSync(outputDirectory, { recursive: true });
fs.writeFileSync(outputPath, `${importHeader}${content.slice(firstNewline)}`, "utf8");

const rows = content.split(/\r?\n/).filter(Boolean).length - 1;
console.log(`Created ${outputPath} with ${rows} data rows.`);
