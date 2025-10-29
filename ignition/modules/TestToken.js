const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");
const ONE_MILLION = 1_000_000n * 10n**18n;

module.exports = buildModule("TestTokenModule", (m) => {
  const name = m.getParameter("name", "TestToken");
  const symbol = m.getParameter("symbol", "TTK");
  const initialSupply = m.getParameter("initialSupply", ONE_MILLION);

  const token = m.contract("TestToken", [name, symbol]);
  
  // Mint initial supply to deployer
  //m.execute(token, [m.getSignerAddress("deployer"), initialSupply]);

  return { token };
});
