# Idempotent seeding.
# 1) Super admin bootstrap from ADMIN_PASSWORD (only when no admin users exist).
if AdminUser.none? && ENV["ADMIN_PASSWORD"].present?
  AdminUser.create!(username: ENV.fetch("ADMIN_USER", "admin"), display_name: "المدير العام", password: ENV["ADMIN_PASSWORD"], role: "super")
end

# 2) Fictional demo store (portfolio app). Only when that store is empty.
unless Product.in_store("demo").exists?

DATA = [
  { name: "مياه معدنية 1.5 لتر", category: "مشروبات", price: 7, stock: 120, codes: ["6221030000011","6221030000028","6221030001018"] },
  { name: "عصير برتقال 1 لتر", category: "مشروبات", price: 32, stock: 48, codes: ["6221031200014","6221031200021"] },
  { name: "شاي أسود 100 فتلة", category: "بقالة", price: 85, stock: 36, codes: ["6221032500014"] },
  { name: "أرز مصري 1 كجم", category: "بقالة", price: 38, stock: 70, codes: ["6221033100015","6221033100022","6221033100039"] },
  { name: "زيت دوار الشمس 1 لتر", category: "بقالة", price: 74, stock: 40, codes: ["6221034400015","6221034400022"] },
  { name: "بسكويت بالتمر", category: "سناكس", price: 12, stock: 90, codes: ["6221035600018"] },
  { name: "سائل غسيل أطباق 750 مل", category: "منظفات", price: 45, stock: 28, codes: ["6221036800011","6221036800028"] },
  { name: "بطارية AA (عبوة 4)", category: "أدوات", price: 60, stock: 55, codes: ["6221037900017"] },
  { name: "كراسة 80 ورقة", category: "قرطاسية", price: 18, stock: 200, codes: ["6221039000012","6221039000029","6221039000036"] },
  { name: "جبنة بيضاء 500 جم", category: "ألبان", price: 58, stock: 22, codes: ["6221040100015"] },
  { name: "سكر أبيض 1 كجم", category: "بقالة", price: 42, stock: 85, codes: ["6221042200010","6221042200027"] },
  { name: "مكرونة سباجيتي 400 جم", category: "بقالة", price: 16, stock: 110, codes: ["6221043300016"] },
  { name: "عدس أصفر 500 جم", category: "بقالة", price: 34, stock: 60, codes: ["6221044400012","6221044400029"] },
  { name: "فول معلب 400 جم", category: "بقالة", price: 22, stock: 75, codes: ["6221045500018"] },
  { name: "تمر مجفف 500 جم", category: "سناكس", price: 65, stock: 40, codes: ["6221046600014"] },
  { name: "معجون أسنان 100 مل", category: "منظفات", price: 38, stock: 52, codes: ["6221047700010","6221047700027"] },
  { name: "مناديل ورقية (عبوة 6)", category: "منظفات", price: 48, stock: 64, codes: ["6221048800016"] },
  { name: "مياه غازية 330 مل", category: "مشروبات", price: 14, stock: 150, codes: ["6221049900012","6221049900029","6221049900036"] },
]
DATA.each do |d|
  p = Product.create!(store: "demo", name: d[:name], category: d[:category], price: d[:price], stock: d[:stock])
  d[:codes].each { |c| p.barcodes.create!(code: c) }
end
end

# 3) Sample items for the customer store so the app is not empty (fictional, replace via admin/Excel import).
unless Product.in_store("alaila").exists?
  [
    { name: "شوكولاتة بالحليب", category: "سناكس", price: 10, stock: 240,
      bcs: [["6229000000013", 10, "قطعة", 1], ["6229000000020", 55, "علبة (6 قطع)", 6]] },
    { name: "مياه معدنية 1.5 لتر", category: "مشروبات", price: 7, stock: 120, bcs: [["6229000000037", 7, "زجاجة", 1], ["6229000000044", 38, "حزمة 6", 6]] },
    { name: "أرز مصري 1 كجم", category: "بقالة", price: 38, stock: 70, bcs: [["6229000000051", 38, "كيس", 1]] },
    { name: "زيت دوار الشمس 1 لتر", category: "بقالة", price: 74, stock: 40, bcs: [["6229000000068", 74, "زجاجة", 1]] },
    { name: "شاي أسود 100 فتلة", category: "بقالة", price: 85, stock: 36, bcs: [["6229000000075", 85, "علبة", 1]] },
    { name: "جبنة بيضاء 500 جم", category: "ألبان", price: 58, stock: 22, bcs: [["6229000000082", 58, "عبوة", 1]] },
    { name: "سائل غسيل أطباق 750 مل", category: "منظفات", price: 45, stock: 28, bcs: [["6229000000099", 45, "زجاجة", 1]] },
    { name: "مناديل ورقية", category: "منظفات", price: 48, stock: 64, bcs: [["6229000000105", 48, "عبوة 6", 1]] },
  ].each do |d|
    p = Product.create!(store: "alaila", name: d[:name], category: d[:category], price: d[:price], stock: d[:stock])
    d[:bcs].each { |c, pr, l, u| p.barcodes.create!(code: c, price: pr, label: l, units: u) }
  end
end
