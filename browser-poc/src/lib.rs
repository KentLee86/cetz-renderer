use std::borrow::Cow;
use std::collections::HashMap;

use typst::diag::{FileError, FileResult};
use typst::foundations::Bytes;
use typst::layout::PagedDocument;
use typst::syntax::{FileId, Source};
use typst_as_lib::TypstEngine;
use typst_as_lib::file_resolver::FileResolver;
use wasm_bindgen::prelude::*;

include!(concat!(env!("OUT_DIR"), "/cetz_bundle.rs"));

const NOTO_SANS_KR_REGULAR: &[u8] = include_bytes!("../../assets/fonts/NotoSansKR-Regular.otf");

struct CetzResolver {
    sources: HashMap<String, Source>,
    binaries: HashMap<String, Bytes>,
}

impl CetzResolver {
    fn new(sources: Vec<Source>, binaries: Vec<(FileId, Vec<u8>)>) -> Self {
        Self {
            sources: sources
                .into_iter()
                .map(|source| (Self::key(source.id()), source))
                .collect(),
            binaries: binaries
                .into_iter()
                .map(|(id, bytes)| (Self::key(id), Bytes::new(bytes)))
                .collect(),
        }
    }

    fn key(id: FileId) -> String {
        let package = id
            .package()
            .map(ToString::to_string)
            .unwrap_or_else(|| "local".to_owned());
        format!("{package}:{}", id.vpath().as_rootless_path().display())
    }

    fn not_found(id: FileId) -> FileError {
        FileError::NotFound(id.vpath().as_rootless_path().to_owned())
    }
}

fn bundled_id(spec: &str, path: &str) -> FileId {
    let package = spec.parse().expect("valid bundled package spec");
    FileId::new(Some(package), typst::syntax::VirtualPath::new(path))
}

impl FileResolver for CetzResolver {
    fn resolve_binary(&self, id: FileId) -> FileResult<Cow<'_, Bytes>> {
        self.binaries
            .get(&Self::key(id))
            .map(Cow::Borrowed)
            .ok_or_else(|| Self::not_found(id))
    }

    fn resolve_source(&self, id: FileId) -> FileResult<Cow<'_, Source>> {
        self.sources
            .get(&Self::key(id))
            .map(Cow::Borrowed)
            .ok_or_else(|| Self::not_found(id))
    }
}

#[wasm_bindgen]
pub struct RenderedDocument {
    svg: String,
    png: Vec<u8>,
    pdf: Vec<u8>,
}

#[wasm_bindgen]
impl RenderedDocument {
    #[wasm_bindgen(getter)]
    pub fn svg(&self) -> String {
        self.svg.clone()
    }

    #[wasm_bindgen(getter)]
    pub fn png(&self) -> Vec<u8> {
        self.png.clone()
    }

    #[wasm_bindgen(getter)]
    pub fn pdf(&self) -> Vec<u8> {
        self.pdf.clone()
    }
}

/// Compile one in-memory, single-page Typst document and export all formats.
///
/// This deliberately excludes filesystem and package resolution. It proves the
/// renderer and the three exporters can execute inside a browser WASM module.
#[wasm_bindgen]
pub fn render(source: &str, ppi: f32) -> Result<RenderedDocument, JsValue> {
    console_error_panic_hook::set_once();

    if !ppi.is_finite() || ppi <= 0.0 {
        return Err(JsValue::from_str("ppi must be a positive number"));
    }

    let builder = TypstEngine::builder()
        .main_file(source.to_owned())
        .fonts([NOTO_SANS_KR_REGULAR]);
    let engine = add_cetz(builder).build();
    let warned = engine.compile::<PagedDocument>();
    let document = warned
        .output
        .map_err(|error| JsValue::from_str(&format!("Typst compile failed: {error:?}")))?;

    if document.pages.len() != 1 {
        return Err(JsValue::from_str(
            "browser PoC currently accepts exactly one output page",
        ));
    }

    let page = &document.pages[0];
    let svg = typst_svg::svg(page);
    #[cfg(feature = "png")]
    let png = typst_render::render(page, ppi / 72.0)
        .encode_png()
        .map_err(|error| JsValue::from_str(&format!("PNG export failed: {error}")))?;
    #[cfg(not(feature = "png"))]
    let png = Vec::new();
    #[cfg(feature = "pdf")]
    let pdf = typst_pdf::pdf(&document, &typst_pdf::PdfOptions::default())
        .map_err(|error| JsValue::from_str(&format!("PDF export failed: {error:?}")))?;
    #[cfg(not(feature = "pdf"))]
    let pdf = Vec::new();

    Ok(RenderedDocument { svg, png, pdf })
}
