pragma solidity ^0.8.27;
pragma abicoder v2;


import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./Constants.sol";

abstract contract Owned {
    event NewOwner(address indexed newOwner);
    error NotOwner();
    error TransferFailed(address erc20, address from, address to, uint amount);
    error OwnerAlreadySet();

    modifier onlyOwner() {
        // msg.sender == address(this) allows self-calls
        require(msg.sender == owner, NotOwner());
        _;
    }

    address public owner;

    constructor(address owner_) {
        setOwner(owner_);
    }

    function setOwner(address owner_) public {
        require(owner == address(0), OwnerAlreadySet());
        owner = owner_;
        emit NewOwner(owner_);
    }

    function withdraw(address token, uint amount) public onlyOwner {
        _withdraw(token, amount);
    }

    function withdrawAll(address token) public onlyOwner {
        uint bal = this.withdrawableBalance(token);
        _withdraw(token, bal);
    }

    function withdrawAllMulti(address[] calldata tokens) public onlyOwner {
        for(uint i=0; i < tokens.length; i++) {
            withdrawAll(tokens[i]);
        }
    }

    function withdrawableBalance(address token) public virtual view returns (uint256) {
        if (token == address(0)) return address(this).balance;
        else return IERC20(token).balanceOf(address(this));
    }

    function _withdraw(address token, uint amount) internal virtual {
        if (token == address(0)) {
            (bool success, ) = payable(owner).call{value: amount}("");
            require(success, TransferFailed(token, address(this), owner, amount));
        } else {
            require(
                IERC20(token).transfer(owner, amount),
                TransferFailed(token, address(this), owner, amount)
            );
        }
    }

}
