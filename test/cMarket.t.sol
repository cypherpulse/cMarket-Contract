// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {cMarket} from "../src/cMarket.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// Custom errors for testing
error cMarket__InvalidPrice();
error cMarket__ListingDoesNotExist();
error cMarket__ListingNotActive();
error cMarket__NotSeller();
error cMarket__IncorrectPaymentAmount();
error cMarket__PaymentFailed();
error cMarket__InvalidPaymentAsset();

// Simple ERC20 Mock for testing
contract ERC20Mock is IERC20 {
    string public name;
    string public symbol;
    uint8 public decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    constructor(string memory _name, string memory _symbol, address _initialAccount, uint256 _initialBalance) {
        name = _name;
        symbol = _symbol;
        _mint(_initialAccount, _initialBalance);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(allowance[from][msg.sender] >= amount, "ERC20: insufficient allowance");
        allowance[from][msg.sender] -= amount;
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(balanceOf[from] >= amount, "ERC20: insufficient balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }

    function _mint(address to, uint256 amount) internal {
        balanceOf[to] += amount;
        totalSupply += amount;
        emit Transfer(address(0), to, amount);
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract cMarketTest is Test {
    cMarket market;
    ERC20Mock cusd;
    address seller = makeAddr("seller");
    address buyer = makeAddr("buyer");
    uint256 price = 1 ether;

    function setUp() public {
        cusd = new ERC20Mock("cUSD", "cUSD", address(this), 1000 ether);
        market = new cMarket(address(cusd));
    }

    function testCreateListingWithCelo() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        cMarket.Listing memory listing = market.getListing(0);
        assertEq(listing.seller, seller);
        assertEq(listing.title, "Item");
        assertEq(listing.price, price);
        assertEq(uint256(listing.paymentAsset), uint256(cMarket.PaymentAsset.CELO));
        assertTrue(listing.isActive);
    }

    function testCreateListingWithCusd() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(1));

        cMarket.Listing memory listing = market.getListing(0);
        assertEq(uint256(listing.paymentAsset), uint256(cMarket.PaymentAsset.CUSD));
    }

    function testCreateListingInvalidPrice() public {
        vm.prank(seller);
        vm.expectRevert(cMarket__InvalidPrice.selector);
        market.createListing("Item", "Description", 0, uint8(0));
    }

    function testCreateListingInvalidAsset() public {
        vm.prank(seller);
        vm.expectRevert(cMarket__InvalidPaymentAsset.selector);
        market.createListing("Item", "Description", price, uint8(2));
    }

    function testBuyListingWithCelo() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        uint256 sellerBalanceBefore = seller.balance;
        vm.deal(buyer, price);
        vm.prank(buyer);
        market.buyListing{value: price}(0);

        assertEq(seller.balance, sellerBalanceBefore + price);
        assertFalse(market.isActive(0));
    }

    function testBuyListingWithCeloIncorrectAmount() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        vm.deal(buyer, price);
        vm.prank(buyer);
        vm.expectRevert(cMarket__IncorrectPaymentAmount.selector);
        market.buyListing{value: price / 2}(0);
    }

    function testBuyListingWithCusd() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(1));

        cusd.mint(buyer, price);
        vm.prank(buyer);
        cusd.approve(address(market), price);

        uint256 sellerBalanceBefore = cusd.balanceOf(seller);
        vm.prank(buyer);
        market.buyListing(0);

        assertEq(cusd.balanceOf(seller), sellerBalanceBefore + price);
        assertFalse(market.isActive(0));
    }

    function testBuyListingWithCusdNoApproval() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(1));

        cusd.mint(buyer, price);
        vm.prank(buyer);
        vm.expectRevert("ERC20: insufficient allowance");
        market.buyListing(0);
    }

    function testBuyListingNotActive() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        vm.prank(seller);
        market.cancelListing(0);

        vm.deal(buyer, price);
        vm.prank(buyer);
        vm.expectRevert(cMarket__ListingNotActive.selector);
        market.buyListing{value: price}(0);
    }

    function testBuyListingDoesNotExist() public {
        vm.expectRevert(cMarket__ListingDoesNotExist.selector);
        market.buyListing(0);
    }

    function testCancelListing() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        vm.prank(seller);
        market.cancelListing(0);

        assertFalse(market.isActive(0));
    }

    function testCancelListingNotSeller() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        vm.prank(buyer);
        vm.expectRevert(cMarket__NotSeller.selector);
        market.cancelListing(0);
    }

    function testCancelListingNotActive() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        vm.prank(seller);
        market.cancelListing(0);

        vm.prank(seller);
        vm.expectRevert(cMarket__ListingNotActive.selector);
        market.cancelListing(0);
    }

    function testGetListing() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        cMarket.Listing memory listing = market.getListing(0);
        assertEq(listing.seller, seller);
    }

    function testIsActive() public {
        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        assertTrue(market.isActive(0));

        vm.prank(seller);
        market.cancelListing(0);

        assertFalse(market.isActive(0));
    }

    function testGetNextListingId() public {
        assertEq(market.getNextListingId(), 0);

        vm.prank(seller);
        market.createListing("Item", "Description", price, uint8(0));

        assertEq(market.getNextListingId(), 1);
    }
}