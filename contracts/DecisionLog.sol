// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract DecisionLog is Ownable {
    struct Decision {
        bytes32 reasoningHash;
        uint256 usdyAlloc;
        uint256 methAlloc;
        string signal;
        uint256 timestamp;
        address vault;
    }

    mapping(uint256 => Decision) public decisions;
    mapping(address => bool) public authorizedVaults;
    uint256 public totalDecisions;

    event DecisionLogged(
        uint256 indexed id,
        bytes32 reasoningHash,
        uint256 usdyAlloc,
        uint256 methAlloc,
        string signal,
        address vault,
        uint256 timestamp
    );

    modifier onlyVault() {
        require(authorizedVaults[msg.sender], "DecisionLog: not authorized");
        _;
    }

    constructor() Ownable(msg.sender) {}

    function authorizeVault(address vault) external onlyOwner {
        authorizedVaults[vault] = true;
    }

    function revokeVault(address vault) external onlyOwner {
        authorizedVaults[vault] = false;
    }

    function log(
        bytes32 reasoningHash,
        uint256 usdyAlloc,
        uint256 methAlloc,
        string calldata signal
    ) external onlyVault {
        totalDecisions++;
        decisions[totalDecisions] = Decision({
            reasoningHash: reasoningHash,
            usdyAlloc: usdyAlloc,
            methAlloc: methAlloc,
            signal: signal,
            timestamp: block.timestamp,
            vault: msg.sender
        });

        emit DecisionLogged(
            totalDecisions,
            reasoningHash,
            usdyAlloc,
            methAlloc,
            signal,
            msg.sender,
            block.timestamp
        );
    }

    function getDecision(uint256 id) external view returns (Decision memory) {
        return decisions[id];
    }

    function getLatestDecisions(uint256 count) external view returns (Decision[] memory) {
        uint256 start = totalDecisions > count ? totalDecisions - count + 1 : 1;
        uint256 length = totalDecisions - start + 1;
        Decision[] memory result = new Decision[](length);
        for (uint256 i = 0; i < length; i++) {
            result[i] = decisions[start + i];
        }
        return result;
    }
}
