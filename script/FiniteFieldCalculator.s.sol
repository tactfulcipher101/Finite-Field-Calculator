// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {FiniteFieldCalculator} from "../src/FiniteFieldCalculator.sol";

contract DeployFiniteFieldCalculator is Script {
    function run() external returns (FiniteFieldCalculator) {
        vm.startBroadcast();

        FiniteFieldCalculator calc = new FiniteFieldCalculator();
        console.log("FiniteFieldCalculator deployed at:", address(calc));

        vm.stopBroadcast();
        return calc;
    }
}