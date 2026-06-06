// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

contract Crowdfunding {
    struct Campaign {
        address creator;
        uint256 goal;
        uint256 deadline;
        uint256 amountRaised;
        bool withdrawn;

    }
    function createCampaign(
        uint256 goal,
        uint256 duration
    )
        external
        payable
    {
// Funding goal

// Deadline

}
    function contribute(
        uint256 campaignId
    )
        external
        payable
    {
        // Records contribution

        // Updates amount raised

        // Mint NFT proof of contribution
    }
    function withdrawFunds(
        uint256 campaignId
    )
        external
    {
        // Deadline reached

        // Goal reached
    }
    function refund(
        uint256 campaignId
    )
        external
    {
        // Deadline reached

        // Goal not reached

        // Refund contribution
    }
    function getCampaignStatus(
        uint256 campaignId
    )
        external
        view
    {

    }  
    



}