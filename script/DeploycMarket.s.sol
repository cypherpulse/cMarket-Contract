// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {cMarket} from "../src/cMarket.sol";

contract DeploycMarket is Script {
    function run() external returns (cMarket) {
        address cusd = getCusdAddress();

        vm.startBroadcast();
        cMarket market = new cMarket(cusd);
        vm.stopBroadcast();

        console.log("cMarket deployed at:", address(market));
        console.log("On chain ID:", block.chainid);
        console.log("cUSD address used:", cusd);

        return market;
    }

    function getCusdAddress() internal view returns (address) {
        uint256 chainId = block.chainid;

        if (chainId == 44787) {
            // Celo Sepolia testnet
            return address(0x01C5C0122039549AD1493B8220cABEdD739BC44E);
        } else if (chainId == 42220) {
            // Celo mainnet
            return address(0xcebA9300f2b948710d2653dD7B07f33A8B32118C);
        } else {
            // Other networks, use env
            return vm.envAddress("CUSD_ADDRESS");
        }
    }
}