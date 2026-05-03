// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IUniswapRouter {
    function addLiquidityETH(
        address token,
        uint256 amountTokenDesired,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline
    ) external payable returns (uint256, uint256, uint256);
}

contract DogeMoonInu {
    string public name = "DogeMoonInu";
    string public symbol = "DMI";
    uint8 public decimals = 18;
    uint256 public totalSupply = 1000000000 * 10**18;
    address public owner;
    address public liquidityPair;
    bool public tradingEnabled = false;
    
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    mapping(address => bool) public isExcludedFromLimits;
    
    uint256 public maxTxAmount = 5000000 * 10**18; // 0.5% of supply
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
    constructor() {
        owner = msg.sender;
        balanceOf[msg.sender] = totalSupply;
        isExcludedFromLimits[msg.sender] = true;
        emit Transfer(address(0), msg.sender, totalSupply);
    }
    
    function enableTrading(address _pair) external {
        require(msg.sender == owner, "Not owner");
        liquidityPair = _pair;
        tradingEnabled = true;
    }
    
    function setMaxTx(uint256 newMax) external {
        require(msg.sender == owner, "Not owner");
        maxTxAmount = newMax;
    }
    
    function excludeFromLimits(address account, bool excluded) external {
        require(msg.sender == owner, "Not owner");
        isExcludedFromLimits[account] = excluded;
    }
    
    function transfer(address to, uint256 amount) external returns (bool) {
        return _transfer(msg.sender, to, amount);
    }
    
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(allowance[from][msg.sender] >= amount, "Not approved");
        allowance[from][msg.sender] -= amount;
        return _transfer(from, to, amount);
    }
    
    function _transfer(address from, address to, uint256 amount) internal returns (bool) {
        require(balanceOf[from] >= amount, "Insufficient");
        
        if (!isExcludedFromLimits[from] && !isExcludedFromLimits[to]) {
            require(tradingEnabled, "Trading not enabled");
            require(amount <= maxTxAmount, "Exceeds max tx");
        }
        
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
    
    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
    
    function emergencyWithdraw() external {
        require(msg.sender == owner, "Not owner");
        payable(owner).transfer(address(this).balance);
    }
    
    function recoverTokens(address token, uint256 amount) external {
        require(msg.sender == owner, "Not owner");
        IERC20Like(token).transfer(owner, amount);
    }
}

interface IERC20Like {
    function transfer(address to, uint256 amount) external returns (bool);
}
