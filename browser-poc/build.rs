use std::env;
use std::fmt::Write as _;
use std::fs;
use std::path::{Path, PathBuf};

fn collect_files(root: &Path, directory: &Path, files: &mut Vec<PathBuf>) {
    for entry in fs::read_dir(directory).expect("failed to read vendored CeTZ directory") {
        let path = entry.expect("failed to read vendored CeTZ entry").path();
        if path.is_dir() {
            collect_files(root, &path, files);
        } else {
            files.push(
                path.strip_prefix(root)
                    .expect("file should be below root")
                    .to_owned(),
            );
        }
    }
}

fn main() {
    let manifest_dir = PathBuf::from(env::var_os("CARGO_MANIFEST_DIR").unwrap());
    let mut generated = String::from(
        "fn add_cetz<T>(builder: typst_as_lib::TypstTemplateEngineBuilder<T>) \
         -> typst_as_lib::TypstTemplateEngineBuilder<T> {\n\
         let sources = vec![\n",
    );

    let packages = [
        ("cetz-0.5.2", "@preview/cetz:0.5.2"),
        ("oxifmt-1.0.0", "@preview/oxifmt:1.0.0"),
    ];
    let mut package_files = Vec::new();
    for (directory, spec) in packages {
        let root = manifest_dir.join("vendor").join(directory);
        let mut files = Vec::new();
        collect_files(&root, &root, &mut files);
        files.sort();
        package_files.push((root, spec, files));
    }

    for (root, spec, files) in &package_files {
        for relative in files.iter().filter(|path| {
            path.extension().is_some_and(|ext| ext == "typ")
                || path.file_name().is_some_and(|name| name == "typst.toml")
        }) {
            let absolute = root.join(relative);
            let virtual_path = relative.to_string_lossy().replace('\\', "/");
            writeln!(
                generated,
                "typst::syntax::Source::new(bundled_id({spec:?}, {virtual_path:?}), \
                 include_str!({:?}).to_owned()),",
                absolute.to_string_lossy(),
            )
            .unwrap();
        }
    }

    generated.push_str("] ;\nlet binaries = vec![\n");
    for (root, spec, files) in &package_files {
        for relative in files
            .iter()
            .filter(|path| path.extension().is_none_or(|ext| ext != "typ"))
        {
            let absolute = root.join(relative);
            let virtual_path = relative.to_string_lossy().replace('\\', "/");
            writeln!(
                generated,
                "(bundled_id({spec:?}, {virtual_path:?}), \
                 include_bytes!({:?}).to_vec()),",
                absolute.to_string_lossy(),
            )
            .unwrap();
        }
    }
    generated.push_str("] ;\nbuilder.add_file_resolver(CetzResolver::new(sources, binaries))\n}\n");

    let output = PathBuf::from(env::var_os("OUT_DIR").unwrap()).join("cetz_bundle.rs");
    fs::write(output, generated).expect("failed to write generated CeTZ bundle");
    println!("cargo:rerun-if-changed=vendor");
}
