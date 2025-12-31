pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);
    // Thêm để đẹp UI
    event SellTokens(address seller, uint256 amountOfTokens, uint256 amountOfETH);
    YourToken public yourToken;

    uint256 public constant tokensPerEth = 100;

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // ToDo: create a payable buyTokens() function:

    function buyTokens() public payable {
        require(msg.value > 0, "Send ETH");
        uint256 amountToBuy = msg.value * tokensPerEth;
        require(
            yourToken.balanceOf(address(this)) >= amountToBuy,
            "Vendor has insufficient tokens"
        );

        yourToken.transfer(msg.sender, amountToBuy);
        emit BuyTokens(msg.sender, msg.value, amountToBuy);
    }

    // ToDo: create a withdraw() function that lets the owner withdraw ETH

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No ETH");
        (bool sent, ) = msg.sender.call{value: balance}("");
        require(sent, "Withdraw failed");
    }

    // ToDo: create a sellTokens(uint256 _amount) function:

    function sellTokens(uint256 amount) public {
        require(amount > 0, "Amount = 0");

        uint256 ethAmount = amount / tokensPerEth;
        require(address(this).balance >= ethAmount, "Vendor lacks ETH");

        yourToken.transferFrom(msg.sender, address(this), amount);
        (bool sent, ) = msg.sender.call{value: ethAmount}("");
        require(sent, "ETH send failed");

        emit SellTokens(msg.sender, amount, ethAmount);
    }

}
