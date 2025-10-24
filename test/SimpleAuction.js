const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SimpleAuction", function () {
  let simpleAuction;
  let owner;
  let addr1;
  let addr2;

  beforeEach(async function () {
    [owner, addr1, addr2] = await ethers.getSigners();
    const SimpleAuction = await ethers.getContractFactory("SimpleAuction");
    simpleAuction = await SimpleAuction.deploy();
    await simpleAuction.deployed();
  });

  it("Should create an auction", async function () {
    await simpleAuction.connect(addr1).createAuction(
      "Test Item",
      "A test item for auction",
      ethers.utils.parseEther("1"),
      3600 // 1 hour
    );
    
    const auction = await simpleAuction.getAuction(0);
    expect(auction.itemName).to.equal("Test Item");
    expect(auction.startingPrice).to.equal(ethers.utils.parseEther("1"));
  });

  it("Should allow bidding", async function () {
    await simpleAuction.connect(addr1).createAuction(
      "Test Item",
      "A test item for auction",
      ethers.utils.parseEther("1"),
      3600
    );
    
    await simpleAuction.connect(addr2).placeBid(0, { value: ethers.utils.parseEther("2") });
    const auction = await simpleAuction.getAuction(0);
    expect(auction.highestBid).to.equal(ethers.utils.parseEther("2"));
    expect(auction.highestBidder).to.equal(addr2.address);
  });

  it("Should prevent low bids", async function () {
    await simpleAuction.connect(addr1).createAuction(
      "Test Item",
      "A test item for auction",
      ethers.utils.parseEther("1"),
      3600
    );
    
    await expect(simpleAuction.connect(addr2).placeBid(0, { value: ethers.utils.parseEther("0.5") }))
      .to.be.revertedWith("Bid must be at least starting price");
  });
});
