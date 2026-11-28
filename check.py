"""Check the fixed-target one-omission theorem. Standard library only."""
from collections import defaultdict
from itertools import product


def require(ok, message):
    if not ok:
        raise AssertionError(message)


def witness(n):
    if n == 2:
        return "bb"
    p = "b" + "a" * (n-1) + "b"
    c = "ab" + "a" * (n-2) + "b"
    t = "ab" + "a" * (n-1) + "b"
    return p + c * (n-3) + t


def direct(n, word, fixed=True):
    """Literal replay. Different fault patterns may have different endpoints if fixed=False."""
    for skip in range(-1, len(word)):
        endpoints = set()
        for start in range(n):
            x = start
            for j, command in enumerate(word):
                if j != skip:
                    if command == "a":
                        x = (x+1) % n
                    elif x == n-1:
                        x = 0
            endpoints.add(x)
        if len(endpoints) != 1 or (fixed and endpoints != {0}):
            return False
    return True


def census(n, depth):
    """Counts of all literal words by length, grouping equal image pairs."""
    full = (1 << n) - 1
    top = 1 << (n-1)
    a = [((s << 1) & full) | (s >> (n-1)) for s in range(full+1)]
    b = [(s & (top-1)) | int(bool(s & top)) for s in range(full+1)]
    layer = {(full, full): 1}
    counts = []
    for k in range(depth+1):
        counts.append(layer.get((1, 1), 0))
        require(sum(layer.values()) == 2**k, f"word count lost at n={n}, k={k}")
        if k < depth:
            nxt = defaultdict(int)
            for (u, v), weight in layer.items():
                for f in (a, b):
                    nxt[f[u], f[v] | u] += weight
            layer = nxt
    return counts


def main():
    for n in range(3, 10):
        w = witness(n)
        require(len(w) == n*n and direct(n, w), f"witness n={n}")
        counts = census(n, n*n+1)
        require(not any(counts[:n*n]), f"shorter word at {n}")
        require(counts[-2:] == [1, n*n-3*n+5], f"terminal counts at {n}")
        print(f"n={n}: length={n*n}, count=1; next-length count={counts[-1]}")
    n = 3
    counts = census(n, 10)
    for k in range(11):
        literal = sum(direct(n, "".join(word)) for word in product("ab", repeat=k))
        require(literal == counts[k], f"brute force disagrees at {k}")
    require(census(2, 2) == [0, 0, 1] and direct(2, "bb"), "two-state case")
    require(direct(3, "baabbaab", False) and not direct(3, "baabbaab"), "endpoint distinction")
    print("Literal enumeration through length 10 agrees at n=3. Boundary and endpoint controls passed.")


if __name__ == "__main__":
    main()
