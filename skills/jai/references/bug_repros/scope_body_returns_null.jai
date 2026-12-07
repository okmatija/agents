// Bug repro (Jai beta 0.3.002):
// `#scope_body(...)` returns null for `#this`, procedures, and `Code`.
//
// When fixed, this program should compile and exit 0 (all assertions pass).

#import "Basic";

main :: () {
    code :: #code { unused := 0; };

    this_body :: #scope_body(#this);
    main_body :: #scope_body(main);
    code_body :: #scope_body(code);

    print("#scope_body(#this) == #scope_current: %\n", this_body == #scope_current);
    print("#scope_body(main) != null: %\n",            main_body != null);
    print("#scope_body(code) != null: %\n",            code_body != null);

    assert(this_body == #scope_current);
    assert(main_body != null);
    assert(code_body != null);
}
