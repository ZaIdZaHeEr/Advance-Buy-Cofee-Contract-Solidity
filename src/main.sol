// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract AdvanceBuyCoffee {
    error AdvanceBuyCoffee__PleaseSendMoreEth();
    error AdvanceBuyCoffee__AddressZeroNotAllowed();
    error AdvanceBuyCoffee__SelfAddressNotAllowed();
    error AdvanceBuyCoffee__WithdrawalFailed(address recepient);
    error AdvanceBuyCoffee__InsufficientFunds(address recepient);
    error AdvanceBuyCoffee__PleaseAddMoreRecepientsForBulkAction();

    event AdvanceBuyCoffee__TipReceived(address indexed sender, uint256 ethAmount);
    event AdvanceBuyCoffee__TipReceivedInBulk(address indexed sender, address[] indexed receipients, uint256 totalTip);

    uint256 public allTimeEthAmount; // How much ether have been in the cntract of all time
    mapping(address => uint256) private addressToTips; // how many donations a recepients has available at current
    mapping(address => uint256) public tipsGivenByAddress; // How many tips a recepient has given in all time

    function tipEth(address recepient) public payable {
        require(msg.value > 0, AdvanceBuyCoffee__PleaseSendMoreEth());
        require(recepient != address(0), AdvanceBuyCoffee__AddressZeroNotAllowed());
        require(recepient != msg.sender, AdvanceBuyCoffee__SelfAddressNotAllowed());
        addressToTips[recepient] += msg.value;
        allTimeEthAmount += msg.value;
        tipsGivenByAddress[msg.sender] += msg.value;
        emit AdvanceBuyCoffee__TipReceived(msg.sender, msg.value);
    }

    function tipEthToMultipleAddresses(address[] calldata recepients) public payable {
        require(msg.value > 0, AdvanceBuyCoffee__PleaseSendMoreEth());
        uint256 numberOfRecepients = recepients.length;
        require(numberOfRecepients > 0, AdvanceBuyCoffee__PleaseAddMoreRecepientsForBulkAction());
        uint256 totalEth = msg.value;
        uint256 ethPerRecepient = totalEth / numberOfRecepients;
        uint256 ethRemainderFromIntDivision = totalEth % numberOfRecepients;
        for (uint128 i = 0; i < numberOfRecepients; i++) {
            require(recepients[i] != address(0), AdvanceBuyCoffee__AddressZeroNotAllowed());
            require(recepients[i] != msg.sender, AdvanceBuyCoffee__SelfAddressNotAllowed());
            if (i == 0) {
                addressToTips[recepients[i]] += (ethPerRecepient + ethRemainderFromIntDivision);
            } else {
                addressToTips[recepients[i]] += ethPerRecepient;
            }
        }
        emit AdvanceBuyCoffee__TipReceivedInBulk(msg.sender, recepients, msg.value);
        allTimeEthAmount += msg.value;
        tipsGivenByAddress[msg.sender] += msg.value;
    }

    function getTotalTipsForMe() public view returns (uint256) {
        return addressToTips[msg.sender];
    }

    function withdrawMyTips() public returns (bool) {
        uint256 balance = addressToTips[msg.sender];
        require(balance > 0, AdvanceBuyCoffee__InsufficientFunds(msg.sender));
        addressToTips[msg.sender] = 0;
        (bool success,) = payable(msg.sender).call{value: balance}("");
        require(success, AdvanceBuyCoffee__WithdrawalFailed(msg.sender));
        return true;
    }

    function getAllTimeEthAmount() public view returns (uint256) {
        return allTimeEthAmount;
    }
}
