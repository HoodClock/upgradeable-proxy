// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.26;


// implementation version_2 of the code (where only increment() fn changed)
contract ImplementationV2 {

    uint256 public number;

    function setNumber(uint256 _num) public {
        number = _num;
    }

    function increment() public{
        number += 2;
    }

    function version() public pure returns (string memory){
        return "V2";
    }
}
