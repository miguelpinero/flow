const path = ".git/probe-stage";
const state = Bun.file(path);
const stage = (await state.exists() ? Number(await state.text()) : 0) + 1;
await Bun.write(path, String(stage));
console.log("warmup stage", stage);
process.exit(stage >= 4 ? 0 : 1);
export {};
