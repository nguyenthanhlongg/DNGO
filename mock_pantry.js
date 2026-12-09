// key | Vietnamese name | sale unit | price in thousand VND
const sections = [
  ['GH01', 'CAT01', `
ba-bo|Ba chỉ bò tươi|Kg|240
bo-bap|Bắp bò|Kg|215
bo-nam|Nạm bò|Kg|229
bo-than|Thăn bò|Kg|285
bo-xay|Thịt bò xay|Kg|195
bo-gan|Gân bò|Kg|165
bo-duoi|Đuôi bò|Kg|225
xuong-bo|Xương ống bò|Kg|88
heo-nac|Nạc vai heo|Kg|119
heo-xay|Thịt heo xay|Kg|116
heo-suon|Sườn non heo|Kg|148
heo-thun|Thịt heo thăn|Kg|129
heo-chan|Giò heo|Kg|105
heo-tai|Tai heo|Kg|104
heo-bung|Ba chỉ heo tươi|Kg|138
xuong-heo|Xương ống heo|Kg|75
ga-uc|Ức gà|Kg|109
ga-canh|Cánh gà|Kg|105
ga-nguyen|Gà ta nguyên con|Con|198
vit|Thịt vịt|Kg|128
cut|Chim cút làm sạch|Con|28
trung-cut|Trứng cút|Vỉ 20 quả|24
trung-vit|Trứng vịt|Vỉ 10 quả|45
trung-muoi|Lòng đỏ trứng muối|Vỉ 6 quả|39
cha-lua|Chả lụa|Kg|172
cha-ca|Chả cá thác lác|Kg|190
xuc-xich|Xúc xích gà|Gói|38
lap-xuong|Lạp xưởng tươi|Kg|159
`],
  ['GH02', 'CAT02', `
ca-chua|Cà chua|Kg|34
ca-rot|Cà rốt|Kg|32
khoai-tay|Khoai tây|Kg|33
khoai-lang|Khoai lang|Kg|28
bi-do|Bí đỏ|Kg|25
bi-xanh|Bí xanh|Kg|27
muop|Mướp hương|Kg|33
bau|Bầu sao|Kg|23
kho-qua|Khổ qua|Kg|39
ca-tim|Cà tím|Kg|36
dau-bap|Đậu bắp|Kg|42
dau-que|Đậu que|Kg|48
dau-dua|Đậu đũa|Kg|42
gia-do|Giá đỗ|Kg|22
cai-ngot|Cải ngọt|Bó|14
cai-xanh|Cải bẹ xanh|Bó|16
cai-bo-xoi|Cải bó xôi|Bó|29
cai-thao|Cải thảo|Kg|42
bap-cai|Bắp cải xanh|Kg|31
bap-cai-tim|Bắp cải tím|Kg|49
sup-lo|Bông cải trắng|Kg|54
bong-cai|Bông cải xanh|Kg|61
xa-lach|Xà lách lô lô|Bó|24
rau-ram|Rau răm|Bó|8
la-lot|Lá lốt|Bó|11
sau|Sấu tươi|Kg|69
hung-que|Húng quế|Bó|9
ngo-ri|Ngò rí|Bó|9
ngo-gai|Ngò gai|Bó|9
tia-to|Tía tô|Bó|10
rau-om|Rau om|Bó|9
rau-ngot|Rau ngót|Bó|16
mong-toi|Mồng tơi|Bó|17
rau-den|Rau dền|Bó|16
rau-ma|Rau má|Kg|45
bong-thien-ly|Bông thiên lý|Kg|82
bong-dien-dien|Bông điên điển|Kg|58
dich-rot|Dọc mùng|Kg|35
bap-non|Bắp non|Kg|51
bap-ngot|Bắp ngọt|Trái|12
hanh-tay|Hành tây|Kg|37
hanh-la|Hành lá|Bó|8
hanh-tim|Hành tím|Kg|59
cu-cai|Củ cải trắng|Kg|30
su-hao|Su hào|Kg|36
sen|Củ sen|Kg|89
ngo-sen|Ngó sen|Kg|65
nam-rom|Nấm rơm|Kg|119
nam-huong|Nấm hương tươi|Kg|135
nam-mo|Nấm mỡ|Kg|118
nam-bao-ngu|Nấm bào ngư|Kg|78
nam-kim-cham|Nấm kim châm|Gói|17
nam-dui-ga|Nấm đùi gà|Kg|85
moc-nhi|Mộc nhĩ khô|Kg|190
mang-tuoi|Măng tươi|Kg|39
mang-kho|Măng khô|Kg|178
dua-cai|Dưa cải chua|Kg|38
dau-hu|Đậu hũ trắng|Miếng|8
dau-hu-non|Đậu hũ non|Hộp|19
dau-hu-chien|Đậu hũ chiên|Miếng|11
ot-chuong|Ớt chuông|Kg|62
`],
  ['GH03', 'CAT03', `
ca-bong-lau|Cá bông lau|Kg|155
ca-loc|Cá lóc|Kg|109
ca-dieu-hong|Cá diêu hồng|Kg|91
ca-basa|Phi lê cá basa|Kg|106
ca-nuc|Cá nục|Kg|87
ca-com|Cá cơm tươi|Kg|76
ca-trich|Cá trích|Kg|89
ca-chim|Cá chim trắng|Kg|148
ca-ngu|Phi lê cá ngừ|Kg|168
ca-keo|Cá kèo|Kg|135
tom-the|Tôm thẻ|Kg|179
tom-dat|Tôm đất|Kg|166
tom-kho|Tôm khô|Kg|279
muc-la|Mực lá|Kg|238
bach-tuoc|Bạch tuộc|Kg|185
ngheu|Nghêu sống|Kg|63
so-huyet|Sò huyết|Kg|92
so-diep|Cồi sò điệp|Kg|229
oc-huong|Ốc hương|Kg|285
oc-buou|Ốc bươu làm sạch|Kg|115
cua|Cua biển|Kg|298
ghe|Ghẹ xanh|Kg|259
cua-dong|Cua đồng xay|Kg|114
hau|Hàu sữa tách vỏ|Kg|129
`],
  ['GH02', 'CAT04', `
buoi|Bưởi da xanh|Quả|65
dua-hau|Dưa hấu|Kg|24
xoai-xanh|Xoài xanh|Kg|44
chuoi|Chuối sứ|Kg|29
du-du-xanh|Đu đủ xanh|Kg|24
du-du-chin|Đu đủ chín|Kg|31
chanh-day|Chanh dây|Kg|54
tac|Tắc|Kg|42
cam|Cam sành|Kg|52
tao|Táo đỏ|Kg|69
le|Lê vàng|Kg|64
oi|Ổi giòn|Kg|29
thanh-long|Thanh long đỏ|Kg|44
bo|Bơ sáp|Kg|68
dau-tay|Dâu tây|Kg|145
nho|Nho xanh|Kg|124
dua-tuoi|Dừa tươi|Quả|22
dua-nao|Dừa nạo|Kg|48
mit|Mít múi|Kg|55
vai|Vải thiều|Kg|62
nhan|Nhãn lồng|Kg|65
`],
  ['GH01', 'CAT05', `
toi|Tỏi ta|Kg|85
gung|Gừng tươi|Kg|59
sa|Sả cây|Kg|31
ot|Ớt hiểm|Kg|72
tieu|Tiêu đen xay|Gói|26
nghe|Nghệ tươi|Kg|48
rieng|Riềng tươi|Kg|58
me|Me chín|Kg|54
que|Quế thanh|Gói|22
hoi|Hoa hồi|Gói|25
mam-ruoc|Mắm ruốc Huế|Hũ|32
mam-tom|Mắm tôm|Hũ|37
mam-nem|Mắm nêm|Chai|44
xi-dau|Nước tương|Chai|29
dau-hao|Dầu hào|Chai|42
dau-me|Dầu mè|Chai|68
giam|Giấm gạo|Chai|29
duong|Đường cát|Kg|29
duong-phen|Đường phèn|Kg|41
muoi|Muối hạt|Kg|19
dau-an|Dầu ăn|Chai|52
mat-ong|Mật ong|Chai|115
tuong-ot|Tương ớt|Chai|32
tuong-den|Tương đen|Chai|43
nuoc-mau|Nước màu dừa|Chai|29
ca-ri-bot|Bột cà ri|Gói|15
ngu-vi|Ngũ vị hương|Gói|12
sa-te|Sa tế|Hũ|28
chao|Chao trắng|Hũ|35
me-trang|Mè trắng|Kg|103
dau-phong|Đậu phộng|Kg|78
`],
  ['GH01', 'CAT06', `
gao|Gạo thơm|Kg|32
gao-tam|Gạo tấm|Kg|29
nep|Gạo nếp|Kg|44
gao-lut|Gạo lứt|Kg|43
bun|Bún tươi|Kg|26
pho|Bánh phở tươi|Kg|35
mi-trung|Mì trứng|Kg|55
mi-quang|Mì Quảng tươi|Kg|31
hu-tieu|Hủ tiếu tươi|Kg|29
mien|Miến dong|Kg|82
banh-canh|Bánh canh bột gạo|Kg|33
banh-trang|Bánh tráng cuốn|Gói|25
banh-mi|Bánh mì baguette|Ổ|8
banh-hoi|Bánh hỏi|Kg|37
bot-gao|Bột gạo|Kg|36
bot-nang|Bột năng|Kg|37
bot-mi|Bột mì đa dụng|Kg|38
bot-chien|Bột chiên giòn|Gói|18
dau-xanh|Đậu xanh cà vỏ|Kg|83
dau-den|Đậu đen|Kg|70
dau-do|Đậu đỏ|Kg|77
hat-sen|Hạt sen|Kg|136
yen-mach|Yến mạch cán|Kg|91
pasta|Mì spaghetti|Gói|36
rong-bien|Rong biển cuộn cơm|Gói|45
`],
  ['GH01', 'CAT07', `
bo-lat|Bơ lạt|Hộp|69
sua-tuoi|Sữa tươi không đường|Hộp|38
sua-dac|Sữa đặc|Lon|29
sua-chua|Sữa chua không đường|Hũ|8
pho-mai|Phô mai mozzarella|Gói|85
kem-tuoi|Kem tươi|Hộp|78
cot-dua|Nước cốt dừa|Lon|35
mayonnaise|Sốt mayonnaise|Chai|48
bot-rau-cau|Bột rau câu|Gói|15
la-dua|Lá dứa|Bó|9
hat-chia|Hạt chia|Gói|72
ca-phe|Cà phê rang xay|Gói|65
tra-den|Trà đen|Gói|39
cacao|Bột cacao|Gói|78
`],
];

const pantry = sections.flatMap(([stallId, categoryId, rows]) =>
  rows.trim().split('\n').map(row => {
    const [key, name, unit, price] = row.split('|');
    return { key, id: 'NLX-' + key, name, unit, stallId, categoryId, price: Number(price) * 1000 };
  }),
);

module.exports = { pantry };
