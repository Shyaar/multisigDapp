// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

library Events {
 
 event SignatoryAdded(address indexed who);
    event SignatoryRemoved(address indexed who);
    event ThresholdUpdated(uint256 oldThreshold, uint256 newThreshold);
    event ProposalCreated(uint256 indexed proposalId, address indexed proposer, address indexed to, uint256 amount, string reason);
    event ProposalApproved(uint256 indexed proposalId, address indexed approver, uint256 approvals);
    event ProposalExecuted(uint256 indexed proposalId, address indexed executor);


}