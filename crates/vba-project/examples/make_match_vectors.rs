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
        if kind == K::TextBox || kind == K::ComboBox {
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

    let w = 236.0;
    let mut y = 2.0;
    let bold = |c: &mut Control| {
        c.font = Some(vp::Font { name: "Tahoma".into(), size: 8.0, bold: true, ..Default::default() });
    };
    // One group frame; the controls go inside it, measured from under its caption.
    let frame = |f: &mut Layout, name: &str, cap: &str, t: f32, h: f32, kids: Vec<Control>| {
        let mut c = f.add(K::Frame, name, 2.0, t, w - 8.0, h, cap).clone();
        bold(&mut c);
        c.children = kids;
        f.controls.pop();
        f.controls.push(c);
    };
    let mk = |kind: K, name: &str, l: f32, t: f32, wd: f32, h: f32, cap: &str, tip: &str| {
        let mut c = Control::new(kind, name);
        c.left = l;
        c.top = t;
        c.width = wd;
        c.height = h;
        if kind == K::TextBox || kind == K::ComboBox {
            c.value = cap.into();
        } else {
            c.caption = cap.into();
        }
        c.tip = tip.into();
        c
    };
    let btn = |name: &str, l: f32, t: f32, wd: f32, cap: &str, tip: &str| mk(K::CommandButton, name, l, t, wd, 20.0, cap, tip);

    // Store / recall.
    frame(&mut f, "fraStore", "Store/Recall Selection", y, 40.0, vec![
        btn("cmdRecall", 4.0, 2.0, 66.0, "Recall", "Select the stored objects again."),
        btn("cmdStore", 74.0, 2.0, 66.0, "Store", "Keep the current selection."),
        btn("cmdAddToStored", 144.0, 2.0, 76.0, "Add to Stored", "Add the current selection to the stored one."),
    ]);
    y += 44.0;
    for (pre, cap, h, tag) in [("Source", "Source Vector", 40.0, "source"), ("Target", "Target Vector(s)", 58.0, "target")] {
        let mut kids = vec![
            btn(&format!("cmdTag{pre}"), 4.0, 2.0, 74.0, "Tag Selection", &format!("Make the selected line the {tag} vector.")),
            {
                let mut c = mk(K::TextBox, &format!("txt{pre}Count"), 84.0, 3.0, 26.0, 16.0, "0", "");
                c.locked = true;
                c
            },
            btn(&format!("cmdFind{pre}"), 116.0, 2.0, 50.0, "Find", &format!("Select the {tag} vector(s).")),
            btn(&format!("cmdFindOld{pre}"), 170.0, 2.0, 50.0, "Find Old", &format!("Select the vector that was the {tag} before.")),
        ];
        if pre == "Target" {
            kids.push(mk(K::CheckBox, "chkMulti", 4.0, 26.0, 216.0, 15.0, "Allow Tagging of Multiple Target Vectors", ""));
        }
        frame(&mut f, &format!("fra{pre}"), cap, y, h, kids);
        y += h + 4.0;
    }
    frame(&mut f, "fraQuick", "Quick Vectors", y, 40.0, vec![
        btn("cmdQuickHoriz", 4.0, 2.0, 68.0, "Horizontal", "Make a horizontal target vector."),
        btn("cmdQuickVert", 76.0, 2.0, 68.0, "Vertical", "Make a vertical target vector."),
        btn("cmdQuickDuplicate", 148.0, 2.0, 72.0, "Duplicate", "Make a copy of the line as the target vector."),
    ]);
    y += 44.0;

    // The tabs and their panels, in one frame.
    let mut tabs = Vec::new();
    for (n, cap, tip) in [("cmdTabTuner", "Vector Tuner", "Set the length and angle of the selected lines."), ("cmdTabRel", "VT Relative", "Scale or turn the selected lines."), ("cmdTabRand", "Randomizer", "Random lengths and angles.")] {
        let mut c = btn(n, 0.0, 0.0, 0.0, cap, tip);
        bold(&mut c);
        tabs.push(c);
    }
    tabs[0].left = 4.0; tabs[0].width = 68.0;
    tabs[1].left = 76.0; tabs[1].width = 68.0;
    tabs[2].left = 148.0; tabs[2].width = 72.0;
    let ty = 26.0;
    let mut panel = vec![
        // Tuner.
        btn("cmdCCW", 4.0, ty, 40.0, "CCW", "Turn to the next multiple of 15 degrees counterclockwise."),
        btn("cmdCW", 4.0, ty + 22.0, 40.0, "CW", "Turn to the next multiple of 15 degrees clockwise."),
        btn("cmdReverse", 4.0, ty + 44.0, 40.0, "REV", "Reverse the direction of the line."),
        btn("cmdMSVL", 4.0, ty + 66.0, 40.0, "MSVL", "Give the selected lines the length of the source vector."),
        mk(K::Label, "lblLen", 78.0, ty + 3.0, 40.0, 13.0, "Length", ""),
        mk(K::ComboBox, "txtLength", 116.0, ty, 66.0, 18.0, "", ""),
        mk(K::Label, "lblUnits", 188.0, ty + 3.0, 30.0, 13.0, "", ""),
        mk(K::Label, "lblAng", 78.0, ty + 27.0, 40.0, 13.0, "Angle", ""),
        mk(K::ComboBox, "txtAngle", 116.0, ty + 24.0, 66.0, 18.0, "", ""),
        mk(K::Label, "lblDeg", 188.0, ty + 27.0, 20.0, 13.0, "deg", ""),
        btn("cmdLoadVector", 100.0, ty + 50.0, 50.0, "Read", "Read the length and angle of the selected line."),
        btn("cmdApplyVector", 156.0, ty + 50.0, 64.0, "Apply", "Set the length and/or angle (blank is kept)."),
        // Relative.
        mk(K::Label, "lblLR", 20.0, ty + 6.0, 70.0, 13.0, "Length %", ""),
        mk(K::ComboBox, "txtLengthRel", 94.0, ty + 3.0, 60.0, 18.0, "", ""),
        btn("cmdApplyLengthRel", 160.0, ty + 2.0, 60.0, "Apply", "Scale the length of the selected lines."),
        mk(K::Label, "lblAR", 20.0, ty + 38.0, 70.0, 13.0, "Angle +", ""),
        mk(K::ComboBox, "txtAngleRel", 94.0, ty + 35.0, 60.0, 18.0, "", ""),
        btn("cmdApplyAngleRel", 160.0, ty + 34.0, 60.0, "Apply", "Turn the selected lines by this angle."),
        // Randomizer.
        mk(K::Label, "lblLM", 4.0, ty + 3.0, 40.0, 13.0, "Length", ""),
        mk(K::ComboBox, "txtLenMin", 40.0, ty, 46.0, 18.0, "", ""),
        mk(K::Label, "lblLM2", 90.0, ty + 3.0, 10.0, 13.0, "to", ""),
        mk(K::ComboBox, "txtLenMax", 102.0, ty, 46.0, 18.0, "", ""),
        mk(K::Label, "lblUnits2", 152.0, ty + 3.0, 24.0, 13.0, "", ""),
        mk(K::CheckBox, "chkLenRel", 178.0, ty, 42.0, 15.0, "%", ""),
        mk(K::Label, "lblAM", 4.0, ty + 29.0, 40.0, 13.0, "Angle", ""),
        mk(K::ComboBox, "txtAngMin", 40.0, ty + 26.0, 46.0, 18.0, "", ""),
        mk(K::Label, "lblAM2", 90.0, ty + 29.0, 10.0, 13.0, "to", ""),
        mk(K::ComboBox, "txtAngMax", 102.0, ty + 26.0, 46.0, 18.0, "", ""),
        mk(K::Label, "lblDeg2", 152.0, ty + 29.0, 24.0, 13.0, "deg", ""),
        mk(K::CheckBox, "chkAngRel", 178.0, ty + 26.0, 42.0, 15.0, "rel.", ""),
        btn("cmdRandLength", 4.0, ty + 54.0, 68.0, "Length", "Random lengths between min and max."),
        btn("cmdRandAngle", 76.0, ty + 54.0, 68.0, "Angle", "Random angles between min and max."),
        btn("cmdRandBoth", 148.0, ty + 54.0, 72.0, "Both", "Random lengths and angles."),
    ];
    for (i, c) in panel.iter_mut().enumerate() {
        c.visible = i < 12;
    }
    tabs.append(&mut panel);
    frame(&mut f, "fraTabs", "", y, 124.0, tabs);
    y += 128.0;

    frame(&mut f, "fraMatch", "Move/Rotate/Scale Selection", y, 78.0, vec![
        mk(K::CheckBox, "chkDelSource", 4.0, 2.0, 130.0, 15.0, "Delete Source Vector", ""),
        mk(K::CheckBox, "chkDelTarget", 4.0, 18.0, 130.0, 15.0, "Delete Target Vector", ""),
        mk(K::CheckBox, "chkRotOnly", 4.0, 34.0, 130.0, 15.0, "Rotation Only", ""),
        mk(K::CheckBox, "chkDuplicate", 4.0, 50.0, 130.0, 15.0, "Duplicate Selection", ""),
        btn("cmdMatch", 136.0, 14.0, 84.0, "Match Vectors", "Move/rotate/scale the selection from the source vector to the target."),
        btn("cmdClose", 136.0, 38.0, 84.0, "Close", ""),
    ]);
    y += 80.0;
    // Spare labels the code writes the unit into.
    f.label("lblUnits3", x + 4000.0, 0.0, 10.0, "");
    f.label("lblUnits4", x + 4000.0, 0.0, 10.0, "");
    y += 30.0;

    let form = vp::Form {
        name: "frmMatchVectors".into(),
        caption: "Match Vectors".into(),
        width: 236.0,
        height: y + 4.0,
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
