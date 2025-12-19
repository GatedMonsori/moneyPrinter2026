// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract VestingWallet is Ownable, ReentrancyGuard {

    struct VestingSchedule {
        address beneficiary;
        uint256 cliff;
        uint256 duration;
        uint256 totalAmount;
        uint256 releasedAmount;
        uint256 released;
    }

    IERC20 public immutable token;
    mapping(address => VestingSchedule) public vestingSchedules;

    constructor(address tokenAddress) Ownable(msg.sender) {
        if (tokenAddress == address(0)) {
            revert("Token address cannot be zero");
        }
        token = IERC20(tokenAddress);
    }

    function createVestingSchedule(address _beneficiary, uint256 _totalAmount, uint256 _cliff, uint256 _duration) public onlyOwner {
        // Logique pour créer et stocker un nouveau calendrier de vesting.
        // N'oubliez pas de vérifier que les fonds sont bien transférés au contrat !
        require(vestingSchedules[_beneficiary].totalAmount == 0, "Vesting schedule already exists for this beneficiary");
        require(_beneficiary != address(0), "Invalid beneficiary");
        require(_totalAmount > 0, "Invalid amount");
        require(_duration > 0, "Invalid duration");
        require(_cliff >= block.timestamp, "Cliff in the past");
        require(
            token.balanceOf(address(this)) >= _totalAmount,
            "Insufficient contract balance"
        );

        vestingSchedules[_beneficiary] = VestingSchedule({
            beneficiary: _beneficiary,
            totalAmount: _totalAmount,
            cliff: _cliff,
            duration: _duration,
            releasedAmount: 0,
            released: 0
        });
    }

    function claimVestedTokens() public nonReentrant {
        // Logique pour permettre à un bénéficiaire de réclamer les jetons déjà libérés.
        // Calculez le montant disponible et transférez-le.
        VestingSchedule storage schedule = vestingSchedules[msg.sender];
        require(schedule.totalAmount > 0, "No vesting schedule");

        uint256 vested = _vestedAmount(schedule);
        uint256 claimable = vested - schedule.released;
        require(claimable > 0, "Nothing to claim");

        schedule.released += claimable;
        token.transfer(msg.sender, claimable);
}


    function getVestedAmount(address _beneficiary) public view returns (uint256) {
        // Fonction pour calculer le montant total de jetons libérés à un instant T.
        // Attention : la libération est linéaire après le cliff.
        VestingSchedule storage schedule = vestingSchedules[_beneficiary];
        if (block.timestamp < schedule.cliff) {
            return 0;
        } else if (block.timestamp >= schedule.cliff + schedule.duration) {
            return schedule.totalAmount;
        } else {
            uint256 timeElapsed = block.timestamp - schedule.cliff;
            return (schedule.totalAmount * timeElapsed) / schedule.duration;
        }
    }

    function _vestedAmount(VestingSchedule memory schedule) internal view returns (uint256) {
        if (block.timestamp < schedule.cliff) {
            return 0;
        }
        uint256 elapsed = block.timestamp - schedule.cliff;
        if (elapsed >= schedule.duration) {
            return schedule.totalAmount;
        }
        return (schedule.totalAmount * elapsed) / schedule.duration;
    }
}