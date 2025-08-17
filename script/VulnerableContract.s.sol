// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/VulnerableContract.sol";

contract DeployVulnerableContract is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        
        new VulnerableContract(0x742d35Cc6634C0532925a3b844Bc454e4438f44e); // Example wallet address
        
        vm.stopBroadcast();
    }
}