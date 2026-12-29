// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.35;

/// Stops the test when an attack failed for another reason than the expected one.
function expectReason(string memory got, string memory expected) pure {
    require(keccak256(bytes(got)) == keccak256(bytes(expected)), string.concat("the attack failed for another reason: ", got));
}
