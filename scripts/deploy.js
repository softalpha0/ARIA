const { ethers } = require("ethers");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

const NETWORK = process.argv[2] === "mainnet"
    ? "https://rpc.mantle.xyz"
    : "https://mantle-sepolia.drpc.org";

function getArtifact(name) {
    const p = path.join(__dirname, `../artifacts/contracts/${name}.sol/${name}.json`);
    return JSON.parse(fs.readFileSync(p));
}

async function deploy(factory, ...args) {
    const tx = await factory.getDeployTransaction(...args);
    const sent = await factory.runner.sendTransaction(tx);
    const receipt = await sent.wait();
    return factory.attach(receipt.contractAddress);
}

async function main() {
    const provider = new ethers.JsonRpcProvider(NETWORK);
    const wallet = new ethers.Wallet(process.env.PRIVATE_KEY, provider);

    console.log("Deploying with:", wallet.address);
    console.log("Balance:", ethers.formatEther(await provider.getBalance(wallet.address)), "MNT");

    const MockERC20Art = getArtifact("MockERC20");
    const DecisionLogArt = getArtifact("DecisionLog");
    const AgentIdentityArt = getArtifact("AgentIdentity");
    const ARIAVaultArt = getArtifact("ARIAVault");

    const MockERC20 = new ethers.ContractFactory(MockERC20Art.abi, MockERC20Art.bytecode, wallet);
    const DecisionLogFactory = new ethers.ContractFactory(DecisionLogArt.abi, DecisionLogArt.bytecode, wallet);
    const AgentIdentityFactory = new ethers.ContractFactory(AgentIdentityArt.abi, AgentIdentityArt.bytecode, wallet);
    const ARIAVaultFactory = new ethers.ContractFactory(ARIAVaultArt.abi, ARIAVaultArt.bytecode, wallet);

    const AGENT_ADDRESS = process.env.AGENT_ADDRESS || wallet.address;

    console.log("Deploying Mock USDC...");
    const usdc = await MockERC20.deploy("USD Coin", "USDC", 6);
    await usdc.waitForDeployment();
    console.log("Mock USDC:", await usdc.getAddress());

    console.log("Deploying Mock USDY...");
    const usdy = await MockERC20.deploy("Ondo USDY", "USDY", 18);
    await usdy.waitForDeployment();
    console.log("Mock USDY:", await usdy.getAddress());

    console.log("Deploying Mock mETH...");
    const meth = await MockERC20.deploy("Mantle Staked ETH", "mETH", 18);
    await meth.waitForDeployment();
    console.log("Mock mETH:", await meth.getAddress());

    console.log("Deploying DecisionLog...");
    const decisionLog = await DecisionLogFactory.deploy();
    await decisionLog.waitForDeployment();
    console.log("DecisionLog:", await decisionLog.getAddress());

    console.log("Deploying AgentIdentity...");
    const agentIdentity = await AgentIdentityFactory.deploy();
    await agentIdentity.waitForDeployment();
    console.log("AgentIdentity:", await agentIdentity.getAddress());

    console.log("Deploying ARIAVault...");
    const ariaVault = await ARIAVaultFactory.deploy(
        await usdc.getAddress(),
        await usdy.getAddress(),
        await meth.getAddress(),
        AGENT_ADDRESS,
        await decisionLog.getAddress()
    );
    await ariaVault.waitForDeployment();
    console.log("ARIAVault:", await ariaVault.getAddress());

    console.log("Authorizing vault...");
    await (await decisionLog.authorizeVault(await ariaVault.getAddress())).wait();

    console.log("Minting agent identity...");
    await (await agentIdentity.mint(AGENT_ADDRESS, "ARIA-v1", "z.ai/glm-4-plus")).wait();

    console.log("\n--- Copy these to your .env ---");
    console.log(`USDC_ADDRESS=${await usdc.getAddress()}`);
    console.log(`USDY_ADDRESS=${await usdy.getAddress()}`);
    console.log(`METH_ADDRESS=${await meth.getAddress()}`);
    console.log(`VAULT_ADDRESS=${await ariaVault.getAddress()}`);
    console.log(`DECISION_LOG_ADDRESS=${await decisionLog.getAddress()}`);
    console.log(`AGENT_IDENTITY_ADDRESS=${await agentIdentity.getAddress()}`);
}

main().catch((e) => { console.error(e); process.exit(1); });
