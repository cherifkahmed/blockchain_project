| Contrat | Detecteur | Impact | Confiance | Description |
|---|---|---|---|---|
| secure_BountyBatchPayout | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountyBatchPayout | low-level-calls | Informational | High | Low level call in BountyBatchPayout.withdrawReward() (src/secure/BountyBatchPayout.sol#13- |
| secure_BountyClaim | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountyClaim | low-level-calls | Informational | High | Low level call in BountyClaim.reveal(bytes32,bytes32) (src/secure/BountyClaim.sol#22-35): |
| secure_BountyManager | reentrancy-events | Low | Medium | Reentrancy in BountyManager.withdrawUnusedPool(uint256) (src/secure/BountyManager.sol#104- |
| secure_BountyManager | reentrancy-events | Low | Medium | Reentrancy in BountyManager.withdrawReward() (src/secure/BountyManager.sol#191-201): |
| secure_BountyManager | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountyManager | low-level-calls | Informational | High | Low level call in BountyManager.withdrawUnusedPool(uint256) (src/secure/BountyManager.sol# |
| secure_BountyManager | low-level-calls | Informational | High | Low level call in BountyManager.withdrawReward() (src/secure/BountyManager.sol#191-201): |
| secure_BountyPayout | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountyPayout | low-level-calls | Informational | High | Low level call in BountyPayout.withdrawReward() (src/secure/BountyPayout.sol#13-21): |
| secure_BountyRegistry | locked-ether | Medium | High | Contract locking ether found: |
| secure_BountyRegistry | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountySubmissions | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountySubmissions | immutable-states | Optimization | High | BountySubmissions.admin (src/secure/BountySubmissions.sol#11) should be immutable |
| secure_BountyVoucherPayout | missing-zero-check | Low | Medium | BountyVoucherPayout.claim(address,uint256,uint256,uint256,uint8,bytes32,bytes32).hunter (s |
| secure_BountyVoucherPayout | missing-zero-check | Low | Medium | BountyVoucherPayout.constructor(address)._signer (src/secure/BountyVoucherPayout.sol#13) l |
| secure_BountyVoucherPayout | timestamp | Low | Medium | BountyVoucherPayout.claim(address,uint256,uint256,uint256,uint8,bytes32,bytes32) (src/secu |
| secure_BountyVoucherPayout | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| secure_BountyVoucherPayout | low-level-calls | Informational | High | Low level call in BountyVoucherPayout.claim(address,uint256,uint256,uint256,uint8,bytes32, |
| vulnerable_BountyBatchPayout | reentrancy-eth | High | Medium | Reentrancy in BountyBatchPayout.payAll() (src/vulnerable/BountyBatchPayout.sol#18-27): |
| vulnerable_BountyBatchPayout | calls-loop | Low | Medium | BountyBatchPayout.payAll() (src/vulnerable/BountyBatchPayout.sol#18-27) has external calls |
| vulnerable_BountyBatchPayout | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| vulnerable_BountyBatchPayout | low-level-calls | Informational | High | Low level call in BountyBatchPayout.payAll() (src/vulnerable/BountyBatchPayout.sol#18-27): |
| vulnerable_BountyBatchPayout | cache-array-length | Optimization | High | Loop condition i < hunters.length (src/vulnerable/BountyBatchPayout.sol#19) should use cac |
| vulnerable_BountyClaim | arbitrary-send-eth | High | Medium | BountyClaim.claim(bytes32) (src/vulnerable/BountyClaim.sol#14-20) sends eth to arbitrary u |
| vulnerable_BountyClaim | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| vulnerable_BountyClaim | low-level-calls | Informational | High | Low level call in BountyClaim.claim(bytes32) (src/vulnerable/BountyClaim.sol#14-20): |
| vulnerable_BountyPayout | reentrancy-eth | High | Medium | Reentrancy in BountyPayout.withdrawReward() (src/vulnerable/BountyPayout.sol#15-23): |
| vulnerable_BountyPayout | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| vulnerable_BountyPayout | low-level-calls | Informational | High | Low level call in BountyPayout.withdrawReward() (src/vulnerable/BountyPayout.sol#15-23): |
| vulnerable_BountyRegistry | locked-ether | Medium | High | Contract locking ether found: |
| vulnerable_BountyRegistry | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| vulnerable_BountySubmissions | tx-origin | Medium | Medium | BountySubmissions.approveReport(uint256) (src/vulnerable/BountySubmissions.sol#26-29) uses |
| vulnerable_BountySubmissions | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| vulnerable_BountySubmissions | immutable-states | Optimization | High | BountySubmissions.admin (src/vulnerable/BountySubmissions.sol#11) should be immutable |
| vulnerable_BountyVoucherPayout | missing-zero-check | Low | Medium | BountyVoucherPayout.claim(address,uint256,uint8,bytes32,bytes32).hunter (src/vulnerable/Bo |
| vulnerable_BountyVoucherPayout | missing-zero-check | Low | Medium | BountyVoucherPayout.constructor(address)._signer (src/vulnerable/BountyVoucherPayout.sol#7 |
| vulnerable_BountyVoucherPayout | solc-version | Informational | High | Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/e |
| vulnerable_BountyVoucherPayout | low-level-calls | Informational | High | Low level call in BountyVoucherPayout.claim(address,uint256,uint8,bytes32,bytes32) (src/vu |
