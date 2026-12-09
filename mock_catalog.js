const { pantry } = require('./mock_pantry');
const { recipes } = require('./mock_recipes');
const { recipePhoto, ingredientPhoto, categoryPhoto } = require('./mock_catalog_images');

const catalogRevision = 4;
const addedIngredientIds = new Set(pantry.map(item => item.id));

const extraIngredients = [
  ['NL09', 'Đùi gà tươi', 'Kg', 'GH01', 'CAT01', 95000, 3],
  ['NL10', 'Trứng gà ta', 'Vỉ 10 quả', 'GH01', 'CAT01', 42000, 4],
  ['NL11', 'Cải thìa', 'Bó', 'GH02', 'CAT02', 18000, 7],
  ['NL12', 'Dưa leo', 'Kg', 'GH02', 'CAT02', 27000, 8],
  ['NL13', 'Cá thu tươi', 'Kg', 'GH03', 'CAT03', 145000, 11],
  ['NL14', 'Mực ống tươi', 'Kg', 'GH03', 'CAT03', 210000, 12],
  ['NL15', 'Dứa mật', 'Quả', 'GH02', 'CAT04', 30000, 14],
  ['NL16', 'Chanh xanh', 'Kg', 'GH02', 'CAT04', 39000, 15],
];

const extraDishes = [
  {
    id: 'MA07', name: 'Bún thịt nướng', category: 'DM02', photo: 7, minutes: 45, servings: 3, calories: 495,
    description: 'Bún tươi ăn với thịt nướng, dưa leo và nước mắm chua ngọt.',
    directions: 'Ướp thịt với nước mắm, tỏi và sả rồi nướng chín. Xếp bún, rau và thịt vào tô, rưới nước mắm.',
    ingredients: [['NL02', 400, 'g'], ['NLX-bun', 500, 'g'], ['NL12', 150, 'g'], ['NL08', 30, 'ml']],
  },
  {
    id: 'MA08', name: 'Salad trộn dầu mè', category: 'DM05', photo: 6, minutes: 15, servings: 2, calories: 155,
    description: 'Rau giòn và cà chua bi với sốt mè thơm nhẹ.',
    directions: 'Cắt dưa leo, bổ đôi cà chua, trộn cùng rau và sốt dầu mè, chanh, muối. Dùng ngay.',
    ingredients: [['NLX-xa-lach', 1, 'bó'], ['NL12', 200, 'g'], ['NL04', 150, 'g'], ['NLX-dau-me', 12, 'ml']],
  },
  {
    id: 'MA09', name: 'Gà kho sả ớt', category: 'DM01', photo: 8, minutes: 35, servings: 3, calories: 380,
    description: 'Gà kho đậm vị sả ớt, ăn cùng cơm nóng.',
    directions: 'Xào sả ớt, đảo gà cho săn, nêm nước mắm và đường rồi kho đến khi thịt chín và sốt sánh.',
    ingredients: [['NL09', 600, 'g'], ['NLX-sa', 50, 'g'], ['NLX-ot', 12, 'g'], ['NL08', 25, 'ml']],
  },
  {
    id: 'MA10', name: 'Thịt kho trứng cút', category: 'DM01', photo: 9, minutes: 50, servings: 4, calories: 490,
    description: 'Thịt ba rọi kho mềm cùng trứng cút và nước màu.',
    directions: 'Luộc và bóc trứng cút. Ướp thịt, đảo săn với nước màu, thêm nước và kho nhỏ lửa. Cho trứng vào kho tiếp.',
    ingredients: [['NL02', 500, 'g'], ['NLX-trung-cut', 12, 'quả'], ['NL08', 35, 'ml']],
  },
  {
    id: 'MA11', name: 'Cá thu kho cà chua', category: 'DM01', photo: 10, minutes: 35, servings: 3, calories: 325,
    description: 'Cá thu kho với cà chua, tiêu và nước mắm.',
    directions: 'Áp chảo cá, xào mềm cà chua, cho cá vào kho cùng nước mắm và chút nước đến khi sốt sánh.',
    ingredients: [['NL13', 400, 'g'], ['NL04', 220, 'g'], ['NL08', 20, 'ml']],
  },
  {
    id: 'MA12', name: 'Rau muống xào tỏi', category: 'DM04', photo: 11, minutes: 12, servings: 2, calories: 120,
    description: 'Rau muống xào lửa lớn, giòn và thơm mùi tỏi.',
    directions: 'Rửa và để ráo rau, phi tỏi vàng nhẹ rồi xào rau trên lửa lớn. Nêm vừa ăn và dọn ngay.',
    ingredients: [['NL03', 1, 'bó'], ['NLX-toi', 15, 'g'], ['NL08', 10, 'ml']],
  },
  {
    id: 'MA13', name: 'Gỏi gà bắp cải', category: 'DM05', photo: 12, minutes: 30, servings: 3, calories: 245,
    description: 'Gà xé và bắp cải giòn trộn nước mắm chanh.',
    directions: 'Luộc và xé gà. Bào bắp cải, thái dưa leo rồi trộn cùng gà với nước mắm, chanh và đường.',
    ingredients: [['NL09', 400, 'g'], ['NLX-bap-cai', 300, 'g'], ['NL12', 120, 'g'], ['NLX-rau-ram', 1, 'bó']],
  },
  {
    id: 'MA14', name: 'Cháo gà hành gừng', category: 'DM01', photo: 13, minutes: 55, servings: 4, calories: 305,
    description: 'Cháo gạo ninh với nước luộc gà, thêm hành và gừng.',
    directions: 'Luộc gà với gừng, dùng nước luộc ninh gạo. Xé thịt cho vào cháo, nêm và rắc hành.',
    ingredients: [['NL09', 500, 'g'], ['NLX-gao', 200, 'g'], ['NLX-gung', 25, 'g'], ['NL08', 15, 'ml']],
  },
  {
    id: 'MA15', name: 'Canh chua cá bông lau', category: 'DM03', photo: 15, minutes: 30, servings: 3, calories: 260,
    description: 'Canh cá thanh vị me, cà chua, dứa và rau thơm.',
    directions: 'Đun nước me rồi cho dứa và cà chua vào. Thả cá bông lau, nấu chín, nêm nước mắm rồi thêm rau thơm.',
    ingredients: [['NLX-ca-bong-lau', 450, 'g'], ['NL04', 180, 'g'], ['NL15', 150, 'g'], ['NLX-me', 35, 'g'], ['NL08', 15, 'ml']],
  },
  {
    id: 'MA16', name: 'Tôm sốt bơ tỏi', category: 'DM04', photo: 14, minutes: 20, servings: 2, calories: 285,
    description: 'Tôm áp chảo phủ sốt bơ tỏi và một chút chanh.',
    directions: 'Áp chảo tôm tới khi chín, cho bơ và tỏi băm vào đảo nhanh. Vắt chanh trước khi dọn.',
    ingredients: [['NL05', 350, 'g'], ['NLX-bo-lat', 1, 'hộp'], ['NLX-toi', 20, 'g'], ['NLX-tac', 40, 'g']],
  },
  {
    id: 'MA17', name: 'Canh cà chua trứng', category: 'DM03', photo: 16, minutes: 15, servings: 2, calories: 145,
    description: 'Canh trứng và cà chua nấu nhanh cho bữa cơm.',
    directions: 'Xào mềm cà chua rồi thêm nước. Khi sôi, rót từ từ trứng đã đánh và khuấy nhẹ; nêm vừa ăn.',
    ingredients: [['NL04', 240, 'g'], ['NL10', 2, 'quả'], ['NL08', 10, 'ml']],
  },
  {
    id: 'MA19', name: 'Bò lúc lắc', category: 'DM04', photo: 5, minutes: 25, servings: 2, calories: 375,
    description: 'Bò áp chảo, ăn với rau trộn và cà chua.',
    directions: 'Cắt bò thành khối, ướp gia vị, áp chảo lửa lớn và dùng kèm cà chua, dưa leo.',
    ingredients: [['NL01', 300, 'g'], ['NL04', 100, 'g'], ['NL12', 100, 'g']],
  },
];

