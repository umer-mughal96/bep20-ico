//SPDX-License-Identifier: MIT
pragma solidity ^0.8.2;

import "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";
import "./Ownable.sol";
import "./SafeMath.sol";
import {BRANDON} from "./BEP20BRANDON.sol";


contract PrivateSale is Ownable{
  using SafeMath for uint256;

  // The token being sold
  BRANDON public token;

  // Address where funds are collected
  address payable public wallet;
  address public holder;
  address public charity;
  address public marketing;

  
  
  
  struct SaleUser {
      uint256 _lastSaleTimestamp;
      uint256 _firstSaleTimestamp;
      uint _salesCount;
      uint256 _totalInvest;
      uint256 _totalTaxPaid;
  }

  mapping(address => SaleUser) private saleUsers ;
  address[] totalSales ;
  
  

  // How many token units a buyer gets per wei


  // Amount of wei raised
  uint256 public weiRaised;

  
  
  uint256 public _endTime;
  
  mapping (address => uint256) tokenHolders;
  /**
   * Event for token purchase logging
   * @param purchaser who paid for the tokens
   * @param beneficiary who got the tokens
   * @param value weis paid for purchase
   * @param amount amount of tokens purchased
   */
  event TokenPurchase(
    address indexed purchaser,
    address indexed beneficiary,
    uint256 value,
    uint256 amount
  );

 
  constructor(address payable _wallet, BRANDON _token ,address _holder,address _charity,address _marketing) {

    require(_wallet != address(0));
  


    wallet = _wallet;
    token = _token;
    _endTime = 1640827306;
    holder = _holder;
    charity = _charity;
    marketing = _marketing;
  }

  fallback () external payable {
    buyTokens(msg.sender);
  }
  
  receive () external payable {
      buyTokens(msg.sender);
  }
    

  
  modifier hasClosed()
  {
      require(block.timestamp < _endTime, "Presale has already finished");
      _;
  }
  
  modifier hasTokens()
  {
      require (token.balanceOf(address(this)) > 0 , "No tokens left");
      _;
  }
  
  modifier isVestingFinished()
  {
      require(block.timestamp > 1622530800, "Vesting period is over");
      _;    //vesting periods ends at 01-06-2021 12:00 pm
      
  }
  
  /**
   * @dev low level token purchase ***DO NOT OVERRIDE***
   * @param _beneficiary Address performing the token purchase
   */

  

  function buyTokens(address _beneficiary) public payable {

    uint256 weiAmount = msg.value;
    _preValidatePurchase(_beneficiary, weiAmount);
    uint256 rate = 10 ** 18 / (getPriceBnbToUSD() * 100 );
    // calculate token amount to be created
    uint256 tokens = _getTokenAmount(weiAmount , rate);
    // uint256 _50Percent = tokens.div(2);

    if(saleUsers[_beneficiary]._lastSaleTimestamp == 0){
        totalSales.push(_beneficiary);
    }
    

    
    if((weiAmount < rateOfOneDollarInWei() * 5500 && saleUsers[_beneficiary]._salesCount < 1 )|| block.timestamp > checkLastTimestamp(_beneficiary)  ){
    //DO HERE WHEN FIRST SALe OCCUR 
     if(weiAmount <= rateOfOneDollarInWei() * 500){
         //3% Sale 
       uint totalTokenTax = _threeToEighteenPercentTaxAplly(tokens,_beneficiary,3);
        saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 

     }else if(weiAmount >= rateOfOneDollarInWei() * 501 && weiAmount <= rateOfOneDollarInWei() * 1501){
         //6% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(tokens,_beneficiary,6);
         saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 
     }
     else if(weiAmount >= rateOfOneDollarInWei() * 1501 && weiAmount <= rateOfOneDollarInWei() * 2500){
         //9% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(tokens,_beneficiary,9);
         saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 
     }else if(weiAmount >= rateOfOneDollarInWei() * 2501 && weiAmount <= rateOfOneDollarInWei() * 3500){
         //12% Sale 
         uint totalTokenTax = _threeToEighteenPercentTaxAplly(tokens,_beneficiary,12);
         saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 
     }else if(weiAmount >= rateOfOneDollarInWei() * 3501 && weiAmount <= rateOfOneDollarInWei() * 4500){
         //15% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(tokens,_beneficiary,15);
         saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 
     }else  if(weiAmount >= rateOfOneDollarInWei() * 4501 && weiAmount <= rateOfOneDollarInWei() * 5500){
         //18% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(tokens,_beneficiary,18);
         saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 
     }
     
    }
     else if( saleUsers[_beneficiary]._salesCount < 1  &&  weiAmount > rateOfOneDollarInWei() * 5500 ){
        
        // Do sales tax here more then 5500 per week 

          uint totalTokenTax =_fiftyPercentTaxAplly(tokens,_beneficiary); 
          saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 

    }
    else if( block.timestamp < saleUsers[_beneficiary]._lastSaleTimestamp + 10 minutes){
        
        //DO SALES TAX MOREE THAN ONE SALE In one Week
      
        uint totalTokenTax =_fiftyPercentTaxAplly(tokens,_beneficiary);
        saleUsers[_beneficiary] = SaleUser(block.timestamp,checkFirstTimestamp(_beneficiary), saleUsers[_beneficiary]._salesCount += 1,saleUsers[_beneficiary]._totalInvest += weiAmount ,saleUsers[_beneficiary]._totalTaxPaid += totalTokenTax); 
      

    }
   
    
    // update state
    weiRaised = weiRaised.add(weiAmount);
    
    
    emit TokenPurchase(
      msg.sender,
      _beneficiary,
      weiAmount,
      tokens
    );


    _forwardFunds();

    
  }

   function rateOfOneDollarInWei() internal view returns(uint256){
       uint256 rate = 10 ** 18 / getPriceBnbToUSD();
       return rate;
   }

    function checkLastTimestamp(address _beneficiary) internal view returns(uint256){
       if(saleUsers[_beneficiary]._lastSaleTimestamp == 0){
         return block.timestamp + 10 minutes;
       }else{
         return saleUsers[_beneficiary]._lastSaleTimestamp + 10 minutes;
       }
   }

    function checkFirstTimestamp(address _beneficiary) internal view returns(uint256){
       if(saleUsers[_beneficiary]._firstSaleTimestamp == 0){
         return block.timestamp;
       }else{
         return saleUsers[_beneficiary]._firstSaleTimestamp;
       }
   }


   function rateOfOneCentInWei() public view returns(uint256){
       uint256 rate = 10 ** 18 / (getPriceBnbToUSD() * 100);
       return rate;
   }

    function _fiftyPercentTaxAplly(
    uint256 tokens,
    address _beneficiary
  )
    internal
     returns(uint256)
  {
        uint256 amountOfTokenToSendUser = tokens / 100 * 50 ;
        uint256 tokenAmountAfterTax = tokens / 100 * 50;
        uint256 tokenToSendAccounts = tokenAmountAfterTax / 2  ;

         _deliverTokens(_beneficiary, amountOfTokenToSendUser);
         _deliverTokens(holder, tokenToSendAccounts);
         _burnTokens(tokenToSendAccounts);  
         tokenHolders[_beneficiary] += amountOfTokenToSendUser;
         return tokenAmountAfterTax;
  }


    function _threeToEighteenPercentTaxAplly(
    uint256 tokens,
    address _beneficiary,
    uint8 taxAmount

  )
    internal
    returns(uint256)
  {
        uint256 amountOfTokenToSendUser = tokens / 100 * (100 - taxAmount) ;
        uint256 tokenAmountAfterTax = tokens / 100 * taxAmount;
        uint256 tokenToSendAccounts = tokenAmountAfterTax / 3  ;

         _deliverTokens(_beneficiary, amountOfTokenToSendUser);
         _deliverTokens(charity, tokenToSendAccounts);
         _deliverTokens(marketing, tokenToSendAccounts);
         _burnTokens(tokenToSendAccounts); 
         tokenHolders[_beneficiary] += amountOfTokenToSendUser;
         return tokenAmountAfterTax;
  }
  
  

 
  function _preValidatePurchase(
    address _beneficiary,
    uint256 _weiAmount
  )
    view internal  hasClosed hasTokens
  {
    require(_beneficiary != address(0));
    require(_weiAmount != 0);
  }


  /**
   * @dev Source of tokens. Override this method to modify the way in which the crowdsale ultimately gets and sends its tokens.
   * @param _beneficiary Address performing the token purchase
   * @param _tokenAmount Number of tokens to be emitted
   */
  function _deliverTokens(
    address _beneficiary,
    uint256 _tokenAmount
  )
    internal
  {
    token.transfer(_beneficiary, _tokenAmount);
  }

   function _burnTokens(
    uint256 _tokenAmount
  )
    internal
  {
    token.burn(_tokenAmount);
  }




  /**
   * @dev Override to extend the way in which ether is converted to tokens.
   * @param _weiAmount Value in wei to be converted into tokens
   * @return Number of tokens that can be purchased with the specified _weiAmount
   */
  function _getTokenAmount(uint256 _weiAmount , uint256 rate)
    internal pure returns (uint256)
  {
    return _weiAmount.div(rate);
  }

  /**
   * @dev Determines how ETH is stored/forwarded on purchases.
   */
  function _forwardFunds() internal {
    wallet.transfer(msg.value);
  }
//bnd contract 0x2514895c72f50D8bd4B4F9b1110F0D6bD2c97526
//rinkbey ether 0x143db3CEEfbdfe5631aDD3E50f7614B6ba708BA7
  function getPriceBnbToUSD() internal view returns(uint256){
        //  AggregatorV3Interface priceFeeds = AggregatorV3Interface(0x2514895c72f50D8bd4B4F9b1110F0D6bD2c97526);
        //  (,int256 answer,,,) = priceFeeds.latestRoundData();
        //  return uint256(answer / 100000000);
        return 627;
    }

    function totalInfo() public view returns(uint256,uint256){
        uint256 totalTaxPaidByHolders;
        uint256 totalTokenHoldByHolders;
        uint256 totalTimeOfHolders;
        address user ;

        for(uint256 i = 0 ; i < totalSales.length ; i++){
            user = totalSales[i];
            totalTaxPaidByHolders += saleUsers[user]._totalTaxPaid;
            totalTokenHoldByHolders += tokenHolders[user];
            totalTimeOfHolders += saleUsers[user]._firstSaleTimestamp;

        }

        return (totalTaxPaidByHolders,totalTokenHoldByHolders);
    }


     



    function saleUserInfo(address _holder) public view returns(uint256,uint256,uint256){
        return (saleUsers[_holder]._totalTaxPaid , tokenHolders[_holder] , block.timestamp - saleUsers[_holder]._firstSaleTimestamp);
       
    }
  
  function withdraw (address withdrawer) public isVestingFinished
  {
      require(withdrawer != address(0), "BEP20: Transfer to zero address");
      uint256 withdrawnAmount = tokenHolders[withdrawer];
      _deliverTokens(withdrawer, withdrawnAmount);
  }
  function sendTokensBack() public onlyOwner hasClosed
  {
     token.transferFrom(address(this), msg.sender, token.balanceOf(address(this)));

  }
}

