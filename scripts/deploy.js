const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log(`Deploying contract with account: ${deployer.address}`);

  const SupplyChain = await hre.ethers.getContractFactory("umerkhan_supplychain");
  const supplyChain = await SupplyChain.deploy();

  await supplyChain.waitForDeployment();
  const address = await supplyChain.getAddress();

  console.log(`umerkhan_supplychain deployed at: ${address}`);
  console.log(
    `Verify with: npx hardhat verify --network polygonAmoy ${address}`
  );
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});

