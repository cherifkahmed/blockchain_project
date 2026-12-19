// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyVoucherPayout {
    address public immutable signer;

    // CORRECTION 1 : nonces deja utilises
    mapping(uint256 => bool) public usedNonces;

    // Demi-ordre de la courbe secp256k1 (rejette les signatures "malleables")
    uint256 private constant HALF_ORDER = 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0;

    constructor(address _signer) {
        signer = _signer;
    }

    function fund() external payable {}

    // CORRECTION 3 : domaine = adresse du contrat + chainid, dans l'empreinte
    function voucherDigest(address hunter, uint256 amount, uint256 nonce, uint256 deadline)
        public
        view
        returns (bytes32)
    {
        bytes32 h = keccak256(abi.encode(address(this), block.chainid, hunter, amount, nonce, deadline));
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", h));
    }

    function claim(address hunter, uint256 amount, uint256 nonce, uint256 deadline, uint8 v, bytes32 r, bytes32 s)
        external
    {
        require(block.timestamp <= deadline, "Voucher expired"); // CORRECTION 2
        require(!usedNonces[nonce], "Nonce already used"); // CORRECTION 1
        require(uint256(s) <= HALF_ORDER, "Invalid s");

        address recovered = ecrecover(voucherDigest(hunter, amount, nonce, deadline), v, r, s);
        require(recovered != address(0) && recovered == signer, "Invalid signature");

        usedNonces[nonce] = true; // effet AVANT l'interaction

        (bool ok,) = hunter.call{value: amount}("");
        require(ok, "Payment failed");
    }
}

