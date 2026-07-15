// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.26;


// implementation version_1 of the code
contract ImplementationV1 {

    uint256 public number;

    function setNumber(uint256 _num) public {
        number = _num;
    }

    function increment() public{
        number++;
    }

    function version() public pure returns (string memory){
        return "V1";
    }
}
