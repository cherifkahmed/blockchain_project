// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {BountyPayout} from "../../src/secure/BountyPayout.sol";

// Hunter malveillant : tente de rappeler withdrawReward() quand il recoit l'ETH
contract ReentrantHunter {
    BountyPayout public immutable payout;
    uint256 public depth;

    constructor(BountyPayout _payout) {
        payout = _payout;
    }

    function attack() external {
        depth = 0;
        payout.withdrawReward();
    }

    receive() external payable {
        if (depth < 3) {
            depth++;
            // try/catch : sur le contrat secure le rappel revert, et ce revert est absorbe
            try payout.withdrawReward() {} catch {}
        }
    }
}

// Le handler : les seules actions que Foundry peut enchainer au hasard
contract PayoutHandler is Test {
    BountyPayout public payout;
    ReentrantHunter public attacker;
    address[] public hunters; // 3 hunters honnetes + l'attaquant (dernier)

    // variables "fantomes" : comptabilite independante du contrat
    uint256 public ghostDeposited;
    uint256 public ghostWithdrawn;

    constructor(BountyPayout _payout) {
        payout = _payout;
        attacker = new ReentrantHunter(_payout);
        for (uint256 i = 0; i < 3; i++) {
            hunters.push(address(uint160(0x1000 + i)));
        }
        hunters.push(address(attacker));
    }

    function deposit(uint256 hunterSeed, uint256 amount) external {
        amount = bound(amount, 1, 10 ether);
        address hunter = hunters[hunterSeed % hunters.length]; // l'attaquant peut recevoir des recompenses

        vm.deal(address(this), amount);
        payout.depositReward{value: amount}(hunter);

        ghostDeposited += amount;
    }

    // Retrait d'un hunter honnete (les 3 premiers)
    function withdraw(uint256 hunterSeed) external {
        address hunter = hunters[hunterSeed % 3];
        uint256 due = payout.rewards(hunter);
        if (due == 0) return;

        vm.prank(hunter);
        payout.withdrawReward();

        ghostWithdrawn += due;
    }

    // Attaque par reentrance
    function attack() external {
        uint256 due = payout.rewards(address(attacker));
        if (due == 0) return;

        try attacker.attack() {
            ghostWithdrawn += due; // retrait legitime : une seule fois son du
        } catch {}
    }

    // Somme de ce que le contrat doit encore a tous les hunters
    function totalOwed() external view returns (uint256 total) {
        for (uint256 i = 0; i < hunters.length; i++) {
            total += payout.rewards(hunters[i]);
        }
    }
}

contract PayoutInvariantTest is Test {
    BountyPayout payout;
    PayoutHandler handler;

    function setUp() public {
        payout = new BountyPayout();
        handler = new PayoutHandler(payout);

        targetContract(address(handler));

        bytes4[] memory selectors = new bytes4[](3);
        selectors[0] = PayoutHandler.deposit.selector;
        selectors[1] = PayoutHandler.withdraw.selector;
        selectors[2] = PayoutHandler.attack.selector;
        targetSelector(FuzzSelector({addr: address(handler), selectors: selectors}));
    }

    // Invariant 1 : le solde du contrat = total depose - total retire
    function invariant_balanceMatchesFlows() public view {
        assertEq(address(payout).balance, handler.ghostDeposited() - handler.ghostWithdrawn());
    }

    // Invariant 2 : le contrat est toujours solvable : solde = somme des recompenses dues
    function invariant_contractIsSolvent() public view {
        assertEq(address(payout).balance, handler.totalOwed());
    }
}

