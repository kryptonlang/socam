// tests/dropdown_test.k — headless Socam dropdown core test: keyboard
// behavior (arrows wrap, typeahead, Enter/Space commit, Esc cancel, Tab
// commit, non-editable), pointer selection, and popup layout
// (flip/clamp) — the shared model every platform backend renders.
//   KRYPTON_ROOT=<krypton> kcc tests/dropdown_test.k -o /tmp/ddt && /tmp/ddt
import "src/socam/kdropdown.k"

func check(name, expected, actual) {
    if expected != actual {
        print("[FAIL] " + name + " expected=" + expected + " actual=" + actual)
        exit("1")
    }
    print("[PASS] " + name)
}

just run {
    let m = kdropdownNew("Apple,Banana,Cherry,Date", 1)
    check("count", 4, kdropdownCount(m))
    check("initial value", "Banana", kdropdownValue(m))
    check("closed initially", 0, kdropdownIsOpen(m))

    // Closed: unrelated keys do nothing; Down opens at selected.
    m = kdropdownKey(m, "x")
    check("closed ignores letter", 0, kdropdownIsOpen(m))
    m = kdropdownKey(m, "down")
    check("down opens", 1, kdropdownIsOpen(m))
    check("highlight starts at selected", 1, getField(m, "highlight"))

    // Arrows move + wrap.
    m = kdropdownKey(m, "down")
    check("down moves", 2, getField(m, "highlight"))
    m = kdropdownKey(m, "up")
    m = kdropdownKey(m, "up")
    m = kdropdownKey(m, "up")
    check("up wraps to last", 3, getField(m, "highlight"))
    m = kdropdownKey(m, "home")
    check("home", 0, getField(m, "highlight"))
    m = kdropdownKey(m, "end")
    check("end", 3, getField(m, "highlight"))
    m = kdropdownKey(m, "home")
    m = kdropdownKey(m, "pagedown")
    check("pagedown wraps", 2, getField(m, "highlight"))

    // Typeahead: 'a' jumps to Apple (wraps), stays non-editable.
    m = kdropdownKey(m, "a")
    check("typeahead a", 0, getField(m, "highlight"))
    check("typeahead does not edit value", "Banana", kdropdownValue(m))
    m = kdropdownKey(m, "C")
    check("typeahead C case-insensitive", 2, getField(m, "highlight"))

    // Esc cancels: selection unchanged.
    m = kdropdownKey(m, "escape")
    check("esc closes", 0, kdropdownIsOpen(m))
    check("esc keeps selection", "Banana", kdropdownValue(m))

    // Enter commits highlight.
    m = kdropdownKey(m, "return")
    m = kdropdownKey(m, "down")
    m = kdropdownKey(m, "return")
    check("enter commits", "Cherry", kdropdownValue(m))
    check("enter closes", 0, kdropdownIsOpen(m))

    // Tab commits too.
    m = kdropdownKey(m, "space")
    m = kdropdownKey(m, "down")
    m = kdropdownKey(m, "tab")
    check("tab commits", "Date", kdropdownValue(m))

    // Pointer: click control opens, click row 1 (Banana) commits.
    m = kdropdownPointer(m, 5, 5, 1)
    check("click opens", 1, kdropdownIsOpen(m))
    m = kdropdownPointer(m, 5, KD_PAD + KD_ITEM_H * 1 + 2, 0)
    check("pointer selects row", "Banana", kdropdownValue(m))
    check("pointer closes", 0, kdropdownIsOpen(m))

    // Outside click cancels.
    m = kdropdownPointer(m, 5, 5, 1)
    m = kdropdownPointer(m, 5, 0 - 1, 0)
    check("outside click cancels", "Banana", kdropdownValue(m))

    // Layout: below anchor when it fits; flipped above near bottom.
    let below = kdropdownPopupRect(m, 10, 100, 120, 28, 800, 600)
    check("rect below", "10,128,120,120,0", below)
    let flipped = kdropdownPopupRect(m, 10, 560, 120, 28, 800, 600)
    check("rect flipped", "10,436,120,120,1", flipped)
    let clamped = kdropdownPopupRect(m, 750, 100, 120, 28, 800, 600)
    check("rect clamped x", "676,128,120,120,0", clamped)

    print("dropdown-test-ok")
}
