async (page) => {
  const results = [];
  const variants = ["full", "full-opt", "svg-only", "svg-only-opt"];
  for (const variant of variants) {
    await page.goto(`http://127.0.0.1:8000/?variant=${variant}`);
    await page.waitForFunction(() =>
      document.querySelector("#status").textContent.includes(":"),
    );
    const result = await page.evaluate((name) => {
        const wasm = performance
          .getEntriesByType("resource")
          .find((entry) => entry.name.includes("_bg.wasm"));
        return {
          variant: name,
          status: document.querySelector("#status").textContent,
          svg: document.querySelectorAll("#preview svg").length,
          png: !document.querySelector("#png").hidden,
          pdf: !document.querySelector("#pdf").hidden,
          encodedBytes: wasm.encodedBodySize,
          decodedBytes: wasm.decodedBodySize,
          transferBytes: wasm.transferSize,
          wasmLoadMs: Number(wasm.duration.toFixed(1)),
        };
      }, variant);
    result.warmRenderMs = [];
    for (let run = 0; run < 3; run += 1) {
      await page.getByRole("button", { name: "렌더링" }).click();
      const status = await page.locator("#status").textContent();
      result.warmRenderMs.push(Number(status.match(/([0-9.]+) ms/)[1]));
    }
    results.push(result);
  }
  return results;
}
