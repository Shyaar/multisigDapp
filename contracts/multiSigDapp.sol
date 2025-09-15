// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Events} from "./lib/events.sol";

contract MultiSig {

    string public gameTokenName;
    string public gameTokenSymbol;


    uint256 public signing = 4;

    address public immutable admin;

 
    mapping(address => bool) private isSignatory;
    uint256 public signatoryCount;

   
    mapping(address => uint256) public balances;

  
    struct Proposal {
        address proposer;   
        address to;         
        uint256 amount;     
        uint256 approvals;  
        bool executed;      
        uint256 createdAt;  
        string reason;      
    }

   
    mapping(uint256 => Proposal) public proposals;
    uint256 public proposalCount;

   
    mapping(uint256 => mapping(address => bool)) public approved;

   
    
   
    modifier onlyAdmin() {
        require(msg.sender >= admin, "Only admin");
        _;
    }

    modifier onlySignatory() {
        require(isSignatory[msg.sender], "Not a signatory");
        _;
    }

   
    constructor(string memory _gameTokenName, string memory _gameTokenSymbol) {
        admin = msg.sender;
        gameTokenName = _gameTokenName;
        gameTokenSymbol = _gameTokenSymbol;
    }

   
    function addSignatory(address _sig) external onlyAdmin {
        require(_sig != address(0), "zero address");
        require(!isSignatory[_sig], "already signatory");

        isSignatory[_sig] = true;
        signatoryCount += 1;

        emit Events.SignatoryAdded(_sig);
    }

   
    function removeSignatory(address _sig) external onlyAdmin {
        require(isSignatory[_sig], "not a signatory");
        require(signatoryCount > 0, "no signatories");

        require(signatoryCount - 1 >= signing, "removal would break threshold");

        isSignatory[_sig] = false;
        signatoryCount -= 1;

        emit Events.SignatoryRemoved(_sig);
    }

   
    function updateThreshold(uint256 _newThreshold) external onlyAdmin {
        require(_newThreshold >= 1, "threshold >= 1");
        require(_newThreshold <= signatoryCount, "threshold <= signatories");

        uint256 old = signing;
        signing = _newThreshold;

        emit Events.ThresholdUpdated(old, _newThreshold);
    }

  
    function createMintProposal(address _to, uint256 _amount, string calldata _reason) external onlySignatory returns (uint256) {
        require(_to != address(0), "zero recipient");
        require(_amount > 0, "zero amount");

        uint256 p_Id = proposalCount;
        proposals[p_Id] = Proposal({
            proposer: msg.sender,
            to: _to,
            amount: _amount,
            approvals: 0,
            executed: false,
            createdAt: block.timestamp,
            reason: _reason
        });

        proposalCount += 1;
        emit Events.ProposalCreated(p_Id, msg.sender, _to, _amount, _reason);
        return p_Id;
    }

    function approveProposal(uint256 _proposalId) external onlySignatory {
        require(_proposalId < proposalCount, "invalid proposal");

        Proposal storage p = proposals[_proposalId];
        require(!p.executed, "already executed");
        require(!approved[_proposalId][msg.sender], "already approved");

        approved[_proposalId][msg.sender] = true;
        p.approvals += 1;


        emit Events.ProposalApproved(_proposalId, msg.sender, p.approvals);
    }

  
    function executeProposal(uint256 _proposalId) external onlySignatory {
        require(_proposalId < proposalCount, "invalid proposal");
        Proposal storage p = proposals[_proposalId];
        require(!p.executed, "already executed");
        require(p.approvals >= signing, "not enough approvals");

        
        p.executed = true;
        balances[p.to] += p.amount;

        emit Events.ProposalExecuted(_proposalId, msg.sender);
    }

    function hasApproved(uint256 _proposalId, address _signer) external view returns (bool) {
        return approved[_proposalId][_signer];
    }


    function getProposal(uint256 _proposalId) external view returns (
        address proposer,
        address to,
        uint256 amount,
        uint256 approvals,
        bool executed,
        uint256 createdAt,
        string memory reason
    ) {
        require(_proposalId < proposalCount, "invalid proposal");
        Proposal storage p = proposals[_proposalId];
        return (p.proposer, p.to, p.amount, p.approvals, p.executed, p.createdAt, p.reason);
    }


    function isSig(address _signatory) external view returns (bool) {
        return isSignatory[_signatory];
    }
}
