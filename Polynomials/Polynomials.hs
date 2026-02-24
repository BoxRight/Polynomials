-- Adapted from Sedgewick & Wayne,
-- http://introcs.cs.princeton.edu/java/92symbolic/Polynomial.java.html

-------------------------------------------------------------------------
--  Compilation:  ghc Polynomials.hs
--  Execution:    ./Polynomials
--
--  Polynomials of one variable ("x") with integer coefficients.
--  The result of executing this program should be:
--
--  % ./Polynomials
--  zero(x)     = 0
--  p(x)        = 4x^3 + 3x^2 + 2x + 1
--  q(x)        = 3x^2 + 5
--  p(x) + q(x) = 4x^3 + 6x^2 + 2x + 6
--  p(x) * q(x) = 12x^5 + 9x^4 + 26x^3 + 18x^2 + 10x + 5
--  p(q(x))     = 108x^6 + 567x^4 + 996x^2 + 586
--  0 - p(x)    = -4x^3 - 3x^2 - 2x - 1
--  p(3)        = 142
--  p'(x)       = 12x^2 + 6x + 2
--  p''(x)      = 24x + 6
--
-------------------------------------------------------------------------

module Main where

import Polynomial

main :: IO ()
main = do
    let zero = polynomial 0 0

    -- Test polynomials are created term by term (each term is itself a
    -- polynomial), because the constructor function for the Polynomial
    -- type doesn't permit otherwise, and then the terms are added up
    -- using the "plus" function to finish building up the test polynomials:
    let p1 = polynomial 4 3
        p2 = polynomial 3 2
        p3 = polynomial 1 0
        p4 = polynomial 2 1
        p  = p1 `plus` p2 `plus` p3 `plus` p4   -- 4x^3 + 3x^2 + 2x + 1

    let q1 = polynomial 3 2
        q2 = polynomial 5 0
        q  = q1 `plus` q2   -- 3x^2 + 5

    let r = p `plus` q
        s = p `times` q
        t = p `compose` q

    putStrLn $ "zero(x)     = " ++ show zero
    putStrLn $ "p(x)        = " ++ show p
    putStrLn $ "q(x)        = " ++ show q
    putStrLn $ "p(x) + q(x) = " ++ show r
    putStrLn $ "p(x) * q(x) = " ++ show s
    putStrLn $ "p(q(x))     = " ++ show t
    putStrLn $ "0 - p(x)    = " ++ show (zero `minus` p)
    putStrLn $ "p(3)        = " ++ show (evaluate p 3)
    putStrLn $ "p'(x)       = " ++ show (differentiate p)
    putStrLn $ "p''(x)      = " ++ show (differentiate (differentiate p))

