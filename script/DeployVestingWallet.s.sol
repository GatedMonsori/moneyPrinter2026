// - Créez un script qui déploie le `VestingWallet`.
// - **Indice :** Le constructeur a besoin de l'adresse d'un jeton ERC20. Pour le déploiement sur un testnet, vous pouvez utiliser l'adresse d'un jeton existant (comme le WETH de Sepolia) ou en déployer un nouveau dans le même script.

// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/VestingWallet.sol";

contract DeployVestingWallet is Script {
    function run() external {
        address token = vm.envAddress("ERC20_TOKEN_ADDRESS");

        vm.startBroadcast();
        new VestingWallet(token);
        vm.stopBroadcast();
    }
}
