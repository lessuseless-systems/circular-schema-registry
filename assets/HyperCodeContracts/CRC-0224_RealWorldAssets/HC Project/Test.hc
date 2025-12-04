/******************************************************************************************
#
#         Circular Protocol
#         CRC-0224 Smart Contract Endpoints Test
#         January 2024
#
*******************************************************************************************/



// TODO: Testing Program*************************************************************************
// 1) This script will be executed only during the Smart Contract testing/debugging
//    and will not be executed once the contract is deployed.
//    Enter here the endpoint/printing function that you wish to test when using the 
//    debugging mode.
// 2) You can enter more tban one endpoint if you wish and observe the state of the 
//    smart contract and the contract output on the Output Terminal of the IDE


println(CRC_Contract.balance);

CRC_Contract.Drop("Alice", 100);
CRC_Contract.balanceOf("Alice");

CRC_Contract.Drop("Bob", 100);
CRC_Contract.balanceOf("Bob");

CRC_Contract.balanceOf("Alice");
CRC_Contract.transfer("Alice", "Bob", 100);

CRC_Contract.balanceOf("Alice");
CRC_Contract.approve("Alice", "Bob", 50);

CRC_Contract.transferFrom("Alice", "Bob", "Charlie", 30);

CRC_Contract.balanceOf("Alice");
CRC_Contract.balanceOf("Bob");
CRC_Contract.balanceOf("Charlie");
println(CRC_Contract.balance);