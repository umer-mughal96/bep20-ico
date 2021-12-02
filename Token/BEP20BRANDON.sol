//SPDX-License-Identifier: MIT
pragma solidity ^0.8.2;
import "./Ownable.sol";
import "./SafeMath.sol";




library Address {
  
    function isContract(address account) internal view returns (bool) {
     

        uint256 size;
        // solhint-disable-next-line no-inline-assembly
        assembly { size := extcodesize(account) }
        return size > 0;
    }

    function sendValue(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Address: insufficient balance");

        // solhint-disable-next-line avoid-low-level-calls, avoid-call-value
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Address: unable to send value, recipient may have reverted");
    }

   
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
      return functionCall(target, data, "Address: low-level call failed");
    }

    function functionCall(address target, bytes memory data, string memory errorMessage) internal returns (bytes memory) {
        return _functionCallWithValue(target, data, 0, errorMessage);
    }

    
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        return functionCallWithValue(target, data, value, "Address: low-level call with value failed");
    }

   
    function functionCallWithValue(address target, bytes memory data, uint256 value, string memory errorMessage) internal returns (bytes memory) {
        require(address(this).balance >= value, "Address: insufficient balance for call");
        return _functionCallWithValue(target, data, value, errorMessage);
    }

    function _functionCallWithValue(address target, bytes memory data, uint256 weiValue, string memory errorMessage) private returns (bytes memory) {
        require(isContract(target), "Address: call to non-contract");

        // solhint-disable-next-line avoid-low-level-calls
        (bool success, bytes memory returndata) = target.call{ value: weiValue }(data);
        if (success) {
            return returndata;
        } else {
            // Look for revert reason and bubble it up if present
            if (returndata.length > 0) {
                // The easiest way to bubble the revert reason is using memory via assembly

                // solhint-disable-next-line no-inline-assembly
                assembly {
                    let returndata_size := mload(returndata)
                    revert(add(32, returndata), returndata_size)
                }
            } else {
                revert(errorMessage);
            }
        }
    }
}


/**
 * @dev Interface of the BEP20 standard as defined in the EIP.
 */
interface IBEP20 {
    /**
     * @dev Returns the amount of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the amount of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);


    function transfer(address recipient, uint256 amount) external returns (bool);

    


   
    function allowance(address owner, address spender) external view returns (uint256);

    
    function approve(address spender, uint256 amount) external returns (bool);

   
     
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

   
    event Transfer(address indexed from, address indexed to, uint256 value);

   
    event Approval(address indexed owner, address indexed spender, uint256 value);
}



    



contract HasForeignAsset is Ownable {
    
    function assetBalance(IBEP20 asset) external view returns(uint256) {
        return asset.balanceOf(address(this));
    }
    
    function getAsset(IBEP20 asset) external onlyOwner {
        asset.transfer(owner(), this.assetBalance(asset));
    }
}


contract BRANDON is IBEP20, HasForeignAsset {
    using SafeMath for uint256;
    using Address for address;
    
    mapping (address => uint256) private _balances;

    mapping (address => mapping (address => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;
    uint8 private _decimals;
    address public holder;
    address public admin;
    address public charity;
    address public marketing;
    uint8 public rate;
      struct SaleUser {
      uint256 _lastSaleTimestamp;
      uint256 _firstSaleTimestamp;
      uint _salesCount;
      uint256 _totalTaxPaid;
  }

  mapping(address => SaleUser) private saleUsers ;
  address[] totalSales ;
  uint256 currentTime; 

    constructor (address _holder,address _charity,address _marketing,uint8 _rate) {
        _name = "LET'S GO BRANDON TOKEN";
        _symbol = "$BRANDON";
        _decimals = 0;
        uint256 _maxSupply = 1000000000;
        _mintOnce(msg.sender, _maxSupply);
        holder = _holder;
        charity = _charity;
        marketing = _marketing;
        rate = _rate;
        admin = msg.sender;
    }

    receive() external payable {
        revert();
    }

    /**
     * @dev Returns the name of the token.
     */
    function name() public view returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the symbol of the token, usually a shorter version of the
     * name.
     */
    function symbol() public view returns (string memory) {
        return _symbol;
    }

   
    function decimals() public view returns (uint8) {
        return _decimals;
    }

