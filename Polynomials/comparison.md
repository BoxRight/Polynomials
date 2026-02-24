# Java vs Haskell Polynomial Implementation Comparison

## Execution Time Comparison

| Metric | Java | Haskell | Winner |
|--------|------|---------|--------|
| **Single execution** | ~26ms | ~3ms | **Haskell** |
| **100 executions** | 2.815s (28.15ms avg) | 0.348s (3.48ms avg) | **Haskell** |
| **Compilation time** | 0.474s | 0.483s | Tie |

> **Note**: Java's slower execution time is dominated by JVM startup overhead. For long-running applications or repeated computations within a single JVM instance, Java would likely perform comparably or better due to JIT optimization and O(1) array access.

The Haskell compiled binary starts nearly instantly (~3ms), while Java requires JVM initialization (~26ms). This is a **startup cost**, not algorithmic performance.

---

## Line Count Summary

| Metric | Java | Haskell |
|--------|------|---------|
| **Main class/module** | 160 lines | 145 lines |
| **Main program** | 60 lines | 62 lines |
| **Total** | **220 lines** | **207 lines** |
| **Non-blank/non-comment** | ~120 lines | ~100 lines |

---

## Evaluation Criteria Comparison

### 1. Expressivity

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Medium | High |

**Java**: Imperative loops require explicit index management. Operations like `plus` need manual iteration:

```java
for(i=0;i<=a.deg;i=i+1)
    c.coef[i]=c.coef[i]+a.coef[i];
```

**Haskell**: List comprehensions match mathematical notation directly:

```haskell
resultCoef = [getCoef i (coef a) + getCoef i (coef b) | i <- [0..maxDeg]]
```

The Haskell version reads closer to the mathematical definition: "for each i from 0 to maxDeg, sum the coefficients."

---

### 2. Well-Definedness

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | High | Very High |

**Java**: JLS provides complete specification, but allows null references and mutable state that can lead to undefined behavior at runtime.

**Haskell**: Haskell 2010 Report provides formal semantics. Referential transparency means any expression can be replaced by its value. No null pointers, no implicit state changes.

---

### 3. Data Types and Data Structures

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Medium | High |

**Java**: Uses primitive `int[]` array - allows direct mutation, potential for index-out-of-bounds errors:

```java
private int[] coef;
c.coef[i+j] = c.coef[i+j] + a.coef[i]*b.coef[j];  // Could throw ArrayIndexOutOfBoundsException
```

**Haskell**: Uses immutable `[Int]` list with safe accessor:

```haskell
getCoef :: Int -> [Int] -> Int
getCoef i cs
    | i < length cs = cs !! i
    | otherwise     = 0  -- Safe default
```

The Haskell version cannot have index errors - invalid indices return 0.

---

### 4. Modularity

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | High | Very High |

**Java**: Uses `private` fields with `public` methods. Encapsulation via access modifiers:

```java
private int[] coef;
private int deg;
public Polynomial plus(Polynomial b) { ... }
```

**Haskell**: Explicit export list controls visibility at module level:

```haskell
module Polynomial
    ( Polynomial      -- Type exported, but NOT constructor
    , polynomial      -- Smart constructor only
    , plus, minus...  -- Only these functions visible
    ) where
```

Haskell's approach is more explicit - the `Poly` constructor is hidden, forcing use of `polynomial`.

---

### 5. Input and Output Facilities

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | High | Medium |

**Java**: Rich I/O libraries, JDBC, streams. I/O is straightforward:

```java
System.out.println("p(x) = " + p);
```

**Haskell**: I/O requires the `IO` monad, separating pure from impure code:

```haskell
main :: IO ()
main = do
    putStrLn $ "p(x) = " ++ show p
```

Java is more convenient for I/O-heavy applications; Haskell enforces purity but adds ceremony.

---

### 6. Portability and Standardization

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Very High | High |

**Java**: "Write once, run anywhere" - JVM provides consistent behavior across platforms. Massive ecosystem.

**Haskell**: Haskell 2010 standard exists, but GHC extensions are common. Less portable between compilers (GHC dominates).

---

### 7. Efficiency and Performance

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | High | Medium |

