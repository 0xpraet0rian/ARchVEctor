use tracedraw_core::{Color, Command, Document, Engine, Rect, Shape, ShapeKind, Stroke};

fn stroke_colour(engine: &Engine, layer: tracedraw_core::LayerId) -> Color {
    let doc = engine.document();
    doc.layer(layer).unwrap().shapes[0].stroke.as_ref().unwrap().color
}

#[test]
fn a_guides_layer_draws_its_outlines_in_the_layers_colour() {
    let mut engine = Engine::new(Document::default());
    let layer = engine.document().pages[0].layers[0].id;
    let id = engine.new_shape_id();
    let mut shape = Shape::new(
        id,
        ShapeKind::Rect {
            rect: Rect::new(0.0, 0.0, 10.0, 10.0),
            radius: 0.0,
            corners: None,
        },
    );
    let black = Color::rgb8(0, 0, 0);
    shape.stroke = Some(Stroke::new(black, 0.2));
    engine.run(&Command::AddShape { layer, shape }).unwrap();

    // An ordinary layer keeps its objects' colours when it is given one.
    let green = Color::rgb8(0, 160, 0);
    engine.run(&Command::SetLayerColor { layer, color: Some(green) }).unwrap();
    assert_eq!(stroke_colour(&engine, layer), black);

    // Made a guides layer it takes the layer's colour, then follows it.
    engine.run(&Command::SetLayerGuides { layer, guides: true }).unwrap();
    assert_eq!(stroke_colour(&engine, layer), green);
    let red = Color::rgb8(255, 0, 0);
    engine.run(&Command::SetLayerColor { layer, color: Some(red) }).unwrap();
    assert_eq!(stroke_colour(&engine, layer), red);

    // With no colour of its own it takes the document's guide colour.
    engine.run(&Command::SetLayerColor { layer, color: None }).unwrap();
    assert_eq!(stroke_colour(&engine, layer), Color::rgb8(0, 0, 255));

    // Undo gives back the colour before.
    engine.undo().unwrap();
    assert_eq!(stroke_colour(&engine, layer), red);
}

#[test]
fn the_documents_guide_colour_recolours_every_guides_layer() {
    let mut engine = Engine::new(Document::default());
    let layer = engine.document().pages[0].layers[0].id;
    let id = engine.new_shape_id();
    let mut shape = Shape::new(
        id,
        ShapeKind::Rect {
            rect: Rect::new(0.0, 0.0, 10.0, 10.0),
            radius: 0.0,
            corners: None,
        },
    );
    shape.stroke = Some(Stroke::new(Color::rgb8(0, 0, 0), 0.2));
    engine.run(&Command::AddShape { layer, shape }).unwrap();
    engine.run(&Command::SetLayerGuides { layer, guides: true }).unwrap();
    let mut metadata = engine.document().metadata.clone();
    let orange = Color::rgb8(255, 128, 0);
    metadata.guides.color = orange;
    engine.run(&Command::SetMetadata { metadata }).unwrap();
    assert_eq!(stroke_colour(&engine, layer), orange);
}
