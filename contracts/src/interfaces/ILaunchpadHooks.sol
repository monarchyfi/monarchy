// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {V4PoolKey} from "./IUniswapV4.sol";

/// @notice ElysPump's v2 and v3 hooks (elysp.com; unverified, names from the selector table in ElysPump's own site,
/// shapes from eth_call and fork simulation on Elysium mainnet). Both hooks run the same bytecode, v2 on ElysPump's
/// own pool manager and v3 on the official one. `launches(token)` returns a 13-word tuple the adapter reads word by
/// word: creator, feeReceiver, quote, buyFeeBps, sellFeeBps, receiverShareBps, holdersShareBps, buybackShareBps,
/// snipeFeeBps, launchedAt, snipeSecs, (unused), startTick.
interface IElysPumpHook {
    function poolManager() external view returns (address);
    function keyOf(address token) external view returns (V4PoolKey memory);
    function tokenOfPool(bytes32 poolId) external view returns (address);
    function currentBuyFeeBps(address token) external view returns (uint256);
    function owed(address account, address currency) external view returns (uint256); // across all its coins
    function claim(address currency) external; // pays the caller what it is owed in `currency`
    function setFeeReceiver(address token, address to) external; // only the current receiver, at once
    function flush(address token) external;
    function holderPending(address token) external view returns (uint256);
    function buybackPending(address token) external view returns (uint256);
}

/// @notice Montra's LaunchHook (montramarkets.xyz), the Uniswap v4 hook of every Montra pool. ABIs published by
/// Montra at montramarkets.xyz/docs/abis.json. Each pool pays its creator side to one recipient (a wallet, a
/// splitter or the coin's holders), who claims whenever they like and hands the stream on in one call, unclaimed
/// fees included. Fee rates are in pips (1,000,000 = 100%).
interface IMontraHook {
    function poolManager() external view returns (address);
    function poolKey(bytes32 poolId) external view returns (V4PoolKey memory);
    function quoteOf(bytes32 poolId) external view returns (address);
    function recipientOf(bytes32 poolId) external view returns (address);
    function tab(bytes32 poolId) external view returns (uint256); // swept, waiting for the recipient
    function pendingCreator(bytes32 poolId) external view returns (uint256); // what a sweep would add
    function currentBuyFeeRate(bytes32 poolId) external view returns (uint256); // pips, all in
    function claim(bytes32 poolId, address to) external returns (uint256); // the recipient only; sweeps first
    function updateRecipient(bytes32 poolId, address newRecipient) external; // the recipient only, at once
}

/// @notice Montra's coin: its pool and hook.
interface IMontraToken {
    function poolId() external view returns (bytes32);
    function hook() external view returns (address);
}