function expandCatalog({ ingredients, categories, stalls, stallIngredients, ingredientSellers, dishes, dishCategories, photo }) {
  const ingredientPhotos = [1, 2, 5, 6, 9, 10, 13, 16];
  const ingredientImage = index => photo(`ingredient-${String(index).padStart(2, '0')}.webp`);
  const dishImage = index => photo(`dish-${String(index).padStart(2, '0')}.webp`);
  ingredients.forEach((item, index) => {
    const named = ingredientPhoto(item.ma_nguyen_lieu, item.category_id);
    item.hinh_anh = named.startsWith('grocery-') ? photo(named) : ingredientImage(ingredientPhotos[index]);
  });

  ['shop_header_banner.png', 'shop_seller_1.png', 'shop_seller_2.png'].forEach((file, index) => {
    stalls[index].hinh_anh = photo(file);
  });

  categories.push(
    { ma_nhom_nguyen_lieu: 'CAT06', category_id: 'CAT06', ten_nhom_nguyen_lieu: 'Gạo, mì & Bột', category_name: 'Gạo, mì & Bột' },
    { ma_nhom_nguyen_lieu: 'CAT07', category_id: 'CAT07', ten_nhom_nguyen_lieu: 'Đồ sữa & Pha chế', category_name: 'Đồ sữa & Pha chế' },
  );
  dishCategories.push(
    { ma_danh_muc_mon_an: 'DM06', ten_danh_muc_mon_an: 'Kho, Nướng & Hấp' },
    { ma_danh_muc_mon_an: 'DM07', ten_danh_muc_mon_an: 'Món ngọt & Đồ uống' },
    { ma_danh_muc_mon_an: 'DM08', ten_danh_muc_mon_an: 'Món chay' },
  );

  const additions = [
    ...extraIngredients,
    ...pantry.map(item => [item.id, item.name, item.unit, item.stallId, item.categoryId, item.price, null]),
  ];
  for (const [id, name, unit, stallId, categoryId, price, image] of additions) {
    const category = categories.find(item => item.category_id === categoryId);
    ingredients.push({
      ma_nguyen_lieu: id, id, ten_nguyen_lieu: name, don_vi: unit,
      ma_gian_hang: stallId, stall_id: stallId, ma_nhom_nguyen_lieu: categoryId,
      category_id: categoryId, ten_nhom_nguyen_lieu: category.category_name,
      so_gian_hang: 1, gia_goc: price, gia_cuoi: String(price),
      ngay_cap_nhat: '2026-10-24', hinh_anh: image ? ingredientImage(image) : photo(ingredientPhoto(id, categoryId)),
    });
  }

  for (const ingredient of ingredients) {
    const id = ingredient.ma_nguyen_lieu;
    const stall = stalls.find(item => item.ma_gian_hang === ingredient.stall_id);
    const products = stallIngredients[stall.id];
    let product = products.find(item => item.ma_nguyen_lieu === id);
    if (product) {
      product.hinh_anh = ingredient.hinh_anh;
      ingredient.gia_cuoi = String(product.gia_cuoi);
    } else {
      product = { ...ingredient, don_vi_ban: ingredient.don_vi, gia_cuoi: Number(ingredient.gia_cuoi), so_luong_ban: 40 };
      products.push(product);
    }
    ingredientSellers[id] ??= [{
      ma_gian_hang: stall.id, ten_gian_hang: stall.ten_gian_hang,
      vi_tri: stall.vi_tri, ma_cho: stall.ma_cho, gia_goc: ingredient.gia_goc,
      gia_cuoi: ingredient.gia_cuoi, so_luong_ban: product.so_luong_ban,
      don_vi_ban: ingredient.don_vi, tinh_trang: stall.tinh_trang,
    }];
    ingredient.so_gian_hang = ingredientSellers[id].length;
    for (const seller of ingredientSellers[id]) seller.hinh_anh = stall.hinh_anh;
  }

  for (const stall of stalls) stall.so_san_pham = stallIngredients[stall.id].length;
  for (const category of categories) {
    const stock = ingredients.filter(item => item.category_id === category.category_id);
    category.so_nguyen_lieu = stock.length;
    category.hinh_anh = photo(categoryPhoto(category.category_id));
  }

  const existingPhotos = { MA01: 1, MA02: 2, MA03: 3 };
  const updatedRecipePhotos = { MA01: 'DM01', MA04: 'DM06', MA05: 'DM04', MA18: 'DM05' };
  for (const dish of dishes) {
    const index = existingPhotos[dish.ma_mon_an];
    const group = updatedRecipePhotos[dish.ma_mon_an];
    if (index) dish.hinh_anh = dishImage(index);
    if (group) dish.hinh_anh = photo(recipePhoto(dish.ma_mon_an, group));
  }

  for (const item of [...extraDishes, ...recipes]) {
    const category = dishCategories.find(entry => entry.ma_danh_muc_mon_an === item.category);
    dishes.push({
      ma_mon_an: item.id, ten_mon_an: item.name, hinh_anh: item.photo ? dishImage(item.photo) : photo(recipePhoto(item.id, item.category)),
      mo_ta: item.description || '', cach_thuc_hien: item.directions,
      danh_muc: [{
        ma_danh_muc_mon_an: item.category, ten_danh_muc_mon_an: category.ten_danh_muc_mon_an,
      }],
      khoang_thoi_gian: item.minutes, do_kho: 'Dễ',
      khau_phan_tieu_chuan: item.servings, calories: item.calories,
      nguyen_lieu: item.ingredients.map(([id, amount, unit]) => ({ ma_nguyen_lieu: id, so_luong: amount, don_vi: unit })),
    });
  }

  for (const dish of dishes) {
    dish.nguyen_lieu = dish.nguyen_lieu.map(measure => {
      const ingredient = ingredients.find(item => item.ma_nguyen_lieu === measure.ma_nguyen_lieu);
      if (!ingredient) throw new Error(`Món ${dish.ma_mon_an} thiếu nguyên liệu ${measure.ma_nguyen_lieu}`);
      const recipeUnit = measure.don_vi || ingredient.don_vi.toLowerCase();
      return {
        ...measure,
        ten_nguyen_lieu: ingredient.ten_nguyen_lieu, hinh_anh: ingredient.hinh_anh,
        dinh_luong: String(measure.so_luong), don_vi: recipeUnit, don_vi_goc: recipeUnit,
        gia: Number(ingredient.gia_cuoi), don_vi_ban: ingredient.don_vi,
        gian_hang: ingredientSellers[ingredient.id],
      };
    });
  }

  for (const category of dishCategories) {
    const list = dishes.filter(dish => dish.danh_muc.some(item => item.ma_danh_muc_mon_an === category.ma_danh_muc_mon_an));
    category.so_mon_an = list.length;
    category.hinh_anh = photo(categoryPhoto(category.ma_danh_muc_mon_an));
  }
}

module.exports = { expandCatalog, catalogRevision, addedIngredientIds };
