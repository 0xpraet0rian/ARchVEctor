//! AV: the ArVE docker: ready-made resources for archaeological plates
//! (soil legend, north arrow, ground scales, object staff, axis points)
//! and the report's first page. Baked into the program from
//! archvector/res/*.arve (made by archvector/tools/bake-res.py).
//! A click places an object in the middle of the view; the first page
//! opens as a new drawing.

use crate::app::App;
use crate::shelf::{make_item, thumbnail, ShelfItem};
use egui::{Rect, Sense, Ui, Vec2};
use tracedraw_core::document::Document;
use tracedraw_core::geometry::{Affine, Point};
use tracedraw_core::Command;

const THUMB: f32 = 72.0;

/// (label, file bytes, opens as a page)
const RESOURCES: [(&str, &[u8], bool); 8] = [
    ("First page", include_bytes!("../../../../archvector/res/prima-pagina.arve"), true),
    ("A4 portrait", include_bytes!("../../../../archvector/res/a4-portrait.arve"), true),
    ("A4 landscape", include_bytes!("../../../../archvector/res/a4-landscape.arve"), true),
    ("Legend", include_bytes!("../../../../archvector/res/legenda.arve"), false),
    ("North arrow", include_bytes!("../../../../archvector/res/nord.arve"), false),
    ("Ground scales", include_bytes!("../../../../archvector/res/mire-teren.arve"), false),
    ("Object scale", include_bytes!("../../../../archvector/res/mira-obiect.arve"), false),
    ("Axis points", include_bytes!("../../../../archvector/res/puncte-ax.arve"), false),
];

/// The objects of a baked drawing as an item (all shapes of its first page).
fn item_of(name: &str, doc: &Document) -> Option<ShelfItem> {
    let page = doc.pages.first()?;
    let shapes: Vec<_> = page
        .layers
        .iter()
        .flat_map(|l| l.shapes.iter().cloned())
        .collect();
    if shapes.is_empty() {
        return None;
    }
    Some(make_item(name, shapes, &doc.symbols, &doc.object_styles))
}

fn place(app: &mut App, item: &ShelfItem) {
    let Some(b) = item.bounds() else { return };
    if !app.has_document() || app.show_welcome {
        app.status = crate::i18n::tr("shelf.no_drawing");
        return;
    }
    let Some(layer) = app.active_layer() else {
        app.status = crate::i18n::tr("shelf.no_layer");
        return;
    };
    let target: Point = app.view.visible_page_rect(app.canvas_rect).center();
    let c = b.center();
    let d = tracedraw_core::geometry::Vec2::new(target.x - c.x, target.y - c.y);
    let here = app.doc().object_styles.clone();
    let mut ids = Vec::new();
    let mut cmds = Vec::new();
    for s in item.shapes.iter().cloned() {
        let id = app.engine.new_shape_id();
        let mut shape = crate::app::reid_pub(s, id, &mut app.engine);
        crate::styles::keep_links_to(&mut shape, &item.styles, &here);
        shape.transform_by(Affine::translate(d));
        ids.push(id);
        cmds.push(Command::AddShape { layer, shape });
    }
    if let Err(e) = app.engine.run_batch("Place from ArVE", &cmds) {
        app.status = e.to_string();
        return;
    }
    app.select(ids);
    app.status = item.name.clone();
}

pub fn arve(app: &mut App, ui: &mut Ui) {
    ui.label(egui::RichText::new("Click: place in the middle of the view. The first page opens as a new drawing.").small());
    ui.add_space(4.0);
    // Rows of tiles that follow the docker's width.
    let tile = THUMB + 8.0;
    let gap = ui.spacing().item_spacing.x;
    let per_row = (((ui.available_width() + gap) / (tile + gap)).floor() as usize).max(1);
    for row in RESOURCES.chunks(per_row).enumerate() {
        let (r, chunk) = row;
        ui.horizontal(|ui| {
            for (j, (name, bytes, is_page)) in chunk.iter().enumerate() {
                let i = r * per_row + j;
                tile_ui(app, ui, i, name, bytes, *is_page);
            }
        });
    }
}

fn tile_ui(app: &mut App, ui: &mut Ui, i: usize, name: &str, bytes: &[u8], is_page: bool) {
    let Ok(doc) = Document::from_tdraw_bytes(bytes) else {
        return;
    };
    let item = item_of(name, &doc);
    let tex = ui
        .ctx()
        .data(|d| d.get_temp::<egui::TextureHandle>(egui::Id::new(("arve_thumb", i))));
    let tex = tex.or_else(|| {
        let (rgba, w, h) = thumbnail(item.as_ref()?, THUMB as u32 * 2)?;
        let img = egui::ColorImage::from_rgba_premultiplied([w as usize, h as usize], &rgba);
        let t = ui
            .ctx()
            .load_texture(format!("arve:{i}"), img, egui::TextureOptions::LINEAR);
        ui.ctx()
            .data_mut(|d| d.insert_temp(egui::Id::new(("arve_thumb", i)), t.clone()));
        Some(t)
    });
    ui.vertical(|ui| {
        let (rect, resp) = ui.allocate_exact_size(Vec2::splat(THUMB + 8.0), Sense::click());
        // A light card, so dark objects (the object scale) show on any theme.
        ui.painter().rect_filled(
            rect,
            4.0,
            if resp.hovered() {
                egui::Color32::from_gray(255)
            } else {
                egui::Color32::from_gray(238)
            },
        );
        if let Some(t) = &tex {
            let s = t.size_vec2();
            let k = THUMB / s.x.max(s.y);
            let r = Rect::from_center_size(rect.center(), s * k);
            ui.painter().image(
                t.id(),
                r,
                Rect::from_min_max(egui::pos2(0.0, 0.0), egui::pos2(1.0, 1.0)),
                egui::Color32::WHITE,
            );
        }
        ui.add_sized(
            [THUMB + 8.0, 14.0],
            egui::Label::new(egui::RichText::new(name).small()).truncate(),
        );
        if resp.clicked() {
            if is_page {
                let mut d = doc.clone();
                d.title = name.to_string();
                app.open_document(d, None);
            } else if let Some(it) = &item {
                place(app, it);
            }
        }
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Every baked resource reads and shows a picture.
    #[test]
    fn every_resource_reads_and_has_a_picture() {
        for (name, bytes, _) in RESOURCES {
            let doc = Document::from_tdraw_bytes(bytes).unwrap_or_else(|e| panic!("{name}: {e}"));
            let item = item_of(name, &doc).unwrap_or_else(|| panic!("{name}: no objects"));
            let b = item.bounds().unwrap_or_else(|| panic!("{name}: no bounds"));
            eprintln!("{name}: {} shapes, {:.1} x {:.1}", item.shapes.len(), b.width(), b.height());
            assert!(thumbnail(&item, 64).is_some(), "{name}: no picture");
        }
    }
}
