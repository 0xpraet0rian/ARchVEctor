//! Write a one-module `.gms` from a `.bas` file:
//! `cargo run --example make_gms -- Name file.bas out.gms`.
fn main() {
    let args: Vec<String> = std::env::args().collect();
    let (name, bas, out) = (&args[1], &args[2], &args[3]);
    let source = std::fs::read_to_string(bas).expect("read .bas");
    let module_name = source
        .lines()
        .find_map(|l| l.strip_prefix("Attribute VB_Name = \"").map(|r| r.trim_end_matches('"').to_string()))
        .unwrap_or_else(|| "Module1".into());
    let project = tracedraw_vba_project::Project {
        name: name.clone(),
        modules: vec![tracedraw_vba_project::Module {
            name: module_name,
            kind: tracedraw_vba_project::ModuleKind::Standard,
            source,
            has_source: true,
            read_only: false,
            private: false,
        }],
        code_page: 1252,
        ..Default::default()
    };
    std::fs::write(out, tracedraw_vba_project::write_gms(&project).expect("write")).expect("write file");
}
