// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "remix_tests.sol";
import "../contracts/SecureVault.sol";

contract ReentrancyAttacker {
    SecureVault public target;
    uint256 public attackCount;

    constructor(address _target) {
        target = SecureVault(_target);
    }

    function attack() external payable {
        target.deposit{value: msg.value}();
        target.withdraw();
    }

    receive() external payable {
        if (attackCount < 2 && address(target).balance >= 1 ether) {
            attackCount++;
            target.withdraw();
        }
    }
}

contract RevertingReceiver {
    receive() external payable {
        revert("I refuse ETH");
    }
}

contract VaultSecurityTest {
    SecureVault secureVault;

    function beforeEach() public {
        secureVault = new SecureVault();
    }

    /// #value: 2000000000000000000
    function testReentrancyClosed() public payable {
        secureVault.deposit{value: 1 ether}();
        ReentrancyAttacker attacker = new ReentrancyAttacker(address(secureVault));
        try attacker.attack{value: 1 ether}() {
            Assert.ok(false, "Reentrant attack should revert");
        } catch {
            Assert.ok(true, "Reentrancy blocked");
        }
        Assert.equal(address(secureVault).balance, 1 ether, "Victim funds safe");
    }

    function testAccessControlClosed() public {
        secureVault.transferOwnership(address(0x1234));
        try secureVault.setPaused(true) {
            Assert.ok(false, "Non-owner setPaused should revert");
        } catch {
            Assert.ok(true, "Unauthorized setPaused reverted");
        }
    }

    /// #value: 1000000000000000000
    function testDenialOfServiceClosed() public payable {
        RevertingReceiver badActor = new RevertingReceiver();
        secureVault.creditUserBonus{value: 0.5 ether}(address(badActor), 0.5 ether);
        secureVault.creditUserBonus{value: 0.5 ether}(address(this), 0.5 ether);
        secureVault.claimBonus();
        Assert.equal(secureVault.bonusBalances(address(this)), 0, "Honest user claimed bonus");
    }

    /// #value: 1000000000000000000
    function testUncheckedCallClosed() public payable {
        RevertingReceiver badReceiver = new RevertingReceiver();
        secureVault.deposit{value: 1 ether}();
        try secureVault.emergencySweep(payable(address(badReceiver))) {
            Assert.ok(false, "Sweep to reverting recipient must revert");
        } catch {
            Assert.ok(true, "Failed sweep reverted properly");
        }
    }

    receive() external payable {}
}
