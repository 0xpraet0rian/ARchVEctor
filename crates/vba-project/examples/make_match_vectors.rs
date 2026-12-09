//! Builds archvector/res/Match_Vectors.gms from Match_Vectors.bas (the
//! module) and frmMatchVectors.bas (the window's code); the window's
//! controls are laid out here:
//! `cargo run --example make_match_vectors -- archvector/res`.
use tracedraw_vba_project as vp;
use vp::{Control, ControlKind as K};

struct Layout {
    controls: Vec<Control>,
}

impl Layout {
    fn add(&mut self, kind: K, name: &str, l: f32, t: f32, w: f32, h: f32, caption: &str) -> &mut Control {
        let mut c = Control::new(kind, name);
        c.left = l;
        c.top = t;
        c.width = w;
        c.height = h;
        c.caption = caption.into();
        if kind == K::TextBox {
            c.value = caption.into();
            c.caption = String::new();
        }
        self.controls.push(c);
        self.controls.last_mut().unwrap()
    }
    fn label(&mut self, name: &str, l: f32, t: f32, w: f32, text: &str) {
        self.add(K::Label, name, l, t, w, 13.0, text);
    }
    fn button(&mut self, name: &str, l: f32, t: f32, w: f32, text: &str, tip: &str) {
        self.add(K::CommandButton, name, l, t, w, 20.0, text).tip = tip.into();
    }
    fn check(&mut self, name: &str, l: f32, t: f32, w: f32, text: &str) {
        self.add(K::CheckBox, name, l, t, w, 15.0, text);
    }
    fn text(&mut self, name: &str, l: f32, t: f32, w: f32, value: &str) {
        self.add(K::TextBox, name, l, t, w, 16.0, value);
    }
}

