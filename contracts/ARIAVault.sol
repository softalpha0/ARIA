// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC4626.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

interface IDecisionLog {
    function log(
        bytes32 reasoningHash,
        uint256 usdyAlloc,
        uint256 methAlloc,
        string calldata signal
    ) external;
}

contract ARIAVault is ERC4626, Ownable {
    using SafeERC20 for IERC20;

    address public agent;
    address public decisionLog;

    IERC20 public usdy;
    IERC20 public meth;

    // Allocations in basis points (10000 = 100%)
    uint256 public usdyAllocation = 7000; // 70% default
    uint256 public methAllocation = 3000; // 30% default

    uint256 public totalRebalances;
    uint256 public lastRebalanceAt;

    event Rebalanced(
        uint256 indexed rebalanceId,
        uint256 usdyAllocation,
        uint256 methAllocation,
        bytes32 reasoningHash,
        string signal,
        uint256 timestamp
    );

    event AgentUpdated(address indexed oldAgent, address indexed newAgent);

    modifier onlyAgent() {
        require(msg.sender == agent || msg.sender == owner(), "ARIA: not authorized");
        _;
    }

    constructor(
        IERC20 _asset,
        address _usdy,
        address _meth,
        address _agent,
        address _decisionLog
    )
        ERC4626(_asset)
        ERC20("ARIA Vault Share", "ariaUSD")
        Ownable(msg.sender)
    {
        usdy = IERC20(_usdy);
        meth = IERC20(_meth);
        agent = _agent;
        decisionLog = _decisionLog;
    }

    // Called by AI agent to rebalance allocations
    // reasoningHash: keccak256 of the full AI reasoning JSON stored off-chain
    // signal: short human-readable label e.g. "high_volatility" or "usdy_apr_up"
    function rebalance(
        uint256 newUsdyAllocation,
        uint256 newMethAllocation,
        bytes32 reasoningHash,
        string calldata signal
    ) external onlyAgent {
        require(newUsdyAllocation + newMethAllocation == 10000, "ARIA: allocations must sum to 100%");

        usdyAllocation = newUsdyAllocation;
        methAllocation = newMethAllocation;
        lastRebalanceAt = block.timestamp;
        totalRebalances++;

        emit Rebalanced(
            totalRebalances,
            newUsdyAllocation,
            newMethAllocation,
            reasoningHash,
            signal,
            block.timestamp
        );

        IDecisionLog(decisionLog).log(reasoningHash, newUsdyAllocation, newMethAllocation, signal);
    }

    function setAgent(address newAgent) external onlyOwner {
        emit AgentUpdated(agent, newAgent);
        agent = newAgent;
    }

    function setDecisionLog(address newDecisionLog) external onlyOwner {
        decisionLog = newDecisionLog;
    }

    // Returns total value: idle USDC + USDY holdings + mETH holdings
    // In production, mETH value would be converted via oracle
    function totalAssets() public view override returns (uint256) {
        return IERC20(asset()).balanceOf(address(this))
            + usdy.balanceOf(address(this))
            + meth.balanceOf(address(this));
    }

    function getAllocations() external view returns (uint256 usdy_, uint256 meth_) {
        return (usdyAllocation, methAllocation);
    }
}
