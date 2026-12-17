const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const walk = directory => fs.readdirSync(directory, {withFileTypes: true}).flatMap(entry => {
  const filename = path.join(directory, entry.name);
  return entry.isDirectory() ? walk(filename) : [filename];
});
const folders = ['assets','addons','asset_sources'];
const hashes = new Map();
const counts = {};
const models = [];
for (const root of folders) {
  counts[root] = {};
  for (const file of walk(root)) {
    const extension = path.extname(file).toLowerCase() || '(sem extensão)';
    if (extension === '.import' || extension === '.uid') continue;
    counts[root][extension] = (counts[root][extension] || 0) + 1;
    const bytes = fs.readFileSync(file);
    const hash = crypto.createHash('sha256').update(bytes).digest('hex');
    if (!hashes.has(hash)) hashes.set(hash, []);
    hashes.get(hash).push(file);
    if (root !== 'assets' || extension !== '.gltf') continue;
    const model = JSON.parse(bytes);
    let triangles = 0;
    let vertices = 0;
    const missing = [];
    for (const mesh of model.meshes || []) {
      for (const primitive of mesh.primitives) {
        const count = model.accessors[primitive.attributes.POSITION]?.count || 0;
        vertices += count;
        if ((primitive.mode ?? 4) === 4) triangles += Math.floor((model.accessors[primitive.indices]?.count ?? count)/3);
      }
    }
    for (const resource of [...(model.buffers || []), ...(model.images || [])]) {
      if (resource.uri && !resource.uri.startsWith('data:') && !fs.existsSync(path.join(path.dirname(file), decodeURIComponent(resource.uri)))) missing.push(resource.uri);
    }
    const position = (model.meshes || []).flatMap(mesh => mesh.primitives.map(p => model.accessors[p.attributes.POSITION])).filter(a => a?.min && a?.max);
    const bounds = [0,1,2].map(axis => position.length ? Math.max(...position.map(a => a.max[axis])) - Math.min(...position.map(a => a.min[axis])) : null);
    models.push({file, triangles, vertices, meshLocalExtent: bounds, missing});
  }
}
fs.writeFileSync('docs/assets/INVENTARIO_DADOS.json', JSON.stringify({counts, models, exactDuplicates: [...hashes.values()].filter(x => x.length > 1)}, null, 2));
const refs = JSON.parse(fs.readFileSync('REFERENCIAS_VISUAIS/MANIFESTO_REFERENCIAS.json'));
for (const row of refs) {
  const actual = crypto.createHash('sha256').update(fs.readFileSync(path.join('REFERENCIAS_VISUAIS', row.relative))).digest('hex');
  if (actual !== row.sha256) throw Error(row.relative);
}
const groups = Object.groupBy(models, row => row.file.split(path.sep)[1]);
for (const [group, rows] of Object.entries(groups)) {
  console.log(group, rows.length, 'triângulos min/máx', Math.min(...rows.map(r=>r.triangles)), Math.max(...rows.map(r=>r.triangles)), 'dependências ausentes', rows.filter(r=>r.missing.length).length);
  console.log(rows.slice().sort((a,b)=>b.triangles-a.triangles).slice(0,3).map(r=>[path.basename(r.file),r.triangles]));
}
console.log(counts, 'grupos duplicados', [...hashes.values()].filter(x=>x.length>1).length, 'imagens verificadas', refs.length);
