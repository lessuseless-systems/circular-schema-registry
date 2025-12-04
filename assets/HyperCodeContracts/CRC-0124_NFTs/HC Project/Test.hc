/******************************************************************************************
*
*         Circular Protocol
*         Smart Contract Endpoints Test
*         January 2024
*
*******************************************************************************************/

/**
 * Here you can test the different contract's endpoints
 *
 * IMPORTANT: this piece of code will be executed only in debugging mode and it will 
 * emulate the transaction payload. Transaction payloads have usually only one call,
 * but the testing mode will allow you to add extra code creates the desired testing 
 * conditions. It is important to undertand that in debugging mode, no effect will be
 * produced on the wallet. In testing mode (transaction on the sandbox blockchain)
 * the wallets will be affected by the transactions.
/*

/**
 * Here you can assign manually the request details to recreate the desired conditions
 * msg.Blockchain='0x8a20baa40c45dc5055aeb26197c203e576ef389d9acb171bd62da11dc5ad72b2';
 * msg.ID='0x0000000000000000000000000000000000000000000'; 
 * msg.From='enter here your desired From Address';
 * msg.To='Text_Contract';
 * msg.Type='';
 * msg.Timestamp='';
 * msg.Signature='';
*/


/** 1 - Contract constructor testing ******************************************************/

CRC_Contract._constructor();



/** 2 - Request total token supply ********************************************************/

CRC_Contract.__GetTotalSupply();


/** 3 - Request total token circulating supply ********************************************/

//CRC_Contract.__GetCirculatingSupply();


/** 4 - Uncomment to test the GetBalance **************************************************/

//CRC_Contract.__GetBalance('0xe2e86db8f44ceae4750a2a055b38cb3ae326bc1c282f09e7c0cc1f585984bdf2');


/** 5 - Drop testing **********************************************************************/

// Assign to msg.From the owner address in order to  simulate a call from the contract's owner
//msg.From = '0xe2e86db8f44ceae4750a2a055b38cb3ae326bc1c282f09e7c0cc1f585984bdf2';

// drop to a desired address
//CRC_Contract.Drop('0x02fc8b01bfc5dc2911941871e6de81f5f6fe60f3961343f802ad78e7e077ea32', 1000);




/** 6 - Uncomment to test the transfer ****************************************************/

//CRC_Contract.Transfer('0x02fc8b01bfc5dc2911941871e6de81f5f6fe60f3961343f802ad78e7e077ea32', 1000);




/** 7 - uncomment to test the Approve *****************************************************/

//CRC_Contract.Approve('0x02fc8b01bfc5dc2911941871e6de81f5f6fe60f3961343f802ad78e7e077ea32', 100);




/** 8 - Uncomment to test the TransferFrom ************************************************/

//msg.From = '0x02fc8b01bfc5dc2911941871e6de81f5f6fe60f3961343f802ad78e7e077ea32';
//CRC_Contract.TransferFrom('0xe2e86db8f44ceae4750a2a055b38cb3ae326bc1c282f09e7c0cc1f585984bdf2', 
//                          '0xe2e86db8f44ceae4750a2a055b38cb3ae326bc1c282f09e7c0cc1f585984bdf2', 100);