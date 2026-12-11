
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSigWallet {

    // Wallet owners
    address[] public owners;

    uint public requiredApprovals;

    mapping(address => bool) public isOwner;

    // Transaction structure
    struct Transaction {
        address payable to;
        uint value;
        bytes data;
        bool executed;
        uint numConfirmations;
    }

    // All transactions
    Transaction[] public transactions;

    // Transaction confirmations
    mapping(uint => mapping(address => bool))
        public isConfirmed;

    // Events
    event Deposit(address indexed sender, uint amount);

    event SubmitTransaction(
        uint indexed txIndex,
        address indexed owner,
        address to,
        uint value,
        bytes data
    );

    event ConfirmTransaction(
        uint indexed txIndex,
        address indexed owner
    );

    event RevokeConfirmation(
        uint indexed txIndex,
        address indexed owner
    );

    event ExecuteTransaction(
        uint indexed txIndex,
        address indexed owner
    );

    // Only wallet owners can call
    modifier onlyOwner() {
        require(isOwner[msg.sender], "Not owner");
        _;
    }

    // Valid transaction index
    modifier txExists(uint _txIndex) {
        require(
            _txIndex < transactions.length,
            "Transaction does not exist"
        );
        _;
    }

    // Constructor
    constructor(
        address[] memory _owners,
        uint _requiredApprovals
    ) {
        require(_owners.length > 0, "Owners required");

        require(
            _requiredApprovals > 0 &&
            _requiredApprovals <= _owners.length,
            "Invalid approvals"
        );

        for (uint i = 0; i < _owners.length; i++) {

            address owner = _owners[i];

            require(owner != address(0), "Invalid address");
            require(!isOwner[owner], "Duplicate owner");

            isOwner[owner] = true;
            owners.push(owner);
        }

        requiredApprovals = _requiredApprovals;
    }

    // Receive ETH
    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    // Submit transaction
    function submitTransaction(
        address payable _to,
        uint _value,
        bytes memory _data
    ) public onlyOwner {

        require(_to != address(0), "Invalid recipient");

        uint txIndex = transactions.length;

        transactions.push(
            Transaction({
                to: _to,
                value: _value,
                data: _data,
                executed: false,
                numConfirmations: 0
            })
        );

        emit SubmitTransaction(
            txIndex,
            msg.sender,
            _to,
            _value,
            _data
        );
    }

    // Confirm transaction
    function confirmTransaction(
        uint _txIndex
    )
        public
        onlyOwner
        txExists(_txIndex)
    {
        Transaction storage transaction = transactions[_txIndex];

        require(!transaction.executed, "Already executed");

        require(
            !isConfirmed[_txIndex][msg.sender],
            "Already confirmed"
        );

        isConfirmed[_txIndex][msg.sender] = true;

        transaction.numConfirmations++;

        emit ConfirmTransaction(_txIndex, msg.sender);
    }

    // Revoke confirmation
    function revokeConfirmation(
        uint _txIndex
    )
        public
        onlyOwner
        txExists(_txIndex)
    {
        Transaction storage transaction = transactions[_txIndex];

        require(!transaction.executed, "Already executed");

        require(
            isConfirmed[_txIndex][msg.sender],
            "Not confirmed"
        );

        isConfirmed[_txIndex][msg.sender] = false;

        transaction.numConfirmations--;

        emit RevokeConfirmation(_txIndex, msg.sender);
    }

    // Execute transaction
    function executeTransaction(
        uint _txIndex
    )
        public
        onlyOwner
        txExists(_txIndex)
    {
        Transaction storage transaction = transactions[_txIndex];

        require(!transaction.executed, "Already executed");

        require(
            transaction.numConfirmations >= requiredApprovals,
            "Insufficient confirmations"
        );

        transaction.executed = true;

        (bool success, ) = transaction.to.call{
            value: transaction.value
        }(transaction.data);

        require(success, "Transaction failed");

        emit ExecuteTransaction(_txIndex, msg.sender);
    }

    // Get total transaction count
    function getTransactionCount()
        public
        view
        returns (uint)
    {
        return transactions.length;
    }

    // Get complete transaction details
    function getTransaction(
        uint _txIndex
    )
        public
        view
        txExists(_txIndex)
        returns (
            address to,
            uint value,
            bytes memory data,
            bool executed,
            uint numConfirmations
        )
    {
        Transaction storage transaction = transactions[_txIndex];

        return (
            transaction.to,
            transaction.value,
            transaction.data,
            transaction.executed,
            transaction.numConfirmations
        );
    }
}
