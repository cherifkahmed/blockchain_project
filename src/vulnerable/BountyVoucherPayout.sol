// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BountyVoucherPayout {
    address public immutable signer; // l'entreprise qui signe les bons

    constructor(address _signer) {
        signer = _signer;
    }

    function fund() external payable {}

    // Empreinte du bon : seulement (hacker, montant)
    function voucherDigest(address hunter, uint256 amount) public pure returns (bytes32) {
        bytes32 h = keccak256(abi.encodePacked(hunter, amount));
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", h));
    }

    // VULNERABLE : rien n'empeche de reutiliser la meme signature
    function claim(address hunter, uint256 amount, uint8 v, bytes32 r, bytes32 s) external {
        address recovered = ecrecover(voucherDigest(hunter, amount), v, r, s);
        require(recovered != address(0) && recovered == signer, "Invalid signature");

        (bool ok, ) = hunter.call{value: amount}("");
        require(ok, "Payment failed");
    }
}

