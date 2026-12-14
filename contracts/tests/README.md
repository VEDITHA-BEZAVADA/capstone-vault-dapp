# SecureVault Capstone dApp

A full-stack decentralized application built on `SecureVault.sol` and deployed to the **Ethereum Sepolia** testnet. Supports both an in-browser **Burner Wallet (no extension required)** and standard browser extension wallets (MetaMask, Coinbase Wallet, Rabby), complete with transaction pending states and user-friendly error handling.

## Live Demo & Deployment Details
- **Live Frontend (GitHub Pages):** https://veditha-bezavada.github.io/capstone-vault-dapp/
- **Network:** Ethereum Sepolia Testnet (`Chain ID: 11155111`)
- **Deployed Contract Address:** `0xYOUR_DEPLOYED_SEPOLIA_CONTRACT_ADDRESS`
- **Block Explorer:** https://sepolia.etherscan.io/address/0xYOUR_DEPLOYED_SEPOLIA_CONTRACT_ADDRESS

## Features Implemented
- **Dual Wallet Connection:** 1-click ephemeral Sepolia Burner Wallet (no browser extension required) plus EIP-1193 browser wallet support with Sepolia network validation.
- **Pending States & Transaction Lifecycle:** Displays animated pending banners while signing and waiting for block confirmation (`tx.wait()`), along with direct Sepolia Etherscan transaction links.
- **Error Handling:** Surfaces clear human-readable messages for user signature rejections, insufficient funds, zero-balance withdrawals, and smart contract reverts.
- **Security Hardening:** Backed by OpenZeppelin `ReentrancyGuard`, `Ownable`, Checks-Effects-Interactions, and pull-payment reward claims.
