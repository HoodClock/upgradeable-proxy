// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.26;

contract proxy {

    address public implementation;

    constructor(address _impl) {
        implementation = _impl;
    }

    // now we first copy incoming calldata -> memory & then we simply hand over to implementation contract using DELEGATECALL
    // why not send calldata directly to implementation -> EVM DELEGATECALL expects [input data to come from memory]
    //      => [user(send) -> CallData -> Memory(store calldata) -> delegatecall(it pick from memory)]
    fallback external () {

        assembly {
// STEP-1
            // => calldatacopy(memory_destination, calldataStart, calldatasize())
            //      memory_destination:- slot_0, slot_1, slot_2
            //      calldataStart:- start from byte_0 & onwards
            //      calldataSize:- it's another bytecode which means (How many bytes did the user sends)
            //      => final instruction becomes [Copy #_bytes from calldata -> memory which starting at 0x00]
            calldatacopy(0,0, calldatasize())

// STEP-2
            let result := delegatecall( // delegatecall returns (bool [true(1)/false(0)]) it wont return data
                gas(), // how much gas we are going to spent in this delegatecall [everything we have left in this point basically]
                sload(0), // call the implementation whatever slot it is stored so in our case our [address public implementation = 0x00 slot]
                0, // this tell where the calldata input starts at what memory location so here (0x00)
                calldatasize(), // How much input should it read (exactly #_bytes we copied -> memory from calldata)
                0, // this is output memory location => (set to 0 cause we dont where to store data because we dont have know/get return data yet
                0  // output size => also set to 0 because we dont have it yet how much length or what type of data it will send like if [uint -> 32 bytes], if [stirng -> infinite byte]
            );
// STEP-3
            // RETURN_DATA_BUFFER => is created after every external call and our "returndata" from calldatacopy -> delegatecall stores in this return_data_buffer
            //      => Our returndata is not stored on [storage, memory, calldata] it stored on RETURN_DATA_BUFFER
            //      to get the return data from a delegatecall back to proxy we use another evm_opcode "returndata"
            //          -> first instruction in this op_code = returndatasize (it ask EVM how many bytes of data sitting in returnDataBuffer)
            //          -> second instruction is returndatacopy(memoryDestination_slot, returnBufferStart_slot, total_length)
            //                  => returndatacopy(0 [start it from this slot], 0 [read it from this slot], returndatasize())
            //      after this op_code "memory" has the returndata which means proxy has the return data
            returndatacopy(0,0,returndatasize())

// STEP-4
            // now comes the switch basically it's a (success/failed) flag
            //      But what if our implementation contract failed -> in that case we just see the "result := delegatecall [true(success)/false(!success)]"
            //      in YUL (case 0) means delegatecall = failed, (case default) means delegatecall = successed, then how it reverts with an error or success
            //          -> case 0 {revert(0, returndatasize())} -> it means everything we copied into memory send it back as a "revert"
            //          -> case default {return (0, returndatasize())}
            switch result
            case 0 {
                revert(
                    0,
                    returndatasize()
                )
            }

            default {
                return (
                    0,
                    returndatasize()
                )
            }

        }
    }

    // Final Flow of Proxy contract
    //      -> User (incoming_calldata)
    //      -> proxy (calldatacopy)
    //      -> memory (exec_delegatecall)
    //      -> implementation (exec_code)& storein
    //      -> RETURN_BUFFER (returndatacopy)
    //      -> Memory (exec_switch)
    //      -> revert_return if returndatacopy = 0 : return if returndatacopy = 1
}
