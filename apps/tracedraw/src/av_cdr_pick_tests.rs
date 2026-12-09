//! AV: finds which objects of a real drawing Ctrl+click cannot reach.
//! Ignored: needs a drawing converted to .arve, named by AV_PICK_FILE.
use crate::app::App;
use tracedraw_core::geometry::{BezPath, PathEl, Point, Shape as _};
use tracedraw_core::{Shape, ShapeId, ShapeKind};

fn leaves(s: &Shape, out: &mut Vec<ShapeId>) {
    match &s.kind {
        ShapeKind::Group { children } => children.iter().for_each(|c| leaves(c, out)),
        ShapeKind::ClipFrame { frame, contents } => {
            out.push(frame.id);
            contents.iter().for_each(|c| leaves(c, out));
        }
        _ => out.push(s.id),
    }
}

fn first_point(p: &BezPath) -> Option<Point> {
    p.elements().iter().find_map(|e| match e {
        PathEl::MoveTo(p) => Some(*p),
        _ => None,
    })
}

#[test]
#[ignore]
fn ctrl_click_reaches_the_objects_of_a_real_drawing() {
    let path = std::env::var("AV_PICK_FILE").expect("AV_PICK_FILE");
    let doc = tracedraw_core::Document::from_tdraw_bytes(&std::fs::read(path).unwrap()).unwrap();
    let mut app = App::headless();
    app.open_document(doc, None);
    let mut ids = Vec::new();
    for l in app.page_layers() {
        for s in &l.shapes {
            leaves(s, &mut ids);
        }
    }
    let stride = (ids.len() / 600).max(1);
    let (mut n, mut ctrl_ok, mut alt_ok, mut locked_n, mut hollow_blocked) = (0, 0, 0, 0, 0usize);
    let mut by_blocker: std::collections::BTreeMap<String, usize> = Default::default();
    let mut missed: Vec<String> = Vec::new();
    for id in ids.iter().step_by(stride) {
        let Some(s) = app.doc().find_shape(*id).cloned() else { continue };
        let to_page = app.doc().parent_transform(*id).unwrap_or_default();
        let full = to_page * s.page_path();
        let _ = first_point;
        // A point inside the shape (the middle of its box when that is
        // inside), else the start of its outline.
        let bc = full.bounding_box().center();
        let p = if full.winding(bc) != 0 { bc } else { match first_point(&full) { Some(p) => p, None => continue } };
        let locked = app.locked_ids().contains(id) && s.locked;
        let kind = format!("{:?}", s.kind).chars().take(12).collect::<String>();
        n += 1;
        if locked {
            locked_n += 1;
            continue;
        }
        app.select(Vec::new());
        let top = app.press_target(p, false);
        let got = top == Some(*id);
        let alt = app.hits_at(p, true).contains(id);
        ctrl_ok += got as usize;
        alt_ok += alt as usize;
        if !got {
            let blocker = top.and_then(|t| app.doc().find_shape(t).cloned());
            let hollow = blocker.as_ref().is_some_and(|b| {
                matches!(b.fill, tracedraw_core::Fill::None)
                    && matches!(b.kind, ShapeKind::Path { closed: true, .. } | ShapeKind::Rect { .. } | ShapeKind::Ellipse { .. } | ShapeKind::Polygon { .. })
            });
            let bname = blocker.as_ref().map(|b| format!("{:?}", b.kind).chars().take(14).collect::<String>()).unwrap_or_default();
            hollow_blocked += hollow as usize;
            *by_blocker.entry(if hollow { "hollow closed curve".to_string() } else { bname }).or_insert(0usize) += 1;
            if missed.len() < 5 {
                missed.push(format!("{id:?} {kind} alt={alt}"));
            }
        }
    }
    eprintln!("sampled {n}: locked {locked_n}, plain click gets {ctrl_ok}, alt-dig reaches {alt_ok}, blocked by hollow curve {hollow_blocked}");
    eprintln!("blockers: {by_blocker:?}");
    for m in missed {
        eprintln!("  missed: {m}");
    }
}
