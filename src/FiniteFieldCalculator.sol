// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// My finite field calculator over F_17.
// Basically every operation here happens over modulo 17, so the results are always in the range [0, 16].
// Anything that goes past 16 wraps back around to 0, same idea as modular clocks.
contract FiniteFieldCalculator {
    // The prime modulus I'm working over. Kept small (17) so I can
    // sanity-check every result by hand while I'm still building intuition.
    uint256 public constant P = 17;

    // Addition: (a + b) mod P
    function add(uint256 a, uint256 b) public pure returns (uint256) {
        // Reducing a and b first just in case I pass in something >= 17.
        // Using addmod instead of a plain (a + b) % P because a + b could
        // technically overflow uint256 before the mod even happens -
        // addmod handles the add + reduce in one safe step.
        return addmod(a % P, b % P, P);
    }

    // Subtraction: (a - b) mod P
    function sub(uint256 a, uint256 b) public pure returns (uint256) {
        uint256 br = b % P;
        // This one confused me at first cos uint256 can't go negative,
        // so a - b would just revert if b > a.
        // Fix: instead of subtracting, add the additive inverse of b,
        // which is (P - b). Going back b steps on the clock = going
        // forward (17 - b) steps. Same destination, different direction.
        return addmod(a % P, P - br, P);
    }

    // Multiplication: (a * b) mod P
    function mul(uint256 a, uint256 b) public pure returns (uint256) {
        // This is a safe version of (a * b) % P and won't overflow.
        return mulmod(a % P, b % P, P);
    }

    // Exponentiation: base^exp mod P
    function pow(uint256 base, uint256 exp) public pure returns (uint256) {
        uint256 result = 1;
        uint256 b = base % P;
        uint256 e = exp;

        // This is square-and-multiply. Not gonna loop exp times and
        // multiplying base over and over - that'd be way too slow or even expensive
        // once exp gets big. Instead I walk through exp bit by bit:
        // square b each round (so b becomes base^2, base^4, base^8...),
        // and whenever the current bit of exp is 1, fold that power into
        // result. Cuts it down to ~log2(exp) multiplications.
        while (e > 0) {
            if (e & 1 == 1) {
                result = mulmod(result, b, P); // this bit is 1, so include this power
            }
            b = mulmod(b, b, P);   // square for next bit
            e >>= 1;                // shift to next bit
        }
        return result;
    }

    // Multiplicative inverse of a, i.e. the number that gets me back to 1
    function inv(uint256 a) public pure returns (uint256) {
        // 0 has no inverse - nothing times 0 gives 1. Below is a guard against that.
        require(a % P != 0, "no inverse for 0");

        // Using Fermat's Little Theorem here instead of extended Euclid.
        // The Theorem states that a^(P-1) = 1 (mod P) for prime P.
        // Divide both sides by a, a^(P-2) = a^-1 (mod P).
        // So I can get the inverse just by calling the pow() function.
        return pow(a, P - 2);
    }

    // Division: a / b, but there's no real division in modular math 
    // I'm redefining it as a * (inverse of b)
    function div(uint256 a, uint256 b) public pure returns (uint256) {
        return mul(a, inv(b));
    }
}