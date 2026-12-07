// Bug repro (Jai beta 0.3.002):
// Calling a macro with `defer,scope(caller)` directly inside a `for_expansion` body
// compiles without error in 0.3.002, but the deferred statement never runs at runtime.
// Wrapping the call in an extra `{ ... }` block makes it fire as expected.
//
// When fixed, this program should compile and exit 0 (all assertions pass).

#import "Basic";

Range :: struct { n: int; }

for_expansion :: (r: Range, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    for i: 0..r.n-1 {
        it := i;
        it_index := i;
        #scope_bind(iterators)(it, it_index);
        #insert,scope(body_scope) body;
    }
}

Scoped_Defer :: (caller := #scope_caller) #expand {
    defer,scope(caller) caller.ran += 1;
}

main :: () {
    ran := 0;
    for Range.{2} {
        {
            Scoped_Defer(); // Workaround: extra block makes defer fire
        }
    }
    print("braced: ran = % (expected 2)\n", ran);
    assert(ran == 2);

    ran = 0;
    for Range.{2} {
        Scoped_Defer(); // BUG in 0.3.002: compiles, but defer never executes (ran == 0)
    }
    print("direct: ran = % (expected 2)\n", ran);
    assert(ran == 2);
}
