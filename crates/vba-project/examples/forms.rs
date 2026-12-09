//! Print a .gms project's forms: caption, size, every control.
fn main() {
    let path = std::env::args().nth(1).expect("file.gms");
    let p = tracedraw_vba_project::read_gms(&std::fs::read(path).unwrap()).unwrap();
    for f in &p.forms {
        println!("FORM {} \"{}\" {}x{} modeless={}", f.name, f.caption, f.width, f.height, f.modeless);
        for c in f.all_controls() {
            println!("  {:?} {} @({:.0},{:.0} {:.0}x{:.0}) cap={:?} val={:?} tip={:?}", c.kind, c.name, c.left, c.top, c.width, c.height, c.caption, c.value, c.tip);
        }
    }
}
