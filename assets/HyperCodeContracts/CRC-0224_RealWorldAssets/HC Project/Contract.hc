/******************************************************************************************
#
#         Circular Protocol
#         CRC-0224 Smart Contract Template for Real World Asset token (RWA) 
#         January 2024
#
*******************************************************************************************/

// TODO: Define CRC_Contract object *******************************************************
// Modify this template to build your DApp

var CRC_Contract = {

    // TODO: Contract Class Initialization
    totalSupply: 100000000,  // Token Total Supply
    balance: 100000000,      // Initial Balance before sale
    balances: {},            // Array of Balances
    allowances: {},          // Array of Allowances
    Name: "MyToken",         // AssetName name
    Symbol: "MTK",           // Asset Tiker

    // TODO: Enter here all the contract endpoints 
    
    // Balance Request
    balanceOf: function (owner) {
        var balance = this.balances[owner] || 0;
        print("Balance of " + owner + ": " + balance + "\n");
        return balance;
    },

    // Drop Endpoint to transfer tokens from the Contract balance to a wallet 
    Drop: function (to, amount) {
        if (this.balances[to]) {
            this.balances[to] += amount;
            this.balance -= amount;
            print("Contract transferred " + amount + " tokens to " + to + "\n");
            return true;
        }
        else
        {
            this.balances[to] = amount;
            this.balance -= amount;
            print("Contract transferred " + amount + " tokens to " + to + "\n");
            return true;
        }
        
        return false;
    },

    // Token transfer between wallets
    transfer: function (sender, to, value) {
        if (this.balances[sender] >= value && value > 0) {
            this.balances[sender] -= value;
            this.balances[to] = (this.balances[to] || 0) + value;
            print(sender + " transferred " + value + " tokens to " + to + "\n");
            return true;
        }
        print("Transfer failed\n");
        return false;
    },

    // transaction approval
    approve: function (owner, spender, value) {
        this.allowances[owner + '_' + spender] = value;
        print(owner + " approved " + spender + " to spend " + value + " tokens\n");
        return true;
    },

    // transfer from the owner  
    transferFrom: function (owner, sender, to, value) {
        var allowance = this.allowances[owner + '_' + sender] || 0;
        if (allowance >= value && this.transfer(sender, to, value)) {
            this.allowances[owner + '_' + sender] = allowance - value;
            print(sender + " transferred " + value + " tokens from " + owner + " to " + to + "\n");
            return true;
        }
        print("Transfer from " + owner + " to " + to + " failed\n");
        return false;
    }
};



