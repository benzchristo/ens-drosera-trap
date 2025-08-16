# Drosera Trap Project

This project contains a simple Drosera trap implemented using the Foundry framework. The trap is designed to monitor the status of a response contract and trigger a response when certain conditions are met.

## Project Structure

- **`src/`**: Contains the Solidity source code for the trap and response contracts.
  - **`Trap.sol`**: The main trap contract that implements the `ITrap` interface. It collects data from the response contract and determines if a response should be triggered.
  - **`ResponseProtocol.sol`**: A sample response contract that the trap monitors.
- **`test/`**: Contains the test suite for the trap contract.
  - **`Trap.t.sol`**: Tests for the `Trap.sol` contract, using Foundry's testing framework.
- **`scripts/`**: Contains deployment scripts.
  - **`DeployResponseProtocol.s.sol`**: A script to deploy the `ResponseProtocol` contract using Foundry.
- **`drosera.toml`**: The main configuration file for deploying the trap using the Drosera CLI.
- **`foundry.toml`**: The configuration file for the Foundry toolchain.
- **`remappings.txt`**: A file that provides import remappings for the Solidity compiler.
- **`package.json`**: The project's metadata and dependencies (used for installing Solidity libraries via `forge install`).

## Getting Started

### Prerequisites

- [Foundry](https://getfoundry.sh/): A blazing fast, portable, and modular toolkit for Ethereum application development.

### Installation

1.  **Clone the repository:**
    ```bash
    git clone <your-repo-url>
    cd <your-repo-name>
    ```

2.  **Install dependencies:**
    This project uses Foundry to manage dependencies. Run the following command to install the necessary libraries:
    ```bash
    forge install
    ```

### Testing

To run the test suite, use the following command:

```bash
forge test
```

All tests should pass, verifying that the trap's logic is correct.

## Deployment

The deployment process is split into two parts: deploying the response contract and deploying the trap contract.

### 1. Deploy the Response Contract

The `ResponseProtocol.sol` contract (or your own response contract) must be deployed to the target network before deploying the trap.

1.  **Set your private key:**
    Export your wallet's private key as an environment variable. **NOTE:** Be careful with your private key. Do not commit it to version control.
    ```bash
    export PRIVATE_KEY=<your-private-key>
    ```

2.  **Run the deployment script:**
    Use the following command to deploy the response contract. Replace `<rpc-url>` with the RPC URL of the target network (e.g., the Hoodi network).
    ```bash
    forge script scripts/DeployResponseProtocol.s.sol --rpc-url <rpc-url> --broadcast
    ```
    Take note of the deployed contract address.

### 2. Deploy the Trap Contract

The trap contract is deployed using the Drosera CLI.

1.  **Update `drosera.toml`:**
    Open the `drosera.toml` file and update the following fields:
    - `response_contract`: Set this to the address of the `ResponseProtocol` contract you just deployed.
    - `whitelist`: Add the address of the deployer (or any other authorized addresses) to the whitelist.

2.  **Run the Drosera CLI:**
    Follow the official Drosera documentation to deploy the trap using their CLI tools. You will need to point the CLI to your `drosera.toml` file.

## How It Works

-   **`Trap.sol`**:
    -   The `collect()` function is called by the Drosera network's operators. It checks the `isActive()` status of the `RESPONSE_CONTRACT` (hardcoded in the contract).
    -   The `shouldRespond()` function is called by the Drosera network's decider. It analyzes the collected data and returns `true` if the `isActive` flag is true, triggering a response.
-   **`ResponseProtocol.sol`**:
    -   This is a simple contract with a public `isActive` function that the trap monitors. In a real-world scenario, this would be a more complex contract that your trap is designed to protect or interact with.