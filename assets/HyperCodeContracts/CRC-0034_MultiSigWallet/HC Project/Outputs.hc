/******************************************************************************************
#
#         Circular Protocol
#         CRC-0324 Smart Contract Output Definition
#         January 2024
#
*******************************************************************************************/


// TODO: Insert here anything that needs to happen before the end of the contract execution

if(msg.Type == "C_TYPE_HC_TEST")
{
    // TODO: Enter here anything that needs to be printed to debug your code
    println('Blockchain:' + msg.Blockchain);
    println('ID:' + msg.ID);
    println('From:' + msg.From);
    println('To:' + msg.To);
    println('Type:' + msg.Type);
    println('Timestamp:' + msg.Timestamp);
    println('Signature' + msg.Signature);
}



// Extraction of the smart contract execution state 
_Contract_State = _Save_Contract_State(CRC_Contract);

