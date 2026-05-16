require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

const PRIVATE_KEY = process.env.PRIVATE_KEY || "0x0000000000000000000000000000000000000000000000000000000000000001";

module.exports = {
    solidity: {
        version: "0.8.24",
        settings: {
            optimizer: { enabled: true, runs: 200 },
            evmVersion: "cancun",
        },
    },
    networks: {
        mantleTestnet: {
            url: "https://mantle-sepolia.drpc.org",
            accounts: [PRIVATE_KEY],
            chainId: 5003,
            timeout: 60000,
        },
        mantleMainnet: {
            url: "https://rpc.mantle.xyz",
            accounts: [PRIVATE_KEY],
            chainId: 5000,
            timeout: 60000,
        },
    },
};
