// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Script} from "forge-std/Script.sol";
import {Crowdfunding} from "../src/Crowdfunding.sol";
import {ContributionNFT} from "../src/ContributionNFT.sol";

contract DeployCrowdfunding is Script {

    function run() external returns (Crowdfunding, ContributionNFT) {
        vm.startBroadcast();

        ContributionNFT contributionNFT = new ContributionNFT();
        Crowdfunding crowdfunding = new Crowdfunding(address(contributionNFT));
        contributionNFT.setCrowdfundingContract(address(crowdfunding));

        vm.stopBroadcast();

        return (crowdfunding, contributionNFT);
    } 
}
