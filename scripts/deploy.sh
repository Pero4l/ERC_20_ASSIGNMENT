#!/bin/bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' 

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   ERC20 Token Deployment Script${NC}"
echo -e "${BLUE}========================================${NC}\n"

TOKEN_NAME="MyToken"
TOKEN_SYMBOL="MTK"
DECIMALS=18
INITIAL_SUPPLY="1000000000000000000000000"  
RECIPIENT_ADDRESS="0x1234567890123456789012345678901234567890"

echo "Select network:"
echo "1) Sepolia Testnet"
echo "2) Mainnet"
echo "3) Local Devnet"
read -p "Enter choice [1-3]: " network_choice

case $network_choice in
    1)
        NETWORK="sepolia"
        RPC_URL="https://starknet-sepolia.public.blastapi.io"
        echo -e "${GREEN}Deploying to Sepolia Testnet${NC}\n"
        ;;
    2)
        NETWORK="mainnet"
        RPC_URL="https://starknet-mainnet.public.blastapi.io"
        echo -e "${RED}WARNING: Deploying to Mainnet!${NC}\n"
        read -p "Are you sure? (yes/no): " confirm
        if [ "$confirm" != "yes" ]; then
            echo "Deployment cancelled."
            exit 1
        fi
        ;;
    3)
        NETWORK="devnet"
        RPC_URL="http://localhost:5050"
        echo -e "${GREEN}Deploying to Local Devnet${NC}\n"
        ;;
    *)
        echo -e "${RED}Invalid choice${NC}"
        exit 1
        ;;
esac

echo -e "${BLUE}Building project...${NC}"
scarb build

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi

echo -e "${GREEN}Build successful!${NC}\n"

echo -e "${BLUE}Deployment Parameters:${NC}"
echo "Token Name: $TOKEN_NAME"
echo "Token Symbol: $TOKEN_SYMBOL"
echo "Decimals: $DECIMALS"
echo "Initial Supply: $INITIAL_SUPPLY"
echo "Recipient: $RECIPIENT_ADDRESS"
echo "Network: $NETWORK"
echo ""

# Using Starkli for deployment (you need to have Starkli installed)
# Uncomment and modify the following lines when ready to deploy

# echo -e "${BLUE}Declaring contract...${NC}"
# starkli declare \
#     --network $NETWORK \
#     --rpc $RPC_URL \
#     --account ~/.starkli-wallets/deployer/account.json \
#     --keystore ~/.starkli-wallets/deployer/keystore.json \
#     target/dev/erc20_cairo_MyERC20Token.contract_class.json

# Read the class hash from the output above
# CLASS_HASH="0xYourClassHashHere"

# echo -e "${BLUE}Deploying contract...${NC}"
# starkli deploy \
#     --network $NETWORK \
#     --rpc $RPC_URL \
#     --account ~/.starkli-wallets/deployer/account.json \
#     --keystore ~/.starkli-wallets/deployer/keystore.json \
#     $CLASS_HASH \
#     str:$TOKEN_NAME \
#     str:$TOKEN_SYMBOL \
#     u8:$DECIMALS \
#     u256:$INITIAL_SUPPLY \
#     $RECIPIENT_ADDRESS

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   Deployment Information${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Contract files location:"
echo "  target/dev/erc20_cairo_MyERC20Token.contract_class.json"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. Set up your Starkli wallet and account"
echo "2. Uncomment the deployment commands in this script"
echo "3. Replace the recipient address with your actual address"
echo "4. Run this script again to deploy"
echo ""
echo -e "${BLUE}Resources:${NC}"
echo "  Starkli docs: https://book.starkli.rs/"
echo "  Starknet docs: https://docs.starknet.io/"
echo ""