pragma solidity ^0.8.27;

import {IPoolManager} from "@uniswap/v4-core/src/interfaces/IPoolManager.sol";
import "../Owned.sol";
import "../BrevityInterpreter.sol";
import "../PermissionedBrevityInterpreter.sol";
import "./Uniswap4FlashBrevityInterpreter.sol";

/*
    Deployable owner-controlled interpreter that can run scripts inside
    IPoolManager.unlock() when CONFIGFLAG_UNISWAP4UNLOCK is set.
    Uniswap4FlashBrevityInterpreter is listed last so its _run is the most derived:
    run()/runMeta() -> Uniswap4FlashBrevityInterpreter._run -> (optionally via unlock) BrevityInterpreter._run
*/
contract OwnedUniswap4FlashBrevityInterpreter is Owned, PermissionedBrevityInterpreter, Uniswap4FlashBrevityInterpreter {

    constructor(address owner_, IPoolManager poolManager_)
        Owned(owner_)
        Uniswap4FlashBrevityInterpreter(poolManager_)
    {}

    function _canRun(address runner) internal virtual override returns (bool) {
        return runner == owner;
    }

    function nonces(address signer) public virtual override(IBrevityInterpreter, PermissionedBrevityInterpreter) view returns (uint256) {
        return super.nonces(signer);
    }

    function supportedConfigFlags() public virtual override(BrevityInterpreter, Uniswap4FlashBrevityInterpreter) pure returns (uint128) {
        return super.supportedConfigFlags();
    }

    function _run(
        Program calldata p,
        address runner
    ) internal virtual override(BrevityInterpreter, Uniswap4FlashBrevityInterpreter) {
        super._run(p, runner);
    }
}
