// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

contract ContributionNFT {
    struct Contribution {
        uint256 campaignId;
        uint256 amount;
        address contributor;
    }
    function mintContributionNft(
        uint256 campaignId,
        uint256 amount,
        address contributor
    )
      external {
        // Mint NFT to contributor
        // Store contribution details
      }  

}