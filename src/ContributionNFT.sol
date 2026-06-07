// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

contract ContributionNFT {
    string public name = "Contribution Proof";
    string public symbol = "CPROOF";

    struct Contribution {
        uint256 campaignId;
        uint256 amount;
        address contributor;
    }

    address public owner;
    address public crowdfundingContract;
    uint256 public nextTokenId;

    mapping(uint256 => address) public ownerOf;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => Contribution) public contributionDetails;

    event ContributionNftMinted(
        uint256 indexed tokenId,
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount
    );

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyCrowdfunding() {
        require(msg.sender == crowdfundingContract, "Only crowdfunding contract");
        _;
    }

    function setCrowdfundingContract(address _crowdfundingContract) external onlyOwner {
        require(crowdfundingContract == address(0), "Crowdfunding already set");
        require(_crowdfundingContract != address(0), "Invalid crowdfunding address");

        crowdfundingContract = _crowdfundingContract;
    }

    function mintContributionNft(
        uint256 campaignId,
        uint256 amount,
        address contributor
    )
        external
        onlyCrowdfunding
        returns (uint256 tokenId)
    {
        require(contributor != address(0), "Invalid contributor");
        require(amount > 0, "Amount must be greater than zero");

        tokenId = nextTokenId;
        nextTokenId++;

        ownerOf[tokenId] = contributor;
        balanceOf[contributor]++;
        contributionDetails[tokenId] = Contribution({
            campaignId: campaignId,
            amount: amount,
            contributor: contributor
        });

        emit ContributionNftMinted(tokenId, campaignId, contributor, amount);
    }
}
