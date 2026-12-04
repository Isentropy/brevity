pragma solidity ^0.8.27;
pragma abicoder v2;
import "./Constants.sol";

abstract contract BrevityRunner {
    function _run(
        Program calldata p,
        address runner
    ) internal virtual;

}
