// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract SimpleAuction {
    address public owner;
    uint256 public auctionId;
    
    struct Auction {
        uint256 id;
        string itemName;
        string description;
        uint256 startingPrice;
        uint256 highestBid;
        address highestBidder;
        uint256 endTime;
        bool ended;
        address seller;
    }
    
    mapping(uint256 => Auction) public auctions;
    mapping(uint256 => mapping(address => uint256)) public bids;
    
    event AuctionCreated(uint256 indexed auctionId, string itemName, uint256 startingPrice, uint256 endTime);
    event BidPlaced(uint256 indexed auctionId, address bidder, uint256 amount);
    event AuctionEnded(uint256 indexed auctionId, address winner, uint256 winningBid);
    event BidWithdrawn(uint256 indexed auctionId, address bidder, uint256 amount);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    function createAuction(
        string memory _itemName,
        string memory _description,
        uint256 _startingPrice,
        uint256 _duration
    ) external returns (uint256) {
        require(_startingPrice > 0, "Starting price must be greater than 0");
        require(_duration > 0, "Duration must be greater than 0");
        
        uint256 endTime = block.timestamp + _duration;
        
        auctions[auctionId] = Auction({
            id: auctionId,
            itemName: _itemName,
            description: _description,
            startingPrice: _startingPrice,
            highestBid: 0,
            highestBidder: address(0),
            endTime: endTime,
            ended: false,
            seller: msg.sender
        });
        
        emit AuctionCreated(auctionId, _itemName, _startingPrice, endTime);
        return auctionId++;
    }
    
    function placeBid(uint256 _auctionId) external payable {
        require(_auctionId < auctionId, "Invalid auction ID");
        Auction storage auction = auctions[_auctionId];
        require(!auction.ended, "Auction has ended");
        require(block.timestamp < auction.endTime, "Auction time expired");
        require(msg.value > auction.highestBid, "Bid must be higher than current highest bid");
        require(msg.value >= auction.startingPrice, "Bid must be at least starting price");
        
        // Refund previous highest bidder
        if (auction.highestBidder != address(0)) {
            bids[_auctionId][auction.highestBidder] += auction.highestBid;
        }
        
        auction.highestBid = msg.value;
        auction.highestBidder = msg.sender;
        
        emit BidPlaced(_auctionId, msg.sender, msg.value);
    }
    
    function endAuction(uint256 _auctionId) external {
        require(_auctionId < auctionId, "Invalid auction ID");
        Auction storage auction = auctions[_auctionId];
        require(!auction.ended, "Auction already ended");
        require(block.timestamp >= auction.endTime, "Auction not yet ended");
        
        auction.ended = true;
        
        if (auction.highestBidder != address(0)) {
            // Transfer funds to seller
            payable(auction.seller).transfer(auction.highestBid);
            emit AuctionEnded(_auctionId, auction.highestBidder, auction.highestBid);
        }
    }
    
    function withdrawBid(uint256 _auctionId) external {
        require(_auctionId < auctionId, "Invalid auction ID");
        Auction storage auction = auctions[_auctionId];
        require(auction.ended, "Auction not ended");
        require(bids[_auctionId][msg.sender] > 0, "No bid to withdraw");
        require(msg.sender != auction.highestBidder, "Winner cannot withdraw");
        
        uint256 amount = bids[_auctionId][msg.sender];
        bids[_auctionId][msg.sender] = 0;
        
        payable(msg.sender).transfer(amount);
        
        emit BidWithdrawn(_auctionId, msg.sender, amount);
    }
    
    function getAuction(uint256 _auctionId) external view returns (
        uint256 id,
        string memory itemName,
        string memory description,
        uint256 startingPrice,
        uint256 highestBid,
        address highestBidder,
        uint256 endTime,
        bool ended,
        address seller
    ) {
        require(_auctionId < auctionId, "Invalid auction ID");
        Auction memory auction = auctions[_auctionId];
        return (
            auction.id,
            auction.itemName,
            auction.description,
            auction.startingPrice,
            auction.highestBid,
            auction.highestBidder,
            auction.endTime,
            auction.ended,
            auction.seller
        );
    }
}
