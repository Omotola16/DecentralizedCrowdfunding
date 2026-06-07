// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Test} from "forge-std/Test.sol";
import {Crowdfunding} from "../src/Crowdfunding.sol";
import {ContributionNFT} from "../src/ContributionNFT.sol";

contract CrowdfundingTest is Test {
    Crowdfunding public crowdfunding;
    ContributionNFT public contributionNFT;

    address public creator = address(1);
    address public contributor = address(2);
    uint256 public constant GOAL = 5 ether;
    uint256 public constant DURATION = 7 days;

    function setUp() public {
        contributionNFT = new ContributionNFT();
        crowdfunding = new Crowdfunding(address(contributionNFT));
        contributionNFT.setCrowdfundingContract(address(crowdfunding));

        vm.deal(creator, 10 ether);
        vm.deal(contributor, 10 ether);
    }

    function testCreateCampaign() public {
        vm.prank(creator);
        uint256 campaignId = crowdfunding.createCampaign(GOAL, DURATION);

        (
            address campaignCreator,
            uint256 goal,
            uint256 deadline,
            uint256 amountRaised,
            bool withdrawn
        ) = crowdfunding.campaigns(campaignId);

        assertEq(campaignId, 0);
        assertEq(campaignCreator, creator);
        assertEq(goal, GOAL);
        assertEq(deadline, block.timestamp + DURATION);
        assertEq(amountRaised, 0);
        assertFalse(withdrawn);
    }

    function testContributeMintsNftAndTracksContribution() public {
        uint256 campaignId = _createCampaign();

        vm.prank(contributor);
        crowdfunding.contribute{value: 1 ether}(campaignId);

        assertEq(crowdfunding.contributions(campaignId, contributor), 1 ether);
        assertEq(contributionNFT.ownerOf(0), contributor);
        assertEq(contributionNFT.balanceOf(contributor), 1);
    }

    function testWithdrawFunds() public {
        uint256 campaignId = _createCampaign();

        vm.prank(contributor);
        crowdfunding.contribute{value: GOAL}(campaignId);

        vm.warp(block.timestamp + DURATION);

        uint256 creatorBalanceBefore = creator.balance;

        vm.prank(creator);
        crowdfunding.withdrawFunds(campaignId);

        assertEq(creator.balance, creatorBalanceBefore + GOAL);

        (, , , , bool withdrawn) = crowdfunding.campaigns(campaignId);
        assertTrue(withdrawn);
    }

    function testOnlyCreatorCanWithdraw() public {
        uint256 campaignId = _createCampaign();

        vm.prank(contributor);
        crowdfunding.contribute{value: GOAL}(campaignId);

        vm.warp(block.timestamp + DURATION);

        vm.prank(contributor);
        vm.expectRevert("Only creator can withdraw");
        crowdfunding.withdrawFunds(campaignId);
    }

    function testRefund() public {
        uint256 campaignId = _createCampaign();

        vm.prank(contributor);
        crowdfunding.contribute{value: 1 ether}(campaignId);

        vm.warp(block.timestamp + DURATION);

        uint256 contributorBalanceBefore = contributor.balance;

        vm.prank(contributor);
        crowdfunding.refund(campaignId);

        assertEq(contributor.balance, contributorBalanceBefore + 1 ether);
        assertEq(crowdfunding.contributions(campaignId, contributor), 0);
    }

    function testCannotRefundSuccessfulCampaign() public {
        uint256 campaignId = _createCampaign();

        vm.prank(contributor);
        crowdfunding.contribute{value: GOAL}(campaignId);

        vm.warp(block.timestamp + DURATION);

        vm.prank(contributor);
        vm.expectRevert("Goal was reached");
        crowdfunding.refund(campaignId);
    }

    function testCampaignStatus() public {
        uint256 campaignId = _createCampaign();

        assertEq(
            uint256(crowdfunding.getCampaignStatus(campaignId)),
            uint256(Crowdfunding.CampaignStatus.Active)
        );

        vm.prank(contributor);
        crowdfunding.contribute{value: GOAL}(campaignId);

        vm.warp(block.timestamp + DURATION);

        assertEq(
            uint256(crowdfunding.getCampaignStatus(campaignId)),
            uint256(Crowdfunding.CampaignStatus.Successful)
        );
    }

    function _createCampaign() internal returns (uint256 campaignId) {
        vm.prank(creator);
        campaignId = crowdfunding.createCampaign(GOAL, DURATION);
    }

}
