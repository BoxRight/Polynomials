-- Adapted from Sedgewick & Wayne,
-- http://introcs.cs.princeton.edu/java/92symbolic/Polynomial.java.html

-- This module represents a generic description of any polynomial of one
-- variable with integer coefficients, and provides functions that allow the
-- symbolic manipulation of said polynomial, or evaluating it given a value
-- for its variable.

module Polynomial
    ( Polynomial
    , polynomial    -- Constructor: creates a term a * x^b
    , degree        -- Returns the degree of the polynomial
    , plus          -- Sum of two polynomials
    , minus         -- Difference of two polynomials
    , times         -- Product of two polynomials
    , compose       -- Composition of two polynomials
    , evaluate      -- Evaluate polynomial at a given value
    , differentiate -- Derivative of the polynomial
    ) where

import Data.List (intercalate)

-- The coefficients are stored in a list where index 0 is the constant term,
-- index 1 is the coefficient of x, index 2 is the coefficient of x^2, etc.
-- This leaves the possibility for several of the values to be "empty" (0 values)
-- if the polynomial doesn't contain a term with a power of x that corresponds
-- to the index.
data Polynomial = Poly
    { coef :: [Int]  -- Coefficients
    , deg  :: Int    -- Degree of polynomial (0 for the zero polynomial)
    } deriving (Eq)

-- Constructs a new polynomial term of the form a * x^b
polynomial :: Int -> Int -> Polynomial
polynomial a b = Poly coefficients (calcDegree coefficients)
  where
    coefficients = replicate b 0 ++ [a]

-- Returns the degree of this polynomial (0 for the zero polynomial)
degree :: Polynomial -> Int
degree = deg

-- Helper function to calculate the degree from coefficients
calcDegree :: [Int] -> Int
calcDegree coeffs = go 0 0 coeffs
  where
    go d _ [] = d
    go d i (c:cs)
        | c /= 0    = go i (i + 1) cs
        | otherwise = go d (i + 1) cs

-- Helper to ensure coefficient list has at least n+1 elements
padCoef :: Int -> [Int] -> [Int]
padCoef n cs
    | length cs > n = cs
    | otherwise     = cs ++ replicate (n + 1 - length cs) 0

-- Helper to get coefficient at index safely
getCoef :: Int -> [Int] -> Int
getCoef i cs
    | i < length cs = cs !! i
    | otherwise     = 0

-- Returns the sum of two polynomials (this plus argument), c = a + b
plus :: Polynomial -> Polynomial -> Polynomial
plus a b = Poly resultCoef (calcDegree resultCoef)
  where
    maxDeg = max (deg a) (deg b)
    resultCoef = [getCoef i (coef a) + getCoef i (coef b) | i <- [0..maxDeg]]

-- Returns the difference of two polynomials (this minus argument), c = a - b
minus :: Polynomial -> Polynomial -> Polynomial
minus a b = Poly resultCoef (calcDegree resultCoef)
  where
    maxDeg = max (deg a) (deg b)
    resultCoef = [getCoef i (coef a) - getCoef i (coef b) | i <- [0..maxDeg]]

-- Returns the product of two polynomials (this times argument), c = a * b
times :: Polynomial -> Polynomial -> Polynomial
times a b = Poly resultCoef (calcDegree resultCoef)
  where
    resultDeg = deg a + deg b
    resultCoef = [sum [getCoef i (coef a) * getCoef (j - i) (coef b) 
                      | i <- [0..j], i <= deg a, (j - i) <= deg b]
                 | j <- [0..resultDeg]]

-- Returns the composition of two polynomials (this "of" argument),
-- c = a(b(x)), computed using Horner's method
compose :: Polynomial -> Polynomial -> Polynomial
compose a b = go (deg a) (polynomial 0 0)
  where
    go i c
        | i < 0     = c
        | otherwise = 
            let term = polynomial (getCoef i (coef a)) 0
            in go (i - 1) (term `plus` (b `times` c))

-- Returns the result of evaluating this polynomial at the value of the
-- argument, obtained using Horner's method
evaluate :: Polynomial -> Int -> Int
evaluate p x = go (deg p) 0
  where
    go i acc
        | i < 0     = acc
        | otherwise = go (i - 1) (getCoef i (coef p) + x * acc)

-- Returns the derivative of this polynomial
differentiate :: Polynomial -> Polynomial
differentiate p
    | deg p == 0 = polynomial 0 0
    | otherwise  = Poly derivCoef (calcDegree derivCoef)
  where
    derivCoef = [(i + 1) * getCoef (i + 1) (coef p) | i <- [0..deg p - 1]]

-- Return the String representation of this polynomial
instance Show Polynomial where
    show p
        | deg p == 0 = show (getCoef 0 (coef p))
        | deg p == 1 = 
            let c1 = getCoef 1 (coef p)
                c0 = getCoef 0 (coef p)
                xTerm = show c1 ++ "x "
                constTerm
                    | c0 > 0    = "+ " ++ show c0
                    | c0 < 0    = "- " ++ show (-c0)
                    | otherwise = ""
            in xTerm ++ constTerm
        | otherwise = 
            let leadTerm = show (getCoef (deg p) (coef p)) ++ "x^" ++ show (deg p)
                restTerms = concatMap formatTerm [deg p - 1, deg p - 2 .. 0]
            in leadTerm ++ restTerms
      where
        formatTerm i =
            let c = getCoef i (coef p)
                sign
                    | c > 0     = " + " ++ show c
                    | c < 0     = " - " ++ show (-c)
                    | otherwise = ""
                power
                    | c /= 0 && i == 1 = "x"
                    | c /= 0 && i > 1  = "x^" ++ show i
                    | otherwise        = ""
            in sign ++ power

