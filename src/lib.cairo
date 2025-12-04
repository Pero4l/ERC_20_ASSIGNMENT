// src/lib.cairo - Main entry point for your project

mod erc20;

// Re-export the main contract and interface for easy access
pub use erc20::{MyERC20Token, IERC20, IERC20Dispatcher, IERC20DispatcherTrait};