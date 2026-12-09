const { existsSync } = require('node:fs');
const path = require('node:path');

// Contact-sheet tiles in row-major order. Items without dedicated photos
// use the assortment for their category.
const food = [
  'pho-ga', 'bun-rieu-cua', 'bun-cha-ha-noi', 'mi-quang-ga',
  'hu-tieu-nam-vang', 'banh-canh-cua', 'com-ga-hoi-an', 'com-chien-duong-chau',
  'banh-xeo', 'goi-cuon', 'thit-kho-tau', 'ca-loc-kho-to',
  'lau-thai', 'goi-ngo-sen-tom-thit', 'che-dau-den', 'ca-phe-sua-da',
  'canh-kho-qua', 'canh-chua-ca-loc-nam-bo', 'canh-bi-do-suon', null,
  'bo-kho', 'suon-nuong-mat-ong', 'ca-chim-hap-gung', 'hau-nuong-mo-hanh',
  'dau-hu-sot-ca', null, 'bo-xao-bong-cai', 'ca-tim-nuong-mo-hanh',
  'banh-flan', 'rau-cau-dua', 'sinh-to-bo', 'tra-tac',
];

const pantry = [
  'gao', 'pho', 'bun', 'mi-trung',
  'ga-nguyen', 'ga-uc', 'bo-than', 'heo-suon',
  'dau-hu', 'ca-chua', 'ca-rot', 'ca-tim',
  'ca-loc', 'tom-the', 'muc-la', 'ngheu',
  'bong-cai', 'nam-mo', 'nam-dui-ga', 'xa-lach',
  'gung', 'toi', 'sa', 'hanh-tay',
  null, null, null, 'bo',
  null, 'dau-xanh', 'sa-te', 'sua-tuoi',
];

const file = (prefix, number) => `${prefix}-${String(number).padStart(2, '0')}.jpg`;

function mapTiles(keys, prefix) {
  return new Map(keys.map((key, index) => [key, file(prefix, index + 1)]).filter(([key]) => key));
}

const foodTiles = mapTiles(food, 'food');
const pantryTiles = mapTiles(pantry, 'pantry');

function categoryPhoto(category) {
  const number = Number(category.replace(/^(CAT|DM)/, ''));
  return file('group', category.startsWith('CAT') ? 8 + number : number);
}

function recipePhoto(id, category) {
  const slug = id.startsWith('MAX-') ? id.slice(4) : id.toLowerCase();
  const dedicated = foodTiles.get(slug);
  if (dedicated) return dedicated;
  const namedFile = `recipe-${slug}.jpg`;
  if (existsSync(path.join(__dirname, 'assets/img/catalog', namedFile))) return namedFile;
  return categoryPhoto(category);
}

function ingredientPhoto(id, category) {
  const key = id.startsWith('NLX-') ? id.slice(4) : id.toLowerCase();
  const namedFile = `grocery-${key}.jpg`;
  if (existsSync(path.join(__dirname, 'assets/img/catalog', namedFile))) return namedFile;
  return pantryTiles.get(key) || categoryPhoto(category);
}

module.exports = { recipePhoto, ingredientPhoto, categoryPhoto };
