// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {FiniteFieldCalculator} from "../src/FiniteFieldCalculator.sol";

contract FiniteFieldCalculatorTest is Test {
    FiniteFieldCalculator calc;

    function setUp() public {
        calc = new FiniteFieldCalculator();
    }

    //  add 

    function test_Add_Basic() public view {
        // 5 + 9 = 14, still under 17, no wraparound
        assertEq(calc.add(5, 9), 14);
    }

    function test_Add_Wraps() public view {
        // 15 + 9 = 24 -> 24 mod 17 = 7
        assertEq(calc.add(15, 9), 7);
    }

    function test_Add_InputAboveModulus() public view {
        // 20 is really 3 in F_17 (20 mod 17 = 3), so this should equal add(3, 1)
        assertEq(calc.add(20, 1), calc.add(3, 1));
    }

    //  sub 

    function test_Sub_Basic() public view {
        // 9 - 5 = 4, no wraparound needed
        assertEq(calc.sub(9, 5), 4);
    }

    function test_Sub_Underflow() public view {
        // 5 - 9 = -4 in normal math -> wraps to 17 - 4 = 13
        assertEq(calc.sub(5, 9), 13);
    }

    function test_Sub_SelfIsZero() public view {
        assertEq(calc.sub(7, 7), 0);
    }

    //  mul 

    function test_Mul_Basic() public view {
        // 5 * 4 = 20 -> 20 mod 17 = 3
        assertEq(calc.mul(5, 4), 3);
    }

    function test_Mul_ByZero() public view {
        assertEq(calc.mul(11, 0), 0);
    }

    //  pow 

    function test_Pow_Basic() public view {
        // 3^5 = 243 -> 243 mod 17 = 5 (traced by hand earlier)
        assertEq(calc.pow(3, 5), 5);
    }

    function test_Pow_ExpZero() public view {
        // anything^0 = 1
        assertEq(calc.pow(9, 0), 1);
    }

    function test_Pow_ExpOne() public view {
        assertEq(calc.pow(9, 1), 9 % 17);
    }

    //  inv 

    function test_Inv_KnownPair() public view {
        // 3 * 6 = 18 = 1 mod 17, so inv(3) should be 6
        assertEq(calc.inv(3), 6);
    }

    function test_Inv_RoundTrip() public view {
        // a * inv(a) should always equal 1 (mod 17), for any nonzero a
        uint256 a = 11;
        assertEq(calc.mul(a, calc.inv(a)), 1);
    }

    function test_Inv_ZeroReverts() public {
        vm.expectRevert("no inverse for 0");
        calc.inv(0);
    }

    //  div 

    function test_Div_Basic() public view {
        // a / b should satisfy: div(a, b) * b = a  (mod 17)
        uint256 a = 10;
        uint256 b = 6;
        uint256 result = calc.div(a, b);
        assertEq(calc.mul(result, b), a % 17);
    }

    function test_Div_ByOneIsIdentity() public view {
        assertEq(calc.div(8, 1), 8);
    }

    //  fuzz tests

    function testFuzz_AddIsCommutative(uint256 a, uint256 b) public view {
        assertEq(calc.add(a, b), calc.add(b, a));
    }

    function testFuzz_MulInverseRoundTrip(uint256 a) public view {
        vm.assume(a % 17 != 0); // skip the case with no inverse
        assertEq(calc.mul(a, calc.inv(a)), 1);
    }
}