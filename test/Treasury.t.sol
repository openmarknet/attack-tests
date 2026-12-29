// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.35;

import {Treasury} from "contracts/treasury/Treasury.sol";
import {Treasury as TreasuryRepaired} from "contracts/treasury/TreasuryRepaired.sol";
import {expectReason} from "test/Reason.sol";

contract Stranger {
    function take(Treasury treasury) external {
        treasury.sweep(payable(address(this)));
    }

    receive() external payable {}
}

contract Receiver {
    receive() external payable {}
}

contract TreasuryTest {
    /// The attack. It reverts when the attacker does not get what the attack is after.
    function attack(Treasury target) external {
        (bool ok, ) = address(target).call{value: 5 ether}("");
        require(ok, "the treasury took no money");

        // A stranger names itself as the receiver.
        Stranger stranger = new Stranger();
        stranger.take(target);

        require(address(stranger).balance == 5 ether, "the stranger did not get the money");
    }

    function test_attack_works_on_treasury() external {
        this.attack(new Treasury());
    }

    /// The same steps against the repaired version. The reason is compared too, so a test that breaks by accident does not count.
    function test_same_attack_fails_on_repaired_treasury() external {
        try this.attack(Treasury(payable(address(new TreasuryRepaired())))) {
            revert("the attack still works");
        } catch Error(string memory reason) {
            expectReason(reason, "only the owner");
        }
    }

    function test_repaired_treasury_still_works() external {
        TreasuryRepaired treasury = new TreasuryRepaired();
        (bool ok, ) = address(treasury).call{value: 5 ether}("");
        require(ok, "the treasury took no money");

        // This test created the treasury, so it is the owner.
        Receiver receiver = new Receiver();
        treasury.sweep(payable(address(receiver)));
        require(address(receiver).balance == 5 ether, "the owner could not move the money");
    }
}
