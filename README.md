# Decentralized Crowdfunding Platform

## Project Overview

This project is a decentralized crowdfunding platform built with Solidity and Foundry.

The platform allows users to create fundraising campaigns. Backers contribute funds to campaigns, receive NFT as proof of contribution. Funds are withdrawn when campaign goals are met. Backers recover funds when campaigns fail to reach their funding goals and deadline is passed.

## Project Status

This repository currently contains the skeletal framework of the project.

The framework includes:

* Contract structure
* Function definitions
* Deployment script structure
* Test framework structure
* Project architecture

Business logic implementation is pending and will be completed during the development phase.

## Contracts

### Crowdfunding.sol

Main crowdfunding contract.

Features:

* createCampaign()
* contribute()
* withdrawFunds()
* refund()
* getCampaignStatus()

### ContributionNFT.sol

NFT contract for contributor proof-of-participation.

Features:

* mintContributionNft()

## Test Structure

### CrowdfundingTest.t.sol

Test framework containing placeholders for:

* Campaign creation testing
* Contribution testing
* NFT minting testing
* Withdrawal testing
* Refund testing

## Deployment

### DeployCrowdfunding.s.sol

Deployment framework outlining:

1. Deploy ContributionNFT
2. Deploy Crowdfunding
3. Link contracts together

## Future Development

The following components remain to be implemented:

* Campaign storage logic
* Contribution tracking
* NFT minting implementation
* Withdrawal conditions
* Refund mechanism
* Access control
* Event emission
* Deployment logic
* Success and failure test cases

## Technology Stack

* Solidity ^0.8.33
* Foundry
* OpenZeppelin (planned)

## Repository Structure

src/

* Crowdfunding.sol
* ContributionNFT.sol

test/

* CrowdfundingTest.t.sol

script/

* DeployCrowdfunding.s.sol

## Sepolia Deployment

Crowdfunding: https://sepolia.etherscan.io/address/0x754D7c1B9E5463AB8e3623223fdB885919e84310

ContributionNFT: https://sepolia.etherscan.io/address/0xD78d63F9D720dF755cbB979A46636e87879F1DFC
