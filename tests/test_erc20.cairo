
use starknet::ContractAddress;
use starknet::contract_address_const;
use snforge_std::{declare, ContractClassTrait, DeclareResultTrait};
use erc20_cairo::{IERC20Dispatcher, IERC20DispatcherTrait};

fn deploy_erc20(
    name: ByteArray,
    symbol: ByteArray,
    decimals: u8,
    initial_supply: u256,
    recipient: ContractAddress
) -> IERC20Dispatcher {
    let contract = declare("MyERC20Token").unwrap().contract_class();
    
    let mut constructor_calldata = array![];
    name.serialize(ref constructor_calldata);
    symbol.serialize(ref constructor_calldata);
    decimals.serialize(ref constructor_calldata);
    initial_supply.serialize(ref constructor_calldata);
    recipient.serialize(ref constructor_calldata);
    
    let (contract_address, _) = contract.deploy(@constructor_calldata).unwrap();
    IERC20Dispatcher { contract_address }
}



#[test]
fn test_constructor() {
    let initial_supply: u256 = 1000000_u256;
    let recipient = contract_address_const::<0x123>();
    
    let token = deploy_erc20(
        "MyToken",
        "MTK",
        18,
        initial_supply,
        recipient
    );
    
    assert(token.name() == "MyToken", 'Wrong name');
    assert(token.symbol() == "MTK", 'Wrong symbol');
    assert(token.decimals() == 18, 'Wrong decimals');
    assert(token.total_supply() == initial_supply, 'Wrong total supply');
    assert(token.balance_of(recipient) == initial_supply, 'Wrong initial balance');
}


#[test]
fn test_transfer_success() {
    let initial_supply: u256 = 1000_u256;
    let sender = contract_address_const::<0x123>();
    let recipient = contract_address_const::<0x456>();
    let amount: u256 = 100_u256;
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, sender);
    
    snforge_std::start_cheat_caller_address(token.contract_address, sender);
    
    let success = token.transfer(recipient, amount);
    assert(success, 'Transfer should succeed');
    
    assert(token.balance_of(sender) == initial_supply - amount, 'Wrong sender balance');
    assert(token.balance_of(recipient) == amount, 'Wrong recipient balance');
}

#[test]
#[should_panic(expected: ('ERC20: insufficient balance',))]
fn test_transfer_insufficient_balance() {
    let initial_supply: u256 = 100_u256;
    let sender = contract_address_const::<0x123>();
    let recipient = contract_address_const::<0x456>();
    let amount: u256 = 200_u256; // More than balance
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, sender);
    
    snforge_std::start_cheat_caller_address(token.contract_address, sender);
    token.transfer(recipient, amount);
}

#[test]
#[should_panic(expected: ('ERC20: transfer to 0',))]
fn test_transfer_to_zero_address() {
    let initial_supply: u256 = 1000_u256;
    let sender = contract_address_const::<0x123>();
    let zero_address = contract_address_const::<0x0>();
    let amount: u256 = 100_u256;
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, sender);
    
    snforge_std::start_cheat_caller_address(token.contract_address, sender);
    token.transfer(zero_address, amount);
}


#[test]
fn test_approve() {
    let initial_supply: u256 = 1000_u256;
    let owner = contract_address_const::<0x123>();
    let spender = contract_address_const::<0x456>();
    let amount: u256 = 100_u256;
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, owner);
    
    snforge_std::start_cheat_caller_address(token.contract_address, owner);
    let success = token.approve(spender, amount);
    
    assert(success, 'Approve should succeed');
    assert(token.allowance(owner, spender) == amount, 'Wrong allowance');
}

#[test]
fn test_increase_allowance() {
    let initial_supply: u256 = 1000_u256;
    let owner = contract_address_const::<0x123>();
    let spender = contract_address_const::<0x456>();
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, owner);
    
    snforge_std::start_cheat_caller_address(token.contract_address, owner);
    
    token.approve(spender, 100_u256);
    token.approve(spender, 200_u256);
    
    assert(token.allowance(owner, spender) == 200_u256, 'Allowance not updated');
}



#[test]
fn test_transfer_from_success() {
    let initial_supply: u256 = 1000_u256;
    let owner = contract_address_const::<0x123>();
    let spender = contract_address_const::<0x456>();
    let recipient = contract_address_const::<0x789>();
    let allowance_amount: u256 = 200_u256;
    let transfer_amount: u256 = 100_u256;
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, owner);
    
    snforge_std::start_cheat_caller_address(token.contract_address, owner);
    token.approve(spender, allowance_amount);
    
    snforge_std::start_cheat_caller_address(token.contract_address, spender);
    let success = token.transfer_from(owner, recipient, transfer_amount);
    
    assert(success, 'TransferFrom should succeed');
    assert(token.balance_of(owner) == initial_supply - transfer_amount, 'Wrong owner balance');
    assert(token.balance_of(recipient) == transfer_amount, 'Wrong recipient balance');
    assert(
        token.allowance(owner, spender) == allowance_amount - transfer_amount,
        'Wrong remaining allowance'
    );
}

#[test]
#[should_panic(expected: ('ERC20: insufficient allowance',))]
fn test_transfer_from_insufficient_allowance() {
    let initial_supply: u256 = 1000_u256;
    let owner = contract_address_const::<0x123>();
    let spender = contract_address_const::<0x456>();
    let recipient = contract_address_const::<0x789>();
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, owner);
    
    snforge_std::start_cheat_caller_address(token.contract_address, owner);
    token.approve(spender, 50_u256);
    
    snforge_std::start_cheat_caller_address(token.contract_address, spender);
    token.transfer_from(owner, recipient, 100_u256);
}

#[test]
#[should_panic(expected: ('ERC20: insufficient balance',))]
fn test_transfer_from_insufficient_balance() {
    let initial_supply: u256 = 100_u256;
    let owner = contract_address_const::<0x123>();
    let spender = contract_address_const::<0x456>();
    let recipient = contract_address_const::<0x789>();
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, owner);
    
    snforge_std::start_cheat_caller_address(token.contract_address, owner);
    token.approve(spender, 200_u256);
    
    snforge_std::start_cheat_caller_address(token.contract_address, spender);
    token.transfer_from(owner, recipient, 200_u256);
}



#[test]
fn test_balance_of_zero_for_new_account() {
    let initial_supply: u256 = 1000_u256;
    let recipient = contract_address_const::<0x123>();
    let new_account = contract_address_const::<0x999>();
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, recipient);
    
    assert(token.balance_of(new_account) == 0_u256, 'New account should have 0');
}

#[test]
fn test_multiple_transfers() {
    let initial_supply: u256 = 1000_u256;
    let alice = contract_address_const::<0x111>();
    let bob = contract_address_const::<0x222>();
    let charlie = contract_address_const::<0x333>();
    
    let token = deploy_erc20("MyToken", "MTK", 18, initial_supply, alice);
    
    snforge_std::start_cheat_caller_address(token.contract_address, alice);
    token.transfer(bob, 300_u256);
    
    snforge_std::start_cheat_caller_address(token.contract_address, bob);
    token.transfer(charlie, 100_u256);
    
    assert(token.balance_of(alice) == 700_u256, 'Wrong Alice balance');
    assert(token.balance_of(bob) == 200_u256, 'Wrong Bob balance');
    assert(token.balance_of(charlie) == 100_u256, 'Wrong Charlie balance');
    assert(token.total_supply() == initial_supply, 'Total supply changed');
}