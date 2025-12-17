// SPDX-License-Identifier: MIT
// Layout of the contract file:
// version
// imports
// errors
// interfaces, libraries, contract

// Inside Contract:
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions

pragma solidity ^0.8.28;

// imports
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// errors
error cMarket__InvalidPrice();
error cMarket__ListingDoesNotExist();
error cMarket__ListingNotActive();
error cMarket__NotSeller();
error cMarket__IncorrectPaymentAmount();
error cMarket__PaymentFailed();
error cMarket__InvalidPaymentAsset();

// interfaces, libraries, contract

/**
 * @title cMarket - Simple Marketplace on Celo
 * @notice A minimal but robust marketplace smart contract for the Celo network.
 * Sellers can create listings for items, and buyers can purchase them using either native CELO or cUSD (ERC-20).
 * @dev Supports two payment assets: CELO and cUSD. Listings are stored with unique IDs.
 * Deployment to Celo testnet/mainnet is handled via Foundry config and forge script using the appropriate RPC.
 */
contract cMarket {
    // Type declarations
    enum PaymentAsset {
        CELO,
        CUSD
    }

    struct Listing {
        address seller;
        string title;
        string description;
        uint256 price;
        PaymentAsset paymentAsset;
        bool isActive;
    }

    // State variables
    mapping(uint256 => Listing) private sListings;
    uint256 private sNextListingId;
    address private immutable I_CUSD;
    address private immutable I_OWNER;

    // Events
    event ListingCreated(
        uint256 indexed listingId,
        address indexed seller,
        string title,
        uint256 price,
        PaymentAsset paymentAsset
    );
    event ListingPurchased(
        uint256 indexed listingId,
        address indexed buyer,
        uint256 price,
        PaymentAsset paymentAsset
    );
    event ListingCancelled(uint256 indexed listingId, address indexed seller);

    // Modifiers
    modifier onlySeller(uint256 listingId) {
        _onlySeller(listingId);
        _;
    }

    modifier listingExists(uint256 listingId) {
        _listingExists(listingId);
        _;
    }

    modifier listingActive(uint256 listingId) {
        _listingActive(listingId);
        _;
    }

    // Internal functions for modifiers
    function _onlySeller(uint256 listingId) internal view {
        if (sListings[listingId].seller != msg.sender) {
            revert cMarket__NotSeller();
        }
    }

    function _listingExists(uint256 listingId) internal view {
        if (listingId >= sNextListingId) {
            revert cMarket__ListingDoesNotExist();
        }
    }

    function _listingActive(uint256 listingId) internal view {
        if (!sListings[listingId].isActive) {
            revert cMarket__ListingNotActive();
        }
    }

    // Functions

    // constructor
    /**
     * @notice Constructor to initialize the cMarket contract.
     * @param cusd The address of the cUSD ERC-20 token contract on Celo.
     */
    constructor(address cusd) {
        I_CUSD = cusd;
        I_OWNER = msg.sender;
    }

    // external
    /**
     * @notice Creates a new listing for sale.
     * @param title The title of the item.
     * @param description The description of the item.
     * @param price The price of the item in the specified asset.
     * @param paymentAsset The asset to use for payment (0 for CELO, 1 for CUSD).
     */
    function createListing(
        string memory title,
        string memory description,
        uint256 price,
        uint8 paymentAsset
    ) external {
        if (price == 0) {
            revert cMarket__InvalidPrice();
        }
        if (paymentAsset > 1) {
            revert cMarket__InvalidPaymentAsset();
        }
        uint256 listingId = sNextListingId;
        sListings[listingId] = Listing({
            seller: msg.sender,
            title: title,
            description: description,
            price: price,
            paymentAsset: PaymentAsset(paymentAsset),
            isActive: true
        });
        sNextListingId++;
        emit ListingCreated(listingId, msg.sender, title, price, PaymentAsset(paymentAsset));
    }

    /**
     * @notice Purchases an active listing.
     * @param listingId The ID of the listing to purchase.
     */
    function buyListing(uint256 listingId)
        external
        payable
        listingExists(listingId)
        listingActive(listingId)
    {
        Listing memory listing = sListings[listingId];
        if (listing.paymentAsset == PaymentAsset.CELO) {
            if (msg.value != listing.price) {
                revert cMarket__IncorrectPaymentAmount();
            }
            (bool success, ) = listing.seller.call{value: msg.value}("");
            if (!success) {
                revert cMarket__PaymentFailed();
            }
        } else if (listing.paymentAsset == PaymentAsset.CUSD) {
            if (msg.value != 0) {
                revert cMarket__IncorrectPaymentAmount();
            }
            bool success = IERC20(I_CUSD).transferFrom(
                msg.sender,
                listing.seller,
                listing.price
            );
            if (!success) {
                revert cMarket__PaymentFailed();
            }
        }
        sListings[listingId].isActive = false;
        emit ListingPurchased(listingId, msg.sender, listing.price, listing.paymentAsset);
    }

    /**
     * @notice Cancels an active listing. Only the seller can cancel.
     * @param listingId The ID of the listing to cancel.
     */
    function cancelListing(uint256 listingId)
        external
        listingExists(listingId)
        listingActive(listingId)
        onlySeller(listingId)
    {
        sListings[listingId].isActive = false;
        emit ListingCancelled(listingId, msg.sender);
    }

    // view & pure functions
    /**
     * @notice Gets the details of a listing.
     * @param listingId The ID of the listing.
     * @return The Listing struct.
     */
    function getListing(uint256 listingId)
        external
        view
        listingExists(listingId)
        returns (Listing memory)
    {
        return sListings[listingId];
    }

    /**
     * @notice Checks if a listing is active.
     * @param listingId The ID of the listing.
     * @return True if active, false otherwise.
     */
    function isActive(uint256 listingId)
        external
        view
        listingExists(listingId)
        returns (bool)
    {
        return sListings[listingId].isActive;
    }

    /**
     * @notice Gets the next listing ID (for frontend iteration).
     * @return The next listing ID.
     */
    function getNextListingId() external view returns (uint256) {
        return sNextListingId;
    }

    function getCusd() external view returns (address) {
        return I_CUSD;
    }

    /**
     * @notice Gets the owner address.
     * @return The owner address.
     */
    function getOwner() external view returns (address) {
        return I_OWNER;
    }
}