const hre = require("hardhat");
async function main() {
  const execa = (await import("execa")).execa;

  const args = process.argv.slice(2);
  const modulePath = args[0];
  const network = args[1] || "localhost";

  if (!modulePath) {
    console.error("❌ Please provide the module path.\nExample: npm run deploy ignition/modules/Lock.js");
    process.exit(1);
  }

  try {
    await execa("npx", ["hardhat", "ignition", "deploy", modulePath, "--network", network], { stdio: "inherit" });
  } catch (error) {
    console.error("❌ Deployment failed:", error);
    process.exit(1);
  }
}

main();