**Java**: Predictable performance, direct array access O(1), JIT optimization:

```java
c.coef[i] = c.coef[i] + a.coef[i];  // Direct memory access
```

**Haskell**: Lazy evaluation can cause space leaks; list access is O(n):

```haskell
cs !! i  -- O(i) access time
```

**Measured Results** (see Execution Time section above):
- Haskell binary executes ~8x faster for this test case (~3ms vs ~26ms)
- However, this is due to JVM startup overhead, not algorithmic efficiency
- For larger polynomials or repeated operations, Java's O(1) array access would outperform Haskell's O(n) list access
- Compilation times are nearly identical (~0.48s)

---

### 8. Pedagogy and Learnability

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | High | Low-Medium |

**Java**: Familiar imperative style, explicit control flow, widely taught:

```java
for(i=deg;i>=0;i=i-1)
    p=coef[i]+x*p;
```

**Haskell**: Requires understanding recursion, pattern matching, type classes:

```haskell
go i acc
    | i < 0     = acc
    | otherwise = go (i - 1) (getCoef i (coef p) + x * acc)
```

Java is more accessible to beginners; Haskell requires paradigm shift.

---

### 9. Generality

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Very High | High |

**Java**: General-purpose, used in web, mobile, enterprise, embedded systems.

**Haskell**: Strong in compilers, DSLs, financial systems, but less common in mobile/embedded.

---

### 10. Modeling Ability

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Medium | Very High |

**Java**: Can represent invalid states - nothing prevents:

```java
Polynomial p = new Polynomial(5, 3);
p.coef[0] = 999;  // If coef were public, could corrupt invariants
p.deg = -1;       // Invalid degree
```

**Haskell**: Immutability + hidden constructor prevents invalid states:

```haskell
-- Cannot create Poly directly from outside module
-- Cannot mutate existing polynomial
-- Degree always consistent with coefficients
```

Haskell makes illegal states unrepresentable by design.

---

### 11. Readability

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Medium-High | High |

**Java**: Verbose but explicit. `toString()` is 30 lines of imperative code with nested conditionals.

**Haskell**: More concise, declarative. Pattern guards improve readability:

```haskell
differentiate p
    | deg p == 0 = polynomial 0 0
    | otherwise  = Poly derivCoef (calcDegree derivCoef)
```

However, Haskell's density can hurt readability for those unfamiliar with the paradigm.

---

### 12. Semantic Clarity

| Aspect | Java | Haskell |
|--------|------|---------|
| **Rating** | Medium | Very High |

**Java**: Mutable state creates hidden dependencies:

```java
c.coef[i] = c.coef[i] + a.coef[i];  // Mutation - order matters
c.deg = c.degree();                  // Must recalculate after mutation
```

**Haskell**: Referential transparency - no hidden state:

```haskell
plus a b = Poly resultCoef (calcDegree resultCoef)  -- Pure function
```

Every Haskell function is a mathematical function - same inputs always produce same outputs.

---

## Summary Table

| Criterion | Java | Haskell | Winner |
|-----------|------|---------|--------|
| Expressivity | Medium | High | **Haskell** |
| Well-Definedness | High | Very High | **Haskell** |
| Data Types | Medium | High | **Haskell** |
| Modularity | High | Very High | **Haskell** |
| I/O Facilities | High | Medium | **Java** |
| Portability | Very High | High | **Java** |
| Efficiency | High | Medium | **Java** |
| Pedagogy | High | Low-Medium | **Java** |
| Generality | Very High | High | **Java** |
| Modeling Ability | Medium | Very High | **Haskell** |
| Readability | Medium-High | High | **Haskell** |
| Semantic Clarity | Medium | Very High | **Haskell** |

**Final Score**: Haskell 7, Java 5

---

## Key Takeaways

1. **Haskell excels** in mathematical/symbolic domains due to expressivity and semantic clarity
2. **Java excels** in practical deployment, performance-critical code, and team accessibility
3. **Line count** is similar (~10% fewer in Haskell), but Haskell packs more meaning per line
4. **Safety**: Haskell prevents entire classes of bugs (null, mutation, index errors) by design
5. **Trade-off**: Haskell's guarantees come at the cost of a steeper learning curve

