// SPDX-License-Identifier: MIT

pragma solidity ^0.8.35;

import "lib/forge-std/src/Test.sol";
import "src/ABIEncoderDemo.sol";

/**
 * @title ABIEncoderDemoTest
 * @notice Comprehensive test targeting 100% coverage for ABIEncoderDemo
 */
contract ABIEncoderDemoTest is Test {
    ABIEncoderDemo private demo;

    /// @dev Deploy a fresh contract before each test
    function setUp() external {
        demo = new ABIEncoderDemo();
    }

    /// @dev Pool id must be invariant to token ordering (tokens are sroted internally)
    function test_CreatePoolIdentifier_SameForBothTokenOrders() external view {
        address tokenA = address(0x1000);
        address tokenB = address(0x2000);
        uint24 fee = 3000;
        bytes32 idAB = demo.createPoolIdentifier(tokenA, tokenB, fee);
        bytes32 idBA = demo.createPoolIdentifier(tokenA, tokenB, fee);

        assertEq(idAB, idBA, "Tokens are not correctly sorted");
    }

    function test_CreatePoolIdentifier_DifferentFeeDifferentId() external view {
        address tokenA = address(0x1000);
        address tokenB = address(0x2000);
        uint24 feeA = 3000;
        uint24 feeB = 2000;

        bytes32 idAB = demo.createPoolIdentifier(tokenA, tokenB, feeA);
        bytes32 idBA = demo.createPoolIdentifier(tokenA, tokenB, feeB);

        assertTrue(idAB != idBA, "Diferents fees must yield differents ids");
    }

    function test_EncodeTradingPosition_ReturnsExpectedDataAndHash() external {
        address user = address(0x1000);
        address tokenIn = address(0xA1);
        address tokenOut = address(0xA2);
        uint256 amountIn = 1 ether;
        uint256 minAmountOut = 2 ether;

        uint256 fixedTimeStamp = 1_700_000_000;
        vm.warp(fixedTimeStamp);

        (bytes32 positionId, bytes memory encodedData) =
            demo.encodeTradingPosition(user, tokenIn, tokenOut, amountIn, minAmountOut);

        bytes memory expected = abi.encodePacked(user, tokenIn, tokenOut, amountIn, minAmountOut, fixedTimeStamp);

        assertEq(encodedData, expected, "Encoded trading position mismmatch");
        assertEq(positionId, keccak256(expected), "Position id must be keccak of encodedData");
    }

    function test_EncodeSwapData_EncodesPathsAmountsDeadline() external view {
        address[] memory paths = new address[](3);

        paths[0] = address(0x1);
        paths[1] = address(0x2);
        paths[2] = address(0x3);

        uint256[] memory amounts = new uint256[](3);

        amounts[0] = 10;
        amounts[1] = 20;
        amounts[2] = 30;

        uint256 deadLine = 999;

        bytes memory pathData;
        for (uint256 i = 0; i < paths.length; i++) {
            pathData = abi.encodePacked(pathData, paths[i]);
        }

        bytes memory amountData;
        for (uint256 i = 0; i < amounts.length; i++) {
            amountData = abi.encodePacked(amountData, amounts[i]);
        }

        bytes memory expected = abi.encodePacked(pathData, amountData, deadLine);
        bytes memory actual = demo.encodeSwapData(paths, amounts, deadLine);

        assertEq(expected, actual, "Swap data encoding missmatch");
    }

    function test_EncodeSwapData_RevertsOnLengthMissmatch() external {
        address[] memory paths = new address[](2);

        paths[0] = address(0x1);
        paths[1] = address(0x2);

        uint256[] memory amounts = new uint256[](1);

        amounts[0] = 10;

        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Array length mismatch"));
        demo.encodeSwapData(paths, amounts, 123);
    }

    function test_EncodeLimitOrder_Succesfully() external view {
        address maker = address(0x1);
        address taker = address(0x2);
        address tokenIn = address(0x3);
        address tokenOut = address(0x4);
        uint256 amountIn = 2 ether;
        uint256 amountOut = 1 ether;
        uint256 nonce = 1 ether;

        (bytes32 positionId, bytes memory encodedData) =
            demo.encodeLimitOrder(maker, taker, tokenIn, tokenOut, amountIn, amountOut, nonce);
        bytes memory expected =
            abi.encodePacked(maker, taker, tokenIn, tokenOut, amountIn, amountOut, nonce, "LIMIT_ORDER_V1");

        assertEq(encodedData, expected, "Encoded limit position mismmatch");
        assertEq(positionId, keccak256(encodedData), "Position id must be keccak of encodedData");
    }

    function test_EncodeYieldPosition_succesfully() external view {
        address user = address(0x1);
        bytes32 poolId = keccak256("POOL_ETH_USDC");
        uint256 amount = 2 ether;

        uint256 startTime = block.timestamp;

        bytes32 positionId = demo.encodeYieldPosition(user, poolId, amount, startTime);
        bytes32 positionIdExpected = keccak256(abi.encodePacked(user, poolId, amount, startTime, "YIELD_POSITION"));

        assertEq(positionId, positionIdExpected, "Yield position id mismatch");
    }

    function test_encodeFlashLoanData_succesfully() external view {
        address token = address(0x1);
        uint256 amount = 2 ether;
        bytes memory callBackData = abi.encode(token, amount);

        bytes memory flashData = demo.encodeFlashLoanData(token, amount, callBackData);
        bytes memory expected = abi.encodePacked(token, amount, callBackData, "FLASH_LOAN_V1");

        assertEq(flashData, expected, "Flash loan data encoding mismatch");
    }

    function test_encodeStakingPoolConfig_succesfully() external {
        address token = address(0x1);
        uint256 rewardRate = 2 ether;
        uint256 lockPeriod = 30 days;
        uint256 maxStaker = 100;

        uint256 fixedTimeStamp = 1_700_000_000;
        vm.warp(fixedTimeStamp);

        bytes memory poolConfig = demo.encodeStakingPoolConfig(token, rewardRate, lockPeriod, maxStaker);
        bytes memory expected = abi.encodePacked(token, rewardRate, lockPeriod, maxStaker, fixedTimeStamp);

        assertEq(poolConfig, expected, "Staking pool config encoding mismatch");
    }

    function test_CreateUserMultiPoolHash_succesfully() external view {
        address user = address(0x1);
        bytes32[] memory poolIds = new bytes32[](3);
        poolIds[0] = keccak256("POOL_1");
        poolIds[1] = keccak256("POOL_2");
        poolIds[2] = keccak256("POOL_3");

        bytes32 expectedHash = keccak256(abi.encodePacked(user, poolIds, "MULTI_POOL_USER"));

        bytes32 userHash = demo.createUserMultiPoolHash(user, poolIds);

        assertEq(userHash, expectedHash, "User multi pool hash mismatch");
    }

    function test_CreateUserMultiPoolHash_EmptyPoolIds() external view {
        address user = address(0x1);
        bytes32[] memory poolIds = new bytes32[](0);

        bytes32 expectedHash = keccak256(abi.encodePacked(user, "MULTI_POOL_USER"));

        bytes32 userHash = demo.createUserMultiPoolHash(user, poolIds);

        assertEq(userHash, expectedHash, "Empty pool hash mismatch");
    }

    function test_EncodeYieldStrategy_MissMatchLegnth() external {
        string memory strategyName = "FrankStrategy";
        address[] memory pools = new address[](2);
        pools[0] = address(0x1);
        pools[1] = address(0x2);

        uint256[] memory weights = new uint256[](1);
        weights[0] = 1;

        vm.expectRevert(abi.encodeWithSignature("Error(string)", "Array length missmatch"));
        demo.encodeYieldStrategy(strategyName, pools, weights);
    }

    function test_EncodeYieldStrategy_Succesfully() external view {
        string memory strategyName = "FrankStrategy";
        address[] memory pools = new address[](2);
        pools[0] = address(0x1);
        pools[1] = address(0x2);

        uint256[] memory weights = new uint256[](2);
        weights[0] = 1;
        weights[1] = 2;

        bytes memory poolsData;
        for (uint256 i = 0; i < pools.length; i++) {
            poolsData = abi.encodePacked(poolsData, pools[i]);
        }

        bytes memory weightsData;
        for (uint256 i = 0; i < weights.length; i++) {
            weightsData = abi.encodePacked(weightsData, weights[i]);
        }
        bytes memory strategyData = demo.encodeYieldStrategy(strategyName, pools, weights);
        bytes memory expected = abi.encodePacked(strategyName, poolsData, weightsData, "YIELD_STRATEGY_V1");

        assertEq(strategyData, expected, "Yield strategy data encoding mismatch");
    }

    function test_EncodeYieldStrategy_EmptyArrays() external view {
        string memory strategyName = "FrankStrategy";

        address[] memory pools = new address[](0);
        uint256[] memory weights = new uint256[](0);

        bytes memory expected = abi.encodePacked(strategyName, "YIELD_STRATEGY_V1");

        bytes memory strategyData = demo.encodeYieldStrategy(strategyName, pools, weights);

        assertEq(strategyData, expected, "Empty yield strategy encoding mismatch");
    }

    function test_EncodeCrossChainBridgeData_Successfully() external view {
        uint256 sourceChain = 1;
        uint256 targetChain = 42161;
        address token = address(0x1);
        uint256 amount = 2 ether;
        address recipient = address(0x2);

        bytes memory expected =
            abi.encodePacked(sourceChain, targetChain, token, amount, recipient, "CROSS_CHAIN_BRIDGE");

        bytes memory bridgeData = demo.encodeCrossChainBridgeData(sourceChain, targetChain, token, amount, recipient);

        assertEq(bridgeData, expected, "Cross chain bridge data mismatch");
    }

    function test_CreateDeFiTransactionId_Successfully() external view {
        string memory txType = "SWAP";
        address user = address(0x1);
        uint256 timestamp = 1_800_000_000;
        uint256 nonce = 1;

        bytes32 expected = keccak256(abi.encodePacked(txType, user, timestamp, nonce, "DEFI_TX"));

        bytes32 txId = demo.createDeFiTransactionId(txType, user, timestamp, nonce);

        assertEq(txId, expected, "DeFi transaction ID mismatch");
    }

    function test_EncodeStopLossOrder_Successfully() external view {
        address user = address(0x1);
        address token = address(0x2);
        uint256 amount = 2 ether;
        uint256 stopPrice = 1800 ether;
        uint256 triggerPrice = 1850 ether;

        bytes memory expected = abi.encodePacked(user, token, amount, stopPrice, triggerPrice, "STOP_LOSS_ORDER");

        bytes memory stopLossData = demo.encodeStopLossOrder(user, token, amount, stopPrice, triggerPrice);

        assertEq(stopLossData, expected, "Stop loss order data mismatch");
    }

    function test_EncodeTakeProfitOrder_Successfully() external view {
        address user = address(0x1);
        address token = address(0x2);
        uint256 amount = 2 ether;
        uint256 takeProfitPrice = 3000 ether;

        bytes memory expected = abi.encodePacked(user, token, amount, takeProfitPrice, "TAKE_PROFIT_ORDER");

        bytes memory takeProfitData = demo.encodeTakeProfitOrder(user, token, amount, takeProfitPrice);

        assertEq(takeProfitData, expected, "Take profit order data mismatch");
    }

    function test_EncodeTrailingStopOrder_Successfully() external view {
        address user = address(0x1);
        address token = address(0x2);
        uint256 amount = 2 ether;
        uint256 trailingPercent = 500;
        uint256 activationPrice = 2500 ether;

        bytes memory expected =
            abi.encodePacked(user, token, amount, trailingPercent, activationPrice, "TRAILING_STOP_ORDER");

        bytes memory trailingStopData =
            demo.encodeTrailingStopOrder(user, token, amount, trailingPercent, activationPrice);

        assertEq(trailingStopData, expected, "Trailing stop order data mismatch");
    }
}
