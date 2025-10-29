const hre = require("hardhat");

async function main() {
  const contractAddress = "0x5FbDB2315678afecb367f032d93F642f64180aa3";
  const Lock = await hre.ethers.getContractFactory("Lock");
  const lock = await Lock.attach(contractAddress);

  const unlockTime = await lock.unlockTime();
  const owner = await lock.owner();
//   const amount = await lock.amount();

  console.log("Unlock Time:", unlockTime.toString());
  console.log("Owner:", owner);
//   console.log("Amount Locked:", amount.toString(), "wei");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
