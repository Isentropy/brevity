pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/Nonces.sol";

import "./BrevityInterpreter.sol";

abstract contract PermissionedBrevityInterpreter is EIP712, Nonces, BrevityInterpreter {

    constructor() EIP712("Brev", "1") {}

    function _canRun(address runner) internal virtual returns (bool);
    
    function run(Program calldata p) external payable virtual override {
        _validateConfig(p.config);
        require(_canRun(msg.sender), NotPermitted(0, 0));
        _run(p, msg.sender);
    }

    function nonces(address signer) public virtual override(IBrevityInterpreter, Nonces) view returns (uint256) {
        return super.nonces(signer);
    }

    function runMeta(
        Program calldata p,
        uint deadline,
        address runner,
        bytes calldata sig) external payable virtual override {
        _validateConfig(p.config);
        //arrays hashed per https://github.com/ethereum/EIPs/blob/master/EIPS/eip-712.md
        require(deadline >= block.timestamp, Expired());
        bytes32 structHash = keccak256(abi.encode(_PROGRAM_TYPEHASH, p.config, _encodeInstructionsArray(p.instructions), _encodeQuantityArray(p.quantities), _useNonce(runner), deadline));
        bytes32 hash = _hashTypedDataV4(structHash);
        address signer = ECDSA.recover(hash, sig);
        require(signer == runner && _canRun(runner), NotPermitted(0, 0));
        _run(p, runner);
    }
    
    function noop(Program calldata p) public payable {}

    receive() payable external {}

    // solhint-disable-next-line func-name-mixedcase
    function DOMAIN_SEPARATOR() external view returns (bytes32) {
        return _domainSeparatorV4();
    }

    function _encodeInstructionsArray(
        Instruction[] calldata instructions
    ) internal pure returns (bytes32) {
        bytes32[] memory slots = new bytes32[](instructions.length);
        for (uint i = 0; i < instructions.length; i++) {
            slots[i] = keccak256(
                abi.encode(
                    _INSTRUCTION_TYPEHASH,
                    instructions[i].opcode,
                    keccak256(abi.encodePacked(instructions[i].args))
                )
            );
        }
        // no length
        return keccak256(abi.encodePacked(slots));
    }

    function _encodeQuantityArray(
        Quantity[] calldata quantities
    ) internal pure returns (bytes32) {
        bytes32[] memory slots = new bytes32[](quantities.length);
        for (uint i = 0; i < quantities.length; i++) {
            slots[i] = keccak256(
                abi.encode(
                    _QUANTITY_TYPEHASH,
                    quantities[i].quantityType,
                    keccak256(abi.encodePacked(quantities[i].args))
                )
            );
        }
        // no length
        return keccak256(abi.encodePacked(slots));
    }

}

