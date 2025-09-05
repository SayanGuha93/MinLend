import hre from "hardhat";

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  // Deploy MockUSD (borrow token)
  const MockUSD = await hre.ethers.getContractFactory("MockUSD");
  const mockUSD = await MockUSD.deploy();
  await mockUSD.waitForDeployment();
  console.log("MockUSD deployed at:", await mockUSD.getAddress());

  // Deploy PositionNFT
  const PositionNFT = await hre.ethers.getContractFactory("PositionNFT");
  const positionNFT = await PositionNFT.deploy();
  await positionNFT.waitForDeployment();
  console.log("PositionNFT deployed at:", await positionNFT.getAddress());

  // Deploy LendingPool (using MockUSD as both collateral+borrow just for demo)
  const LendingPool = await hre.ethers.getContractFactory("LendingPool");
  const pool = await LendingPool.deploy(
    await mockUSD.getAddress(),
    await mockUSD.getAddress(),
    await positionNFT.getAddress()
  );
  await pool.waitForDeployment();
  console.log("LendingPool deployed at:", await pool.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
