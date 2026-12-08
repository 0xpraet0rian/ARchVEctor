//! Usage: icongen <icon.svg> <out_dir>
//! Writes <out_dir>/archvector-<size>.png for each size and <out_dir>/archvector.ico (PNG-compressed entries).

use resvg::{tiny_skia, usvg};

const SIZES: [u32; 10] = [16, 24, 32, 48, 64, 128, 192, 256, 512, 1024];

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() != 3 {
        eprintln!("usage: icongen <icon.svg> <out_dir>");
        std::process::exit(2);
    }
    let svg = std::fs::read_to_string(&args[1]).expect("read svg");
    let tree = usvg::Tree::from_str(&svg, &usvg::Options::default(), &usvg::Resolvers::default()).expect("parse svg");
    std::fs::create_dir_all(&args[2]).expect("create out dir");

    let mut pngs = Vec::new();
    for &s in &SIZES {
        let mut pm = tiny_skia::Pixmap::new(s, s).expect("pixmap");
        let k = s as f32 / tree.size().width();
        resvg::render(&tree, tiny_skia::Transform::from_scale(k, k), &mut pm.as_mut());
        let png = pm.encode_png().expect("encode png");
        std::fs::write(format!("{}/archvector-{s}.png", args[2]), &png).expect("write png");
        pngs.push((s, png));
    }

    // ICO container: ICONDIR + ICONDIRENTRY per image + PNG blobs (supported since Windows Vista).
    let pngs_ico: Vec<(u32, Vec<u8>)> = pngs.iter().filter(|(s, _)| *s <= 256).cloned().collect();
    let mut ico = vec![0, 0, 1, 0];
    ico.extend((pngs_ico.len() as u16).to_le_bytes());
    let mut offset = 6 + 16 * pngs_ico.len() as u32;
    for (s, png) in &pngs_ico {
        let d = if *s >= 256 { 0 } else { *s as u8 };
        ico.extend([d, d, 0, 0, 1, 0, 32, 0]);
        ico.extend((png.len() as u32).to_le_bytes());
        ico.extend(offset.to_le_bytes());
        offset += png.len() as u32;
    }
    for (_, png) in &pngs_ico {
        ico.extend(png);
    }
    std::fs::write(format!("{}/archvector.ico", args[2]), ico).expect("write ico");
    println!("wrote {} PNGs and archvector.ico to {}", pngs.len(), args[2]);
}
