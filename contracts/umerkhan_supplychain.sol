// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Supply chain tracking contract for Polygon test deployments
/// @notice Handles role assignment, product registration, ownership transfers,
///         and immutable audit history from manufacturer to customer.
contract umerkhan_supplychain {
    enum Role {
        None,
        Manufacturer,
        Distributor,
        Retailer,
        Customer
    }

    enum Status {
        Registered,
        InTransit,
        Delivered
    }

    struct HistoryEntry {
        address owner;
        Role role;
        string action;
        uint256 timestamp;
    }

    struct Product {
        uint256 id;
        string name;
        string description;
        address currentOwner;
        Role currentRole;
        Status status;
        bool exists;
    }

    address public immutable admin;
    mapping(address => Role) public roles;
    mapping(uint256 => Product) private products;
    mapping(uint256 => HistoryEntry[]) private productHistory;

    event ParticipantRegistered(address indexed account, Role role);
    event ProductRegistered(uint256 indexed productId, string name, address indexed manufacturer);
    event ProductTransferred(
        uint256 indexed productId,
        address indexed from,
        address indexed to,
        Role toRole,
        Status status
    );

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    modifier onlyRole(Role role) {
        require(roles[msg.sender] == role, "Unauthorized role");
        _;
    }

    modifier productMustExist(uint256 productId) {
        require(products[productId].exists, "Product not found");
        _;
    }

    constructor() {
        admin = msg.sender;
        roles[msg.sender] = Role.Manufacturer;
        emit ParticipantRegistered(msg.sender, Role.Manufacturer);
    }

    function registerParticipant(address account, Role role) external onlyAdmin {
        require(account != address(0), "Zero address");
        require(role != Role.None, "Invalid role");
        roles[account] = role;
        emit ParticipantRegistered(account, role);
    }

    function revokeParticipant(address account) external onlyAdmin {
        roles[account] = Role.None;
        emit ParticipantRegistered(account, Role.None);
    }

    function registerProduct(
        uint256 productId,
        string calldata name,
        string calldata description
    ) external onlyRole(Role.Manufacturer) {
        require(!products[productId].exists, "Product exists");
        require(bytes(name).length > 0, "Name required");
        require(bytes(description).length > 0, "Description required");

        products[productId] = Product({
            id: productId,
            name: name,
            description: description,
            currentOwner: msg.sender,
            currentRole: Role.Manufacturer,
            status: Status.Registered,
            exists: true
        });

        productHistory[productId].push(
            HistoryEntry({
                owner: msg.sender,
                role: Role.Manufacturer,
                action: "Product registered by manufacturer",
                timestamp: block.timestamp
            })
        );

        emit ProductRegistered(productId, name, msg.sender);
    }

    function transferProduct(uint256 productId, address newOwner)
        external
        productMustExist(productId)
    {
        Product storage product = products[productId];
        require(product.currentOwner == msg.sender, "Not product owner");
        require(newOwner != address(0), "Zero address");

        Role senderRole = roles[msg.sender];
        Role receiverRole = roles[newOwner];

        require(senderRole != Role.None && receiverRole != Role.None, "Both roles required");
        require(_isValidTransition(senderRole, receiverRole), "Invalid role order");

        product.currentOwner = newOwner;
        product.currentRole = receiverRole;
        product.status = receiverRole == Role.Customer ? Status.Delivered : Status.InTransit;

        string memory action = _buildActionMessage(senderRole, receiverRole);

        productHistory[productId].push(
            HistoryEntry({
                owner: newOwner,
                role: receiverRole,
                action: action,
                timestamp: block.timestamp
            })
        );

        emit ProductTransferred(productId, msg.sender, newOwner, receiverRole, product.status);
    }

    function getProduct(uint256 productId)
        external
        view
        productMustExist(productId)
        returns (Product memory)
    {
        return products[productId];
    }

    function getProductHistory(uint256 productId)
        external
        view
        productMustExist(productId)
        returns (HistoryEntry[] memory)
    {
        return productHistory[productId];
    }

    function _isValidTransition(Role senderRole, Role receiverRole) private pure returns (bool) {
        if (senderRole == Role.Manufacturer && receiverRole == Role.Distributor) {
            return true;
        }
        if (senderRole == Role.Distributor && receiverRole == Role.Retailer) {
            return true;
        }
        if (senderRole == Role.Retailer && receiverRole == Role.Customer) {
            return true;
        }
        return false;
    }

    function _buildActionMessage(Role fromRole, Role toRole) private pure returns (string memory) {
        if (toRole == Role.Customer) {
            return "Delivered to customer";
        }
        if (fromRole == Role.Manufacturer && toRole == Role.Distributor) {
            return "Dispatched to distributor";
        }
        if (fromRole == Role.Distributor && toRole == Role.Retailer) {
            return "Forwarded to retailer";
        }
        return "Ownership transferred";
    }
}

