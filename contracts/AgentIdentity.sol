// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract AgentIdentity is ERC721, Ownable {
    struct AgentProfile {
        string name;
        string modelId;
        uint256 totalDecisions;
        uint256 mintedAt;
        bool active;
    }

    mapping(uint256 => AgentProfile) public profiles;
    mapping(address => uint256) public agentTokenId;
    uint256 public totalAgents;

    event AgentMinted(uint256 indexed tokenId, address indexed agent, string name, string modelId);
    event DecisionRecorded(uint256 indexed tokenId, uint256 totalDecisions);
    event AgentStatusUpdated(uint256 indexed tokenId, bool active);

    constructor() ERC721("ARIA Agent Identity", "ARIA-ID") Ownable(msg.sender) {}

    function mint(
        address agent,
        string calldata name,
        string calldata modelId
    ) external onlyOwner returns (uint256) {
        require(agentTokenId[agent] == 0, "AgentIdentity: already has identity");
        totalAgents++;
        uint256 tokenId = totalAgents;
        _safeMint(agent, tokenId);
        profiles[tokenId] = AgentProfile({
            name: name,
            modelId: modelId,
            totalDecisions: 0,
            mintedAt: block.timestamp,
            active: true
        });
        agentTokenId[agent] = tokenId;
        emit AgentMinted(tokenId, agent, name, modelId);
        return tokenId;
    }

    function recordDecision(uint256 tokenId) external onlyOwner {
        require(_ownerOf(tokenId) != address(0), "AgentIdentity: token does not exist");
        profiles[tokenId].totalDecisions++;
        emit DecisionRecorded(tokenId, profiles[tokenId].totalDecisions);
    }

    function setActive(uint256 tokenId, bool active) external onlyOwner {
        profiles[tokenId].active = active;
        emit AgentStatusUpdated(tokenId, active);
    }

    function getProfile(uint256 tokenId) external view returns (AgentProfile memory) {
        return profiles[tokenId];
    }
}