fn main() {
    let dir = std::path::PathBuf::from(std::env::args().nth(1).expect("res folder"));
    let module = std::fs::read_to_string(dir.join("Match_Vectors.bas")).expect("Match_Vectors.bas");
    let form_code = std::fs::read_to_string(dir.join("frmMatchVectors.bas")).expect("frmMatchVectors.bas");
    let mut f = Layout { controls: Vec::new() };
    let x = 8.0;

    let mut y = 4.0;
    f.label("lblH1", x, y, 200.0, "Store / recall selection");
    y += 14.0;
    f.button("cmdStore", x, y, 54.0, "Store", "Keep the current selection.");
    f.button("cmdAddToStored", x + 58.0, y, 70.0, "Add to stored", "Add the current selection to the stored one.");
    f.button("cmdRecall", x + 132.0, y, 54.0, "Recall", "Select the stored objects again.");

    y += 28.0;
    f.label("lblH2", x, y, 120.0, "Source vector");
    f.label("lblSourceCount", x + 150.0, y, 30.0, "0");
    y += 14.0;
    f.button("cmdTagSource", x, y, 70.0, "Tag selection", "Make the selected line the source vector.");
    f.button("cmdFindSource", x + 74.0, y, 40.0, "Find", "Select the source vector.");
    f.button("cmdFindOldSource", x + 118.0, y, 40.0, "Old", "Select the vector that was the source before.");
    f.button("cmdClearSource", x + 162.0, y, 40.0, "Clear", "Remove the source tag.");

    y += 28.0;
    f.label("lblH3", x, y, 120.0, "Target vector(s)");
    f.label("lblTargetCount", x + 150.0, y, 30.0, "0");
    y += 14.0;
    f.button("cmdTagTarget", x, y, 70.0, "Tag selection", "Make the selected line the target vector.");
    f.button("cmdFindTarget", x + 74.0, y, 40.0, "Find", "Select the target vector(s).");
    f.button("cmdFindOldTarget", x + 118.0, y, 40.0, "Old", "Select the vector that was the target before.");
    f.button("cmdClearTarget", x + 162.0, y, 40.0, "Clear", "Remove the target tag.");
    y += 22.0;
    f.check("chkMulti", x, y, 200.0, "Allow several target vectors");

    y += 22.0;
    f.label("lblH4", x, y, 200.0, "Quick vectors (the selected line is the source)");
    y += 14.0;
    f.button("cmdQuickHoriz", x, y, 62.0, "Horizontal", "Make a horizontal target vector.");
    f.button("cmdQuickVert", x + 66.0, y, 62.0, "Vertical", "Make a vertical target vector.");
    f.button("cmdQuickDuplicate", x + 132.0, y, 62.0, "Duplicate", "Make a copy of the line as the target vector.");

    y += 28.0;
    f.label("lblH5", x, y, 200.0, "Vector tuner (the selected lines)");
    y += 15.0;
    f.label("lblLen", x, y + 2.0, 40.0, "Length");
    f.text("txtLength", x + 44.0, y, 60.0, "");
    f.label("lblUnits", x + 108.0, y + 2.0, 30.0, "");
    f.label("lblAng", x, y + 22.0, 40.0, "Angle");
    f.text("txtAngle", x + 44.0, y + 20.0, 60.0, "");
    f.label("lblDeg", x + 108.0, y + 22.0, 20.0, "deg");
    f.button("cmdLoadVector", x + 140.0, y - 2.0, 60.0, "Read", "Read the length and angle of the selected line.");
    f.button("cmdApplyVector", x + 140.0, y + 20.0, 60.0, "Apply", "Set the length and/or angle (blank is kept).");
    y += 46.0;
    f.button("cmdCCW", x, y, 40.0, "CCW", "Turn to the next step counterclockwise.");
    f.button("cmdCW", x + 44.0, y, 40.0, "CW", "Turn to the next step clockwise.");
    f.label("lblStep", x + 90.0, y + 3.0, 30.0, "Step");
    f.text("txtStep", x + 120.0, y + 2.0, 40.0, "15");
    f.button("cmdReverse", x + 164.0, y, 36.0, "REV", "Reverse the direction of the line.");
    y += 24.0;
    f.button("cmdMSVL", x, y, 200.0, "Make the length of the source vector", "Give the selected lines the length of the source vector.");

    y += 28.0;
    f.label("lblH6", x, y, 200.0, "Relative (blank is kept)");
    y += 15.0;
    f.label("lblLR", x, y + 2.0, 60.0, "Length %");
    f.text("txtLengthRel", x + 60.0, y, 44.0, "");
    f.label("lblAR", x + 112.0, y + 2.0, 40.0, "Turn by");
    f.text("txtAngleRel", x + 156.0, y, 44.0, "");
    y += 22.0;
    f.button("cmdApplyRel", x, y, 200.0, "Apply", "Scale the length and/or turn the selected lines.");

    y += 28.0;
    f.label("lblH7", x, y, 200.0, "Randomizer (the selected lines)");
    y += 15.0;
    f.label("lblLM", x, y + 2.0, 40.0, "Length");
    f.text("txtLenMin", x + 40.0, y, 40.0, "");
    f.label("lblLM2", x + 82.0, y + 2.0, 10.0, "to");
    f.text("txtLenMax", x + 94.0, y, 40.0, "");
    f.label("lblUnits2", x + 138.0, y + 2.0, 24.0, "");
    f.check("chkLenRel", x + 160.0, y, 44.0, "%");
    y += 20.0;
    f.label("lblAM", x, y + 2.0, 40.0, "Angle");
    f.text("txtAngMin", x + 40.0, y, 40.0, "");
    f.label("lblAM2", x + 82.0, y + 2.0, 10.0, "to");
    f.text("txtAngMax", x + 94.0, y, 40.0, "");
    f.label("lblDeg2", x + 138.0, y + 2.0, 24.0, "deg");
    f.check("chkAngRel", x + 160.0, y, 44.0, "rel.");
    y += 22.0;
    f.button("cmdRandLength", x, y, 62.0, "Length", "Random lengths between min and max.");
    f.button("cmdRandAngle", x + 66.0, y, 62.0, "Angle", "Random angles between min and max.");
    f.button("cmdRandBoth", x + 132.0, y, 62.0, "Both", "Random lengths and angles.");

    y += 28.0;
    f.label("lblH8", x, y, 200.0, "Move / rotate / scale the selection");
    y += 15.0;
    f.check("chkDelSource", x, y, 200.0, "Delete source vector");
    y += 15.0;
    f.check("chkDelTarget", x, y, 200.0, "Delete target vector");
    y += 15.0;
    f.check("chkRotOnly", x, y, 200.0, "Rotation only");
    y += 15.0;
    f.check("chkDuplicate", x, y, 200.0, "Duplicate selection (once per target)");
    y += 20.0;
    f.button("cmdMatch", x, y, 120.0, "Match Vectors", "Move/rotate/scale the selection from the source vector to the target.");
    f.button("cmdClose", x + 130.0, y, 70.0, "Close", "");
    // Spare labels the code writes the unit into.
    f.label("lblUnits3", x + 4000.0, 0.0, 10.0, "");
    f.label("lblUnits4", x + 4000.0, 0.0, 10.0, "");
    y += 30.0;

    let form = vp::Form {
        name: "frmMatchVectors".into(),
        caption: "Match Vectors".into(),
        width: 220.0,
        height: y,
        enabled: true,
        modeless: true,
        controls: f.controls,
        ..Default::default()
    };
    let std_module = |name: &str, source: String| vp::Module {
        name: name.into(),
        kind: vp::ModuleKind::Standard,
        source,
        has_source: true,
        read_only: false,
        private: false,
    };
    let project = vp::Project {
        name: "Match_Vectors".into(),
        modules: vec![
            std_module("MatchVectors", module),
            vp::Module {
                name: "frmMatchVectors".into(),
                kind: vp::ModuleKind::Form,
                source: form_code,
                has_source: true,
                read_only: false,
                private: false,
            },
        ],
        forms: vec![form],
        code_page: 1252,
        ..Default::default()
    };
    let bytes = vp::write_gms(&project).expect("write");
    std::fs::write(dir.join("Match_Vectors.gms"), bytes).expect("write file");
}
