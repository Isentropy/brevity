pragma solidity ^0.8.27;

import './BrevityInterpreter.sol';
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "./DebugTools.sol";
import "./PermissionedBrevityInterpreter.sol";
import "./Owned.sol";
contract OwnedBrevityInterpreter is Owned, PermissionedBrevityInterpreter {

    constructor(address owner_) Owned(owner_) {
    }

    function _canRun(address runner) internal virtual override returns (bool) {
        return runner == owner;
    }

}

