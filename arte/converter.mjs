// PNG -> .tex, com o conversor do Workshop Weaver. node arte/converter.mjs <pasta do dst-workshop-weaver>
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const aqui = path.dirname(fileURLToPath(import.meta.url));
const { readPng, encodeTex, texProblem } = await import(pathToFileURL(path.join(process.argv[2], "workspace/lib/ktex.mjs")));
for (const [png, tex] of [["modicon.png", "../modicon.tex"], ["painel_servidor.png", "../images/painel_servidor.tex"]]) {
    const saida = encodeTex(readPng(fs.readFileSync(path.join(aqui, png))));
    const defeito = texProblem(saida);
    if (defeito) throw new Error(`${tex} ${defeito}`);
    fs.writeFileSync(path.join(aqui, tex), saida);
    console.log(tex, saida.length, "bytes");
}
fs.writeFileSync(path.join(aqui, "../modicon.xml"), '<Atlas><Texture filename="modicon.tex" /><Elements><Element name="modicon.tex" u1="0.00390625" u2="0.99609375" v1="0.00390625" v2="0.99609375" /></Elements></Atlas>');
