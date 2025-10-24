const hre = require("hardhat");

async function main() {
  const SimpleAuction = await hre.ethers.getContractFactory("SimpleAuction");
  const simpleAuction = await SimpleAuction.deploy();

  await simpleAuction.deployed();

  console.log("SimpleAuction deployed to:", simpleAuction.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