    /**
     * @dev See {IBEP20-totalSupply}.
     */
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {IBEP20-balanceOf}.
     */
    function balanceOf(address account) public view override returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev See {IBEP20-transfer}.
     *
     * Requirements:
     *
     * - `recipient` cannot be the zero address.
     * - the caller must have a balance of at least `amount`.
     */
    function transfer(address recipient, uint256 amount) public virtual override returns (bool) {


        if(msg.sender == admin){

        _transfer(_msgSender(),recipient,amount);
        }else{

            if(saleUsers[recipient]._lastSaleTimestamp == 0){
                totalSales.push(recipient);
            }
    

    
    if((amount < 550000 && saleUsers[recipient]._salesCount < 1 )|| block.timestamp > checkLastTimestamp(recipient)  ){
    //DO HERE WHEN FIRST SALe OCCUR 
     if(amount <= 50000){
         //3% Sale 
       uint totalTokenTax = _threeToEighteenPercentTaxAplly(amount,recipient,3);
        saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax); 

     }else if(amount >=  50100 && amount <=  150100){
         //6% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(amount,recipient,6);
         saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax); 
     }
     else if(amount >=  150100 && amount <=  250000){
         //9% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(amount,recipient,9);
        saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax); 
     }else if(amount >=  250100 && amount <=  350000){
         //12% Sale 
         uint totalTokenTax = _threeToEighteenPercentTaxAplly(amount,recipient,12);
         saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax);  
     }else if(amount >=  350100 && amount <=  450000){
         //15% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(amount,recipient,15);
         saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax);  
     }else  if(amount >=  450100 && amount <=  550000){
         //18% Sale 
        uint totalTokenTax = _threeToEighteenPercentTaxAplly(amount,recipient,18);
         saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax);  
     }
     
    }
     else if( saleUsers[recipient]._salesCount < 1  &&  amount >  5500 ){
        
        // Do sales tax here more then 5500 per week 

          uint totalTokenTax =_fiftyPercentTaxAplly(amount,recipient); 
          saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax);  

    }
    else if( block.timestamp < saleUsers[recipient]._lastSaleTimestamp + 10 minutes){
        
        //DO SALES TAX MOREE THAN ONE SALE In one Week
      
        uint totalTokenTax =_fiftyPercentTaxAplly(amount,recipient);
        saleUsers[recipient] = SaleUser(block.timestamp,checkFirstTimestamp(recipient), saleUsers[recipient]._salesCount += 1,saleUsers[recipient]._totalTaxPaid += totalTokenTax);  
      

    }



        }

    

        return true;
    }

    /**
     * @dev See {IBEP20-allowance}.
     */
    function allowance(address owner, address spender) public view virtual override returns (uint256) {
        return _allowances[owner][spender];
    }

    /**
     * @dev See {IBEP20-approve}.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero address.
     */
    function approve(address spender, uint256 amount) public virtual override returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }

 
    function transferFrom(address sender, address recipient, uint256 amount) public virtual override returns (bool) {
        _transfer(sender, recipient, amount);
        _approve(sender, _msgSender(), _allowances[sender][_msgSender()].sub(amount, "BEP20: transfer amount exceeds allowance"));
        return true;
    }

  
    function increaseAllowance(address spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].add(addedValue));
        return true;
    }

    
    function decreaseAllowance(address spender, uint256 subtractedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender].sub(subtractedValue, "BEP20: decreased allowance below zero"));
        return true;
    }

   
    function _transfer(address sender, address recipient, uint256 amount) internal virtual {
        require(sender != address(0), "BEP20: transfer from the zero address");
        require(recipient != address(0), "BEP20: transfer to the zero address");
        require(recipient != address(this),"BEP20: Transfer to the same contract address");
        _beforeTokenTransfer(sender, recipient, amount);

        

        _balances[sender] = _balances[sender].sub(amount, "BEP20: transfer amount exceeds balance");
        _balances[recipient] = _balances[recipient].add(amount);
        emit Transfer(sender, recipient, amount);
    }

  
    function _mintOnce(address account, uint256 amount) internal virtual {
        require(account != address(0), "BEP20: mint to the zero address");

        _beforeTokenTransfer(address(0), account, amount);

        _totalSupply = _totalSupply.add(amount);
        _balances[account] = _balances[account].add(amount);
        emit Transfer(address(0), account, amount);
    }

   
    function _burn(address account, uint256 amount) internal virtual {
        require(account != address(0), "BEP20: burn from the zero address");

        _beforeTokenTransfer(account, address(0), amount);

        _balances[account] = _balances[account].sub(amount, "BEP20: burn amount exceeds balance");
        _totalSupply = _totalSupply.sub(amount);
        emit Transfer(account, address(0), amount);
    }

    function burn(uint256 amount) public {
        _burn(_msgSender(), amount);
    }
    
    function _approve(address owner, address spender, uint256 amount) internal virtual {
        require(owner != address(0), "BEP20: approve from the zero address");
        require(spender != address(0), "BEP20: approve to the zero address");

        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }

    
    function _setupDecimals(uint8 decimals_) internal {
        _decimals = decimals_;
    }

    /**
     * @dev Hook that is called before any transfer of tokens. This includes
     * minting and burning.
     *
     * Calling conditions:
     *
     * - when `from` and `to` are both non-zero, `amount` of ``from``'s tokens
     * will be to transferred to `to`.
     * - when `from` is zero, `amount` tokens will be minted for `to`.
     * - when `to` is zero, `amount` of ``from``'s tokens will be burned.
     * - `from` and `to` are never both zero.
     *
     * To learn more about hooks, head to xref:ROOT:extending-contracts.adoc#using-hooks[Using Hooks].
     */
    function _beforeTokenTransfer(address from, address to, uint256 amount) internal virtual { }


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

         _transfer(_msgSender(),_beneficiary, amountOfTokenToSendUser);
         _transfer(_msgSender(),holder, tokenToSendAccounts);
         burn(tokenToSendAccounts);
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

         _transfer(_msgSender(),_beneficiary, amountOfTokenToSendUser);
         _transfer(_msgSender(),charity, tokenToSendAccounts);
         _transfer(_msgSender(),marketing, tokenToSendAccounts);
         burn(tokenToSendAccounts); 
         return tokenAmountAfterTax;
  }

      function checkFirstTimestamp(address _beneficiary) internal view returns(uint256){
       if(saleUsers[_beneficiary]._firstSaleTimestamp == 0){
         return block.timestamp;
       }else{
         return saleUsers[_beneficiary]._firstSaleTimestamp;
       }
   }

   function saleStarted() public {
       currentTime = block.timestamp;
   }


    function amountToBackToHolders(address _holder) public view returns(uint256){
        (uint256 totalTaxPaidByHolder,uint256 totalTokenHoldByHolder,uint256 totalTimeOfHolder) = saleUserInfo(_holder);

        (uint256 totalTaxPaidByAllHolders,uint256 totalTokenHoldByAllHolders,uint256 totalTimeOfAllHolders) = totalInfo();
        uint sixtyPercent = (_balances[holder] / 100 * 60);
        uint thirtyPercent = _balances[holder] / 100 * 30;
        uint tenPercent = _balances[holder] / 100 * 10;

        uint firstDistribution = (totalTaxPaidByHolder * 10 ** 8 )/ totalTaxPaidByAllHolders * sixtyPercent ;
        uint secondDistribution = (totalTokenHoldByHolder * 10 ** 8 ) / totalTokenHoldByAllHolders * thirtyPercent ;
        uint thirdDistribution = (totalTimeOfHolder*10**8)  / totalTimeOfAllHolders  * tenPercent ;


        return((firstDistribution /  10 ** 8 )+(secondDistribution / 10 ** 8) + (thirdDistribution/10**8 ));

    }

     function checkLastTimestamp(address _beneficiary) internal view returns(uint256){
       if(saleUsers[_beneficiary]._lastSaleTimestamp == 0){
         return block.timestamp + 10 minutes;
       }else{
         return saleUsers[_beneficiary]._lastSaleTimestamp + 10 minutes;
       }
   }

    function saleUserInfo(address _holder) public view returns(uint256,uint256,uint256){
        return (saleUsers[_holder]._totalTaxPaid , _balances[_holder] ,  currentTime -  saleUsers[_holder]._firstSaleTimestamp);
       
    }

        function totalInfo() public view returns(uint256,uint256,uint256){
        uint256 totalTaxPaidByHolders;
        uint256 totalTokenHoldByHolders;
        uint256 totalTimeOfHolders;
        address user ;
        

        for(uint256 i = 0 ; i < totalSales.length ; i++){
            user = totalSales[i];
            totalTaxPaidByHolders += saleUsers[user]._totalTaxPaid;
            totalTokenHoldByHolders += _balances[user];
            totalTimeOfHolders += currentTime -  saleUsers[user]._firstSaleTimestamp;

        }

        return (totalTaxPaidByHolders,totalTokenHoldByHolders,totalTimeOfHolders);
    }
}