// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {ContributionNFT} from "./ContributionNFT.sol";

contract Crowdfunding {
    struct Campaign {
        address creator;
        uint256 goal;
        uint256 deadline;
        uint256 amountRaised;
        bool withdrawn;
    }

    enum CampaignStatus {
        Active,
        Successful,
        Failed,
        Withdrawn
    }

    ContributionNFT public immutable contributionNFT;

    Campaign[] public campaigns;
    mapping(uint256 => mapping(address => uint256)) public contributions;

    event CampaignCreated(
        uint256 indexed campaignId,
        address indexed creator,
        uint256 goal,
        uint256 deadline
    );
    event ContributionMade(
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount,
        uint256 tokenId
    );
    event FundsWithdrawn(
        uint256 indexed campaignId,
        address indexed creator,
        uint256 amount
    );
    event RefundClaimed(
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount
    );

    constructor(address contributionNftAddress) {
        require(contributionNftAddress != address(0), "Invalid NFT address");

        contributionNFT = ContributionNFT(contributionNftAddress);
    }

    function createCampaign(
        uint256 goal,
        uint256 duration
    )
        external
        returns (uint256 campaignId)
    {
        require(goal > 0, "Goal must be greater than zero");
        require(duration > 0, "Duration must be greater than zero");

        campaignId = campaigns.length;
        uint256 deadline = block.timestamp + duration;

        campaigns.push(Campaign({
            creator: msg.sender,
            goal: goal,
            deadline: deadline,
            amountRaised: 0,
            withdrawn: false
        }));

        emit CampaignCreated(campaignId, msg.sender, goal, deadline);
    }

    function contribute(
        uint256 campaignId
    )
        external
        payable
    {
        Campaign storage campaign = _getCampaign(campaignId);

        require(block.timestamp < campaign.deadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than zero");

        contributions[campaignId][msg.sender] += msg.value;
        campaign.amountRaised += msg.value;

        uint256 tokenId = contributionNFT.mintContributionNft(
            campaignId,
            msg.value,
            msg.sender
        );

        emit ContributionMade(campaignId, msg.sender, msg.value, tokenId);
    }

    function withdrawFunds(
        uint256 campaignId
    )
        external
    {
        Campaign storage campaign = _getCampaign(campaignId);

        require(msg.sender == campaign.creator, "Only creator can withdraw");
        require(block.timestamp >= campaign.deadline, "Campaign is still active");
        require(campaign.amountRaised >= campaign.goal, "Goal not reached");
        require(!campaign.withdrawn, "Funds already withdrawn");

        campaign.withdrawn = true;
        uint256 amount = campaign.amountRaised;

        (bool success, ) = campaign.creator.call{value: amount}("");
        require(success, "Withdrawal failed");

        emit FundsWithdrawn(campaignId, campaign.creator, amount);
    }

    function refund(
        uint256 campaignId
    )
        external
    {
        Campaign storage campaign = _getCampaign(campaignId);

        require(block.timestamp >= campaign.deadline, "Campaign is still active");
        require(campaign.amountRaised < campaign.goal, "Goal was reached");

        uint256 contribution = contributions[campaignId][msg.sender];
        require(contribution > 0, "No contribution to refund");

        contributions[campaignId][msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: contribution}("");
        require(success, "Refund failed");

        emit RefundClaimed(campaignId, msg.sender, contribution);
    }

    function getCampaignStatus(
        uint256 campaignId
    )
        external
        view
        returns (CampaignStatus)
    {
        Campaign storage campaign = _getCampaign(campaignId);

        if (campaign.withdrawn) {
            return CampaignStatus.Withdrawn;
        }

        if (block.timestamp < campaign.deadline) {
            return CampaignStatus.Active;
        }

        if (campaign.amountRaised >= campaign.goal) {
            return CampaignStatus.Successful;
        }

        return CampaignStatus.Failed;
    }

    function getCampaignCount() external view returns (uint256) {
        return campaigns.length;
    }

    function _getCampaign(uint256 campaignId)
        internal
        view
        returns (Campaign storage)
    {
        require(campaignId < campaigns.length, "Campaign does not exist");

        return campaigns[campaignId];
    }
}
