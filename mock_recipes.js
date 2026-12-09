// Stable recipe key | Vietnamese name | minutes | servings | ingredients | preparation
// A measure uses its sale unit unless a recipe unit is specified, such as 250 g.
const sections = [
  ['DM01', `
com-tam-suon|Cơm tấm sườn nướng|50|3|gao-tam:400 g,heo-suon:550 g,hanh-la:1,NL08:45 ml,mat-ong:20 ml,NL12:150 g|Nấu gạo tấm. Ướp sườn với nước mắm và mật ong rồi nướng chín, ăn với dưa leo và mỡ hành.
com-ga-hoi-an|Cơm gà Hội An|55|4|gao:420 g,ga-nguyen:1,nghe:15 g,hanh-tay:150 g,rau-ram:1,NL16:60 g|Luộc gà, nấu cơm bằng nước luộc cùng nghệ. Xé gà rồi trộn hành tây, rau răm và chanh, ăn với cơm.
com-chien-duong-chau|Cơm chiên Dương Châu|25|3|gao:320 g,NL10:2 quả,ca-rot:120 g,lap-xuong:120 g,dau-que:100 g,hanh-la:1|Nấu cơm, để nguội. Xào lạp xưởng và rau củ cắt hạt lựu, thêm trứng rồi đảo với cơm trên lửa lớn.
com-chien-ca-man|Cơm chiên cá mặn|25|2|gao:240 g,ca-nuc:200 g,NL10:2 quả,toi:15 g,hanh-la:1,NL08:15 ml|Rán và gỡ thịt cá, đảo với tỏi phi. Thêm trứng và cơm nguội, nêm nước mắm, rắc hành.
com-chien-hai-san|Cơm chiên hải sản|30|3|gao:320 g,tom-the:230 g,NL14:200 g,NL10:2 quả,ca-rot:100 g,hanh-la:1|Xào riêng tôm, mực và cà rốt. Đảo trứng với cơm nguội, trộn hải sản vào rồi rắc hành.
com-bo-sot-tieu|Cơm bò sốt tiêu đen|30|2|gao:240 g,bo-than:300 g,ot-chuong:160 g,hanh-tay:120 g,tieu:1,dau-hao:20 ml|Áp chảo thịt bò, xào hành và ớt chuông. Đảo nhanh với dầu hào, tiêu đen rồi chan lên cơm.
com-cuon-rong-bien|Cơm cuộn rong biển|35|3|gao:300 g,rong-bien:1,NL10:2 quả,NL12:100 g,ca-rot:100 g,cha-lua:180 g|Nấu cơm, chiên trứng và thái các nguyên liệu thành que. Trải cơm lên rong biển, thêm nhân rồi cuộn chặt.
com-ca-hoi-ap-chao|Cơm cá hồi áp chảo|30|2|gao:230 g,NL06:320 g,bong-cai:220 g,NL16:60 g,xi-dau:15 ml|Nấu cơm, hấp bông cải. Áp chảo cá hồi, nêm nước tương và chanh rồi dọn lên cơm.
com-ga-sot-nam|Cơm gà sốt nấm|35|2|gao:240 g,ga-uc:320 g,nam-mo:180 g,bo-lat:1,sua-tuoi:1|Nấu cơm. Áp chảo gà đến khi chín, xào nấm với bơ và thêm sữa để làm sốt, rưới lên gà.
com-suon-chua-ngot|Cơm sườn xào chua ngọt|40|3|gao:320 g,heo-suon:500 g,NL15:200 g,ot-chuong:160 g,giam:25 ml,duong:25 g|Chiên sơ sườn. Xào dứa và ớt chuông, thêm giấm, đường và sườn, rim đến khi sườn chín.
com-lut-uc-ga|Cơm gạo lứt ức gà|45|2|gao-lut:200 g,ga-uc:300 g,bong-cai:200 g,ca-rot:120 g,dau-me:10 ml|Nấu gạo lứt. Áp chảo gà, hấp rau củ và trộn chút dầu mè trước khi dọn.
com-rang-dua-bo|Cơm rang dưa bò|25|2|gao:240 g,bo-than:230 g,dua-cai:180 g,NL10:1 quả,hanh-la:1|Xào bò và dưa, để riêng. Chiên cơm với trứng, đảo bò và dưa trở lại rồi thêm hành.
xoi-man|Xôi mặn lạp xưởng|60|4|nep:500 g,lap-xuong:150 g,tom-kho:50 g,cha-lua:150 g,hanh-la:1|Ngâm và đồ nếp. Xào tôm khô cùng lạp xưởng, thái chả lụa rồi rải lên xôi.
xoi-dau-xanh|Xôi đậu xanh|55|4|nep:500 g,dau-xanh:180 g,cot-dua:1,muoi:5 g|Ngâm nếp và đậu, trộn đều với muối rồi hấp. Rưới ít cốt dừa khi xôi gần chín.
xoi-la-dua|Xôi lá dứa cốt dừa|55|4|nep:500 g,la-dua:1,cot-dua:1,duong:45 g,me-trang:25 g|Xay lá dứa lấy nước, ngâm nếp rồi hấp. Trộn cốt dừa và đường, rắc mè rang khi ăn.
chao-thit-bam|Cháo thịt bằm cà rốt|40|3|gao:180 g,heo-xay:230 g,ca-rot:120 g,hanh-la:1,NL08:10 ml|Ninh gạo thành cháo. Xào thịt bằm và cà rốt thái nhỏ, cho vào cháo nấu chín rồi rắc hành.
chao-ngheu|Cháo nghêu|45|3|gao:180 g,ngheu:800 g,gung:15 g,hanh-la:1,ngo-ri:1|Luộc nghêu, lọc nước và gỡ thịt. Dùng nước nghêu ninh cháo, sau đó thêm thịt nghêu, gừng và rau.
chao-ca-loc|Cháo cá lóc|45|3|gao:180 g,ca-loc:500 g,gung:15 g,tia-to:1,hanh-la:1|Luộc cá với gừng, gỡ sạch xương. Ninh cháo bằng nước cá đã lọc, thêm thịt cá và tía tô.
chao-suon|Cháo sườn|65|4|gao:220 g,heo-suon:520 g,hanh-tim:20 g,tieu:1,hanh-la:1|Hầm sườn, rửa gạo rồi ninh trong nước hầm. Nêm và thêm hành phi, tiêu trước khi ăn.
`],
  ['DM02', `
pho-ga|Phở gà|75|4|pho:720 g,ga-nguyen:1,gung:40 g,hanh-tay:180 g,ngo-ri:1,NL16:120 g|Luộc gà với gừng và hành, nêm nước dùng. Trụng bánh phở, xếp gà và rau rồi chan nước nóng.
pho-bo-tai|Phở bò tái|100|4|pho:740 g,xuong-bo:900 g,bo-than:350 g,que:1,hoi:1,gung:30 g|Ninh xương cùng gừng và gia vị rang. Trụng phở, thái bò mỏng và chan nước dùng sôi để thịt chín tới.
pho-bo-nam|Phở bò nạm|105|4|pho:740 g,xuong-bo:850 g,bo-nam:500 g,hanh-tay:200 g,hoi:1,ngo-ri:1|Ninh xương và nạm, vớt nạm khi mềm rồi thái lát. Trụng phở và chan nước dùng.
bun-rieu-cua|Bún riêu cua đồng|60|4|bun:800 g,cua-dong:450 g,ca-chua:360 g,dau-hu-chien:4,mam-tom:1,rau-om:1|Lọc cua đã xay rồi đun để riêu nổi. Xào cà chua, cho vào nước dùng, thêm đậu hũ chiên và nêm mắm.
bun-ca-loc|Bún cá lóc|50|3|bun:600 g,ca-loc:550 g,nghe:20 g,sa:60 g,bong-dien-dien:150 g,hanh-la:1|Luộc cá với sả, tách thịt và xào với nghệ. Nêm nước dùng, chan lên bún cùng cá và bông điên điển.
bun-ca-ngu|Bún cá ngừ|45|3|bun:620 g,ca-ngu:480 g,NL15:200 g,ca-chua:250 g,hanh-la:1,NL08:25 ml|Áp chảo cá, nấu dứa và cà chua thành nước dùng. Cho cá vào nấu chín rồi chan lên bún.
bun-mang-vit|Bún măng vịt|65|4|bun:800 g,vit:750 g,mang-tuoi:350 g,gung:30 g,rau-ram:1,NL08:30 ml|Luộc sơ măng rồi để ráo. Ninh vịt với gừng, thêm măng, nêm vừa ăn và dùng với bún.
bun-moc|Bún mọc|55|4|bun:800 g,heo-xay:370 g,moc-nhi:35 g,xuong-heo:700 g,cha-lua:180 g,hanh-la:1|Ninh xương. Trộn thịt xay với mộc nhĩ, viên mọc và thả vào nước dùng sôi, thêm bún và chả.
bun-bo-xao|Bún bò xào Nam Bộ|30|3|bun:600 g,bo-than:350 g,gia-do:140 g,xa-lach:1,dau-phong:60 g,NL08:35 ml|Xào nhanh bò đã ướp. Xếp bún, rau và giá, cho bò và đậu phộng rang rồi dùng với nước mắm pha.
bun-cha-ha-noi|Bún chả Hà Nội|55|4|bun:800 g,heo-bung:450 g,heo-xay:350 g,du-du-xanh:300 g,NL08:60 ml,xa-lach:1|Nướng thịt miếng và chả viên, pha nước mắm chua ngọt với đu đủ thái mỏng. Dùng cùng bún và rau.
bun-dau-mam-tom|Bún đậu mắm tôm|35|3|bun:650 g,dau-hu:6,heo-thun:300 g,cha-lua:180 g,mam-tom:1,NL12:150 g|Chiên đậu, luộc thịt và cắt bún miếng. Pha mắm tôm với tắc và đường nếu thích, ăn cùng rau.
bun-oc|Bún ốc cà chua|50|4|bun:760 g,oc-buou:550 g,ca-chua:350 g,dau-hu-chien:4,giam:35 ml,tia-to:1|Làm sạch và nấu chín ốc. Xào cà chua, nấu nước dùng có giấm rồi thêm đậu hũ và ốc.
bun-mam|Bún mắm|65|4|bun:800 g,mam-ruoc:1,ca-basa:350 g,tom-the:300 g,ca-tim:260 g,heo-bung:250 g|Lọc nước mắm ruốc đã đun. Nấu cùng sả, cho cá, tôm, cà tím và thịt vào chín rồi chan bún.
bun-thang|Bún thang|80|4|bun:800 g,ga-nguyen:1,NL10:3 quả,cha-lua:220 g,tom-kho:50 g,cu-cai:200 g|Ninh nước dùng gà với tôm khô. Thái gà, giò và trứng tráng thành sợi rồi bày trên bún.
mi-quang-ga|Mì Quảng gà|45|3|mi-quang:650 g,NL09:550 g,nghe:20 g,dau-phong:50 g,banh-trang:1,xa-lach:1|Ướp gà với nghệ rồi rim. Chan ít nước dùng đậm lên mì, dùng cùng rau, đậu phộng và bánh tráng.
mi-quang-tom-thit|Mì Quảng tôm thịt|45|3|mi-quang:650 g,tom-the:350 g,heo-bung:280 g,nghe:20 g,dau-phong:50 g,banh-trang:1|Rim thịt và tôm với nghệ, nêm đậm. Trụng mì, thêm nước rim và rắc đậu phộng rang.
hu-tieu-nam-vang|Hủ tiếu Nam Vang|65|4|hu-tieu:790 g,xuong-heo:700 g,heo-xay:270 g,tom-the:300 g,trung-cut:12 quả,gia-do:150 g|Ninh xương, chần tôm và luộc trứng cút. Trụng hủ tiếu, thêm thịt bằm đã xào rồi chan nước dùng.
hu-tieu-bo-kho|Hủ tiếu bò kho|80|4|hu-tieu:800 g,bo-bap:650 g,ca-rot:330 g,sa:70 g,ngu-vi:1,ca-chua:200 g|Ướp bò rồi hầm với sả và cà chua, thêm cà rốt gần cuối. Chan bò kho lên hủ tiếu.
banh-canh-cua|Bánh canh cua|55|4|banh-canh:790 g,cua:700 g,tom-the:300 g,bot-nang:40 g,hanh-la:1,ngo-ri:1|Nấu cua và gỡ thịt. Thêm tôm vào nước dùng, làm sánh bằng bột năng rồi chan lên bánh canh.
banh-canh-ca-loc|Bánh canh cá lóc|45|3|banh-canh:650 g,ca-loc:580 g,hanh-tim:30 g,hanh-la:1,NL08:25 ml|Luộc và gỡ cá, xào với hành tím. Nấu bánh canh cùng nước cá đã lọc rồi thêm cá và hành.
mien-ga|Miến gà|50|3|mien:300 g,NL09:600 g,moc-nhi:35 g,hanh-la:1,ngo-ri:1|Luộc gà và ngâm miến. Nấu mộc nhĩ trong nước luộc, trụng miến rồi thêm gà xé và rau.
mien-xao-cua|Miến xào cua|40|3|mien:300 g,cua:650 g,ca-rot:100 g,gia-do:120 g,hanh-tay:110 g,dau-hao:25 ml|Hấp và gỡ cua. Xào rau củ, thêm miến đã ngâm và dầu hào, cuối cùng đảo thịt cua.
mi-ga-tiem|Mì gà tiềm nấm|60|3|mi-trung:600 g,NL09:600 g,nam-huong:160 g,cai-thia:1,gung:25 g,xi-dau:20 ml|Ninh gà với nấm và gừng. Trụng mì, chần cải rồi chan nước dùng nóng.
mi-bo-sot-ca|Mì Ý bò bằm sốt cà chua|35|3|pasta:1,bo-xay:330 g,ca-chua:500 g,hanh-tay:140 g,toi:15 g,dau-an:15 ml|Luộc mì. Xào bò với hành tỏi, thêm cà chua và đun thành sốt rồi trộn cùng mì.
`],
  ['DM03', `
canh-chua-ca-loc-nam-bo|Canh chua cá lóc Nam Bộ|32|3|ca-loc:480 g,me:40 g,ca-chua:230 g,NL15:180 g,dau-bap:130 g,rau-om:1|Nấu nước me cùng dứa và cà chua, cho cá và đậu bắp vào chín, nêm nước mắm và rau om.
canh-chua-tom|Canh chua tôm|28|3|tom-the:340 g,me:35 g,ca-chua:220 g,gia-do:140 g,dau-bap:100 g,ngo-gai:1|Đun nước me và cà chua, cho tôm và đậu bắp. Tắt bếp sau khi tôm chín, thêm giá và ngò gai.
canh-chua-chay|Canh chua đậu hũ|25|3|dau-hu:4,me:35 g,NL15:190 g,ca-chua:230 g,dau-bap:120 g,rau-om:1|Nấu nước me với dứa và cà chua. Thêm đậu hũ và đậu bắp, nêm muối đường rồi cho rau om.
canh-kho-qua|Canh khổ qua nhồi thịt|45|3|kho-qua:430 g,heo-xay:260 g,moc-nhi:20 g,hanh-la:1,NL08:20 ml|Bỏ ruột khổ qua, nhồi thịt trộn mộc nhĩ. Ninh trong nước dùng đến khi thịt chín và khổ qua mềm.
canh-rau-ngot-thit|Canh rau ngót thịt bằm|20|3|rau-ngot:2,heo-xay:190 g,hanh-tim:20 g,NL08:12 ml|Xào thịt với hành tím, thêm nước rồi đun sôi. Cho rau ngót vào nấu vừa mềm và nêm.
canh-mong-toi-cua|Canh mồng tơi cua đồng|25|3|mong-toi:2,cua-dong:340 g,muop:220 g,muoi:4 g|Lọc cua rồi đun đến khi riêu nổi. Cho mướp và mồng tơi vào nấu, nêm muối.
canh-bau-tom|Canh bầu nấu tôm|20|3|bau:420 g,tom-dat:220 g,hanh-la:1,NL08:12 ml|Giã sơ tôm và xào cho thơm. Thêm nước, cho bầu thái lát vào nấu chín rồi rắc hành.
canh-bi-do-suon|Canh bí đỏ nấu sườn|45|3|bi-do:480 g,heo-suon:470 g,hanh-la:1,ngo-ri:1|Chần và hầm sườn. Thêm bí đỏ khi sườn gần mềm, nêm rồi rắc hành ngò.
canh-bi-xanh-tom-kho|Canh bí xanh tôm khô|25|3|bi-xanh:470 g,tom-kho:70 g,hanh-la:1,NL08:15 ml|Ngâm tôm khô rồi xào với hành, đun nước và cho bí xanh vào. Nấu chín và nêm lại.
canh-cai-thit-bo|Canh cải ngọt thịt bò|20|3|cai-ngot:2,bo-than:230 g,gung:12 g,NL08:12 ml|Đun sôi nước cùng gừng, cho cải thái khúc và bò thái mỏng. Nêm rồi tắt bếp khi bò chín.
canh-cai-chua-suon|Canh dưa cải chua nấu sườn|45|3|dua-cai:380 g,heo-suon:470 g,ca-chua:210 g,hanh-la:1|Hầm sườn, xào cà chua và dưa chua rồi cho vào nồi. Nêm lại sau khi dưa mềm.
canh-cu-sen|Canh củ sen hầm xương|65|4|sen:450 g,xuong-heo:750 g,ca-rot:180 g,ngo-ri:1,muoi:6 g|Chần xương và hầm. Thêm củ sen, cà rốt thái khoanh, nêm rồi hầm tới khi củ sen mềm.
canh-nam-dau-hu|Canh nấm đậu hũ non|25|3|dau-hu-non:2,nam-bao-ngu:200 g,nam-huong:100 g,hanh-la:1,xi-dau:12 ml|Nấu nấm trong nước, thêm đậu hũ non cắt miếng. Nêm nước tương và thêm hành lá.
sup-bap-ga|Súp bắp gà xé|40|4|ga-uc:340 g,bap-ngot:2,NL10:2 quả,bot-nang:35 g,ca-rot:100 g|Luộc và xé gà. Nấu bắp, cà rốt trong nước gà, thêm bột năng pha loãng và rót trứng đánh.
sup-bi-do|Súp bí đỏ kem tươi|35|3|bi-do:550 g,khoai-tay:210 g,hanh-tay:120 g,kem-tuoi:1,bo-lat:1|Xào hành với ít bơ, hầm bí và khoai đến mềm, xay mịn rồi hâm lại với kem tươi.
lau-thai|Lẩu Thái hải sản|55|4|NL14:450 g,tom-the:450 g,ngheu:600 g,NL15:280 g,sa:80 g,me:45 g,nam-kim-cham:2,bun:750 g|Nấu nước chua cay với sả, dứa và me. Nhúng lần lượt hải sản và nấm cho chín, dùng với bún.
lau-ca-keo|Lẩu cá kèo|45|4|ca-keo:700 g,me:45 g,ca-chua:320 g,rau-muong:2,bun:780 g,rau-om:1|Nấu nước me và cà chua. Cho cá kèo vào nấu chín, nhúng rau muống và dùng kèm bún.
lau-ga-nam|Lẩu gà nấm|55|4|ga-nguyen:1,nam-huong:200 g,nam-bao-ngu:200 g,nam-kim-cham:2,cai-thao:400 g,mi-trung:680 g|Ninh gà thành nước dùng. Nấu chín miếng gà, thêm nấm và cải rồi dùng với mì.
lau-vit-nau-chao|Lẩu vịt nấu chao|70|4|vit:850 g,khoai-lang:350 g,cot-dua:1,bun:750 g,rau-muong:2,chao:1|Ướp vịt với chao, xào săn và ninh. Thêm khoai cùng cốt dừa, ăn với rau muống và bún.
lau-bo-nhung-giam|Lẩu bò nhúng giấm|40|4|bo-than:720 g,giam:85 ml,dua-tuoi:2,hanh-tay:230 g,banh-trang:1,bun:750 g|Đun nước dừa, giấm và hành. Nhúng bò thái mỏng cho chín, cuốn bánh tráng với bún.
`],
  ['DM04', `
bo-xao-bong-cai|Bò xào bông cải|22|2|bo-than:280 g,bong-cai:300 g,toi:15 g,dau-hao:20 ml|Chần bông cải, xào bò nhanh trên lửa lớn rồi đảo bông cải với dầu hào.
bo-xao-nam|Bò xào nấm đùi gà|24|2|bo-than:280 g,nam-dui-ga:280 g,hanh-tay:120 g,dau-hao:20 ml|Xào bò riêng. Áp chảo nấm cắt lát rồi cho hành tây, bò và dầu hào vào đảo nhanh.
bo-xao-bong-thien-ly|Bò xào bông thiên lý|20|2|bo-than:280 g,bong-thien-ly:230 g,toi:15 g,xi-dau:15 ml|Xào bò đã ướp cho vừa chín, trút ra. Xào bông thiên lý với tỏi rồi đảo bò trở lại.
bo-xao-ot-chuong|Bò xào ớt chuông|24|2|bo-than:300 g,ot-chuong:300 g,hanh-tay:110 g,gung:12 g,dau-hao:20 ml|Thái thịt mỏng, xào nhanh với gừng. Đảo riêng ớt và hành, trộn bò cùng dầu hào.
ga-xao-gung|Gà xào gừng|25|3|NL09:550 g,gung:55 g,hanh-tay:140 g,NL08:25 ml,hanh-la:1|Phi gừng thơm, đảo gà đến chín. Cho hành tây và nước mắm, rắc hành lá.
ga-xao-ca-ri|Gà xào cà ri|35|3|ga-uc:450 g,ca-ri-bot:1,khoai-tay:250 g,hanh-tay:150 g,cot-dua:1|Xào gà với hành và bột cà ri, cho khoai chín sơ. Thêm cốt dừa, đun đến khi gà và khoai chín.
ga-chien-nuoc-mam|Cánh gà chiên nước mắm|38|3|ga-canh:630 g,NL08:35 ml,duong:25 g,toi:20 g,ot:10 g|Chiên cánh gà đến chín. Nấu nước mắm, đường và tỏi rồi áo sốt lên gà.
ga-chien-gion|Gà chiên giòn|40|3|NL09:620 g,bot-chien:1,NL10:1 quả,dau-an:1,tuong-ot:30 ml|Lăn gà qua trứng và bột. Chiên đến khi phần thịt chín kỹ và lớp vỏ vàng giòn.
ga-rang-muoi|Gà rang muối|40|3|ga-canh:650 g,sa:80 g,bot-chien:1,muoi:7 g,dau-xanh:50 g|Chiên gà tẩm bột, chiên sả sợi riêng. Rang rồi xay đậu với muối, xóc đều với gà.
muc-xao-dua|Mực xào dứa|25|3|NL14:490 g,NL15:250 g,hanh-tay:140 g,ot-chuong:140 g,hanh-la:1|Xào nhanh mực để ráo nước. Đảo dứa, hành và ớt, rồi cho mực vào xào đến chín.
muc-xao-sa-te|Mực xào sa tế|25|3|muc-la:450 g,sa-te:1,sa:55 g,toi:15 g,hanh-tay:110 g|Phi sả tỏi với chút sa tế, cho mực cắt miếng vào xào nhanh rồi thêm hành tây.
muc-chien-gion|Mực chiên giòn|30|3|NL14:500 g,bot-chien:1,NL10:1 quả,NL16:60 g,dau-an:1|Thấm khô mực khoanh, lăn qua trứng và bột rồi chiên vàng. Dùng cùng chanh.
tom-rang-muoi|Tôm rang muối|27|3|tom-the:520 g,sa:70 g,muoi:8 g,bot-chien:1,dau-an:1|Lăn tôm qua ít bột, chiên chín. Xóc với sả chiên và muối rang, dùng nóng.
tom-xao-bap-non|Tôm xào bắp non|23|3|tom-the:360 g,bap-non:200 g,ca-rot:130 g,dau-que:110 g,dau-hao:20 ml|Chần rau củ, đảo tôm tới khi chín. Cho rau củ vào xào cùng dầu hào.
ca-basa-chien-sa|Cá basa chiên sả|28|3|ca-basa:510 g,sa:60 g,ot:15 g,nghe:15 g,dau-an:1|Ướp cá với sả, ớt và nghệ, sau đó áp chảo chín vàng hai mặt.
ca-dieu-hong-chien-xu|Cá diêu hồng chiên xù|35|3|ca-dieu-hong:700 g,bot-chien:1,dau-an:1,NL16:120 g,NL08:30 ml|Làm khô cá, áo một lớp bột mỏng và chiên tới khi chín, dùng với nước mắm chanh.
ca-com-chien-toi|Cá cơm chiên tỏi|24|3|ca-com:430 g,bot-chien:1,toi:22 g,NL08:18 ml,duong:15 g|Chiên cá tẩm bột đến giòn, xóc nhanh với tỏi phi và sốt nước mắm đường.
bap-xao-tom-kho|Bắp xào tôm khô|23|3|bap-ngot:3,tom-kho:65 g,bo-lat:1,hanh-la:1|Tách hạt bắp rồi luộc sơ. Xào tôm khô với bơ, thêm bắp và hành, đảo tới khi bắp mềm.
dau-que-xao-thit|Đậu que xào thịt heo|22|3|dau-que:370 g,heo-nac:290 g,toi:15 g,dau-hao:20 ml|Chần đậu que, xào thịt thái mỏng với tỏi. Thêm đậu và dầu hào, đảo đến khi thịt chín.
trung-chien-thit|Trứng chiên thịt bằm|17|2|NL10:3 quả,heo-xay:170 g,hanh-la:1,NL08:10 ml|Xào thịt bằm cho chín, trộn với trứng đánh và hành rồi chiên lửa vừa đến khi mặt trứng đông.
trung-chien-ca-chua|Trứng xào cà chua|15|2|NL10:3 quả,ca-chua:220 g,hanh-la:1,dau-an:20 ml|Chiên trứng vừa đông rồi để riêng. Xào cà chua mềm, cho trứng trở lại và thêm hành.
nam-bao-ngu-chien|Nấm bào ngư chiên giòn|25|3|nam-bao-ngu:350 g,bot-chien:1,dau-an:1,tuong-ot:25 ml|Thấm khô nấm xé, áo bột pha loãng rồi chiên giòn. Dùng với tương ớt.
banh-xeo|Bánh xèo tôm thịt|50|4|bot-gao:300 g,nghe:12 g,cot-dua:1,tom-the:310 g,heo-bung:270 g,gia-do:230 g,xa-lach:2|Pha bột với nghệ và cốt dừa. Xào nhân tôm thịt, đổ bánh mỏng, thêm giá rồi gập giòn.
banh-khot|Bánh khọt tôm|45|4|bot-gao:280 g,bot-nang:40 g,cot-dua:1,nghe:10 g,tom-the:430 g,hanh-la:1|Pha bột và làm nóng khuôn. Đổ từng ô, thêm tôm, đậy nắp đến chín rồi rắc hành.
cha-gio-thit|Chả giò thịt rau củ|55|4|banh-trang:1,heo-xay:430 g,ca-rot:140 g,su-hao:210 g,moc-nhi:35 g,dau-an:1|Trộn nhân thịt với rau và mộc nhĩ, cuốn chặt trong bánh tráng rồi chiên chín vàng.
`],
  ['DM05', `
goi-ngo-sen-tom-thit|Gỏi ngó sen tôm thịt|40|4|ngo-sen:430 g,tom-the:370 g,heo-bung:240 g,ca-rot:130 g,rau-ram:1,NL08:40 ml|Luộc tôm và thịt, để nguội và thái mỏng. Trộn ngó sen, cà rốt và rau răm với nước mắm pha.
goi-xoai-tom-kho|Gỏi xoài xanh tôm khô|23|3|xoai-xanh:460 g,tom-kho:95 g,rau-ram:1,dau-phong:50 g,NL08:25 ml|Bào xoài, ngâm và xào tôm khô. Trộn chua ngọt rồi rắc rau răm và đậu phộng.
goi-xoai-ca-com|Gỏi xoài cá cơm giòn|26|3|xoai-xanh:420 g,ca-com:240 g,rau-ram:1,NL16:60 g,NL08:25 ml|Chiên cá cơm giòn. Bào xoài rồi trộn với chanh, nước mắm và rau; rắc cá lên cuối cùng.
goi-du-du-tai-heo|Gỏi đu đủ tai heo|45|4|du-du-xanh:520 g,heo-tai:400 g,ca-rot:140 g,rau-ram:1,NL08:35 ml|Luộc tai heo và thái mỏng. Bào đu đủ, cà rốt rồi bóp ráo, trộn cùng tai và nước mắm pha.
goi-ga-rau-ram|Gỏi gà rau răm hành tây|32|3|NL09:540 g,hanh-tay:210 g,rau-ram:1,NL16:120 g,NL08:30 ml|Luộc và xé gà. Ngâm hành tây thái sợi trong nước lạnh, trộn gà với rau răm và nước mắm chanh.
goi-bap-cai-tim|Gỏi bắp cải tím|20|3|bap-cai-tim:330 g,ca-rot:100 g,NL12:135 g,giam:30 ml,dau-me:15 ml|Bào rau củ, trộn giấm và dầu mè. Để thấm vài phút rồi dùng lạnh.
goi-dua-leo-tom|Gỏi dưa leo tôm tươi|24|3|NL12:420 g,tom-the:300 g,ca-rot:100 g,NL16:60 g,rau-ram:1|Luộc tôm, chẻ đôi. Thái dưa leo và cà rốt, trộn với tôm, chanh và rau răm.
goi-buoi-tom|Gỏi bưởi tôm|25|3|buoi:1,tom-the:320 g,rau-ram:1,dau-phong:45 g,NL08:25 ml|Tách múi bưởi, luộc tôm rồi trộn mắm pha. Rắc rau răm và đậu phộng rang.
goi-hai-san|Gỏi hải sản chua cay|35|4|NL14:350 g,tom-the:350 g,hanh-tay:155 g,NL12:170 g,NL16:120 g,ot:12 g|Luộc tôm và mực, để nguội. Trộn với hành, dưa leo và sốt chanh ớt.
goi-cuon|Gỏi cuốn tôm thịt|40|4|banh-trang:1,bun:470 g,tom-the:380 g,heo-bung:260 g,xa-lach:2,tuong-den:1|Luộc tôm, thịt rồi thái mỏng. Cuốn cùng bún và rau trong bánh tráng, chấm tương.
goi-cuon-chay|Gỏi cuốn chay nấm đậu hũ|28|3|banh-trang:1,bun:330 g,dau-hu-chien:4,nam-dui-ga:230 g,xa-lach:1,NL12:130 g|Xào nấm, thái đậu hũ sợi rồi cuốn với bún, rau và dưa leo.
salad-bo-ca-chua|Salad bơ cà chua bi|15|2|bo:260 g,NL04:180 g,xa-lach:1,NL16:60 g,dau-me:12 ml|Cắt bơ và cà chua, trộn nhẹ với xà lách, chanh và dầu mè.
salad-ga-sua-chua|Salad ức gà sốt sữa chua|28|2|ga-uc:300 g,xa-lach:1,NL12:150 g,sua-chua:1,NL16:60 g|Áp chảo gà chín rồi thái lát. Trộn rau với sữa chua và chanh, bày gà lên trên.
salad-khoai-tay|Salad khoai tây và trứng|28|3|khoai-tay:430 g,NL10:3 quả,ca-rot:120 g,mayonnaise:45 ml,hanh-tay:70 g|Luộc khoai, cà rốt và trứng. Để ráo, cắt vừa ăn rồi trộn với mayonnaise và hành tây.
salad-ca-ngu|Salad cá ngừ áp chảo|23|2|ca-ngu:260 g,xa-lach:1,NL04:160 g,NL12:130 g,NL16:60 g|Áp chảo cá ngừ đến độ chín phù hợp, thái lát. Trộn rau với chanh, đặt cá lên trên.
salad-dua-hau|Salad dưa hấu dưa leo|14|2|dua-hau:390 g,NL12:210 g,NL16:60 g,dau-me:8 ml|Cắt dưa hấu và dưa leo thành khối, trộn chanh và dầu mè rồi dùng lạnh.
`],
  ['DM06', `
thit-kho-tau|Thịt kho tàu trứng vịt|75|4|heo-bung:650 g,trung-vit:4 quả,dua-tuoi:1,NL08:45 ml,nuoc-mau:20 ml|Luộc và bóc trứng. Ướp, áp chảo thịt rồi kho với nước dừa, thêm trứng khi thịt bắt đầu mềm.
thit-kho-tieu|Thịt heo kho tiêu|42|3|heo-nac:480 g,tieu:1,NL08:30 ml,nuoc-mau:15 ml,hanh-tim:30 g|Ướp thịt với tiêu, hành tím và nước mắm. Đảo săn, thêm nước và kho đến khi còn ít sốt.
thit-rim-tom|Thịt ba chỉ rim tôm đất|35|3|heo-bung:320 g,tom-dat:330 g,NL08:30 ml,duong:20 g,toi:18 g|Xào thịt cho ra bớt mỡ, thêm tôm và tỏi. Rim nước mắm đường tới khi tôm thịt chín.
suon-kho-dua|Sườn kho dứa|52|3|heo-suon:580 g,NL15:250 g,NL08:35 ml,hanh-tim:30 g,nuoc-mau:15 ml|Chần và ướp sườn, kho nhỏ lửa. Thêm dứa ở cuối để dứa còn nguyên miếng.
suon-nuong-mat-ong|Sườn nướng mật ong|65|4|heo-suon:800 g,mat-ong:35 ml,toi:25 g,xi-dau:35 ml,NL16:60 g|Ướp sườn với mật ong, tỏi và nước tương. Nướng đến chín, trở mặt và phết sốt trong lúc nướng.
bo-kho|Bò kho cà rốt|85|4|bo-bap:650 g,ca-rot:400 g,sa:70 g,que:1,ca-chua:240 g,banh-mi:4|Xào săn bò đã ướp rồi hầm cùng sả, quế và cà chua. Thêm cà rốt và dùng với bánh mì.
bo-ham-tieu-xanh|Bắp bò hầm tiêu đen|85|4|bo-bap:740 g,tieu:1,ca-rot:250 g,khoai-tay:350 g,hanh-tay:180 g|Áp chảo bò, hầm với hành và tiêu, thêm khoai và cà rốt khi bò gần mềm.
bo-nuong-la-lot|Bò nướng lá lốt|43|3|bo-xay:460 g,la-lot:2,hanh-tim:30 g,dau-phong:45 g,NL08:25 ml|Ướp bò xay, cuốn từng phần trong lá lốt và nướng chín. Rắc đậu phộng khi ăn.
ga-kho-gung|Gà kho gừng|45|3|NL09:650 g,gung:70 g,NL08:38 ml,nuoc-mau:15 ml,hanh-la:1|Ướp và xào săn gà với gừng, kho lửa nhỏ tới khi gà chín và sốt thu lại.
ga-nuong-mat-ong|Gà nướng mật ong|60|4|ga-canh:850 g,mat-ong:40 ml,toi:30 g,xi-dau:35 ml,NL16:60 g|Ướp cánh gà, nướng tới khi chín kỹ và quét mật ong gần cuối để không cháy.
ga-hap-hanh|Gà hấp hành gừng|55|4|ga-nguyen:1,hanh-la:3,gung:55 g,muoi:8 g|Ướp gà với muối, đặt hành gừng dưới và trong bụng gà, hấp đến khi chín kỹ.
vit-om-sau|Vịt om sấu|70|4|vit:850 g,sau:250 g,khoai-lang:320 g,sa:75 g,gung:35 g,bun:700 g|Xào săn vịt với sả gừng, om cùng sấu và thêm khoai sau. Dùng với bún.
vit-nuong-ngu-vi|Vịt nướng ngũ vị|65|4|vit:900 g,ngu-vi:1,mat-ong:38 ml,gung:30 g,xi-dau:35 ml|Ướp vịt với ngũ vị và gừng. Nướng đến khi thịt chín, quét mật ong vào cuối.
ca-loc-kho-to|Cá lóc kho tộ|50|3|ca-loc:640 g,NL08:35 ml,nuoc-mau:20 ml,tieu:1,hanh-tim:35 g|Ướp cá với nước mắm, nước màu và tiêu. Kho nhỏ lửa để cá thấm, hạn chế trở cá.
ca-nuc-kho-dua|Cá nục kho dứa|55|3|ca-nuc:640 g,NL15:290 g,ca-chua:210 g,NL08:35 ml,ot:12 g|Chiên sơ cá, xếp dứa và cà chua vào nồi rồi kho cùng cá đến khi nước sánh.
ca-ngu-kho-tieu|Cá ngừ kho tiêu|45|3|ca-ngu:520 g,tieu:1,NL08:35 ml,hanh-tim:30 g,nuoc-mau:15 ml|Áp chảo cá, thêm nước mắm, tiêu và nước màu rồi kho lửa nhỏ đến khi thấm.
ca-chim-hap-gung|Cá chim hấp gừng|35|3|ca-chim:650 g,gung:45 g,hanh-la:2,xi-dau:30 ml,ot:10 g|Khứa cá, đặt gừng lên trên và hấp chín. Rưới nước tương, thêm hành và ớt.
ca-dieu-hong-hap-xi-dau|Cá diêu hồng hấp xì dầu|40|4|ca-dieu-hong:750 g,xi-dau:45 ml,gung:38 g,hanh-la:2,hanh-tay:150 g|Hấp cá cùng gừng và hành tây. Nêm nước tương, hấp thêm ít phút rồi rắc hành.
tom-hap-sa|Tôm hấp sả|22|3|tom-the:650 g,sa:90 g,NL16:60 g,muoi:5 g|Lót sả đập dập, hấp tôm tới khi chín đều, ăn với muối chanh.
ngheu-hap-sa|Nghêu hấp sả|24|3|ngheu:950 g,sa:100 g,ot:15 g,NL16:60 g|Chà và ngâm nghêu cho sạch. Hấp với sả, bỏ con không mở vỏ và dùng nước hấp nóng.
muc-hap-gung|Mực hấp gừng|23|3|NL14:570 g,gung:45 g,hanh-la:2,NL08:26 ml,NL16:60 g|Hấp mực với gừng tới khi chín. Thêm hành và dùng với nước mắm chanh gừng.
bach-tuoc-nuong-sa-te|Bạch tuộc nướng sa tế|42|3|bach-tuoc:620 g,sa-te:1,toi:25 g,NL16:60 g,mat-ong:15 ml|Làm sạch bạch tuộc, ướp sa tế và tỏi rồi nướng chín, vắt chanh khi dọn.
hau-nuong-mo-hanh|Hàu nướng mỡ hành|26|3|hau:480 g,hanh-la:3,dau-phong:60 g,dau-an:35 ml|Nướng hàu chín kỹ, rưới dầu nóng lên hành thái rồi cho lên hàu cùng đậu phộng rang.
cua-rang-me|Cua rang me|45|4|cua:1000 g,me:70 g,toi:25 g,duong:50 g,NL08:35 ml,bot-nang:25 g|Cắt cua và xào chín. Đun me đường tới sánh rồi đảo cua với sốt và tỏi.
so-huyet-rang-toi|Sò huyết rang tỏi|28|3|so-huyet:770 g,toi:40 g,bo-lat:1,NL16:60 g|Làm sạch và nấu sò chín kỹ. Phi tỏi với bơ rồi xóc sò cùng sốt, thêm chanh.
`],
  ['DM07', `
che-dau-den|Chè đậu đen cốt dừa|65|4|dau-den:260 g,duong-phen:145 g,cot-dua:1,la-dua:1|Ngâm và ninh đậu mềm. Thêm đường, nấu cốt dừa với lá dứa riêng rồi rưới khi ăn.
che-dau-xanh|Chè đậu xanh cốt dừa|50|4|dau-xanh:220 g,bot-nang:45 g,cot-dua:1,duong:120 g,la-dua:1|Nấu đậu xanh mềm, làm sánh nhẹ bằng bột năng pha loãng, thêm đường và dùng kèm cốt dừa.
che-hat-sen|Chè hạt sen nhãn|55|4|hat-sen:240 g,nhan:420 g,duong-phen:130 g,la-dua:1|Nấu hạt sen tới mềm, cho đường phèn và lá dứa. Thêm nhãn đã bỏ hạt gần cuối.
che-chuoi|Chè chuối cốt dừa|35|4|chuoi:540 g,cot-dua:1,bot-nang:30 g,duong:80 g,dau-phong:45 g|Nấu chuối với cốt dừa, làm sánh nhẹ bằng bột năng rồi rắc đậu phộng.
che-khoai-lang|Chè khoai lang cốt dừa|38|4|khoai-lang:520 g,cot-dua:1,duong-phen:120 g,la-dua:1|Hấp khoai chín, nấu nhanh với nước đường và lá dứa rồi thêm cốt dừa.
che-dau-do|Chè đậu đỏ|70|4|dau-do:260 g,duong-phen:140 g,cot-dua:1,muoi:3 g|Ngâm và hầm đậu đến mềm, thêm đường sau cùng rồi dọn với nước cốt dừa.
tao-pho|Tào phớ gừng|20|3|dau-hu-non:3,gung:35 g,duong-phen:90 g|Nấu siro đường phèn với gừng, múc đậu hũ non vào bát rồi chan siro ấm.
banh-flan|Bánh flan caramel|55|5|NL10:5 quả,sua-tuoi:1,sua-dac:1,duong:90 g|Thắng caramel, lọc hỗn hợp trứng sữa rồi rót khuôn. Hấp hoặc nướng cách thủy cho mặt flan vừa đông.
banh-chuoi-hap|Bánh chuối hấp|45|4|chuoi:550 g,bot-nang:140 g,cot-dua:1,duong:75 g,me-trang:25 g|Trộn chuối với bột năng, đường và nước, hấp chín rồi dùng cùng cốt dừa và mè rang.
banh-chuoi-nuong|Bánh chuối nướng|70|5|chuoi:700 g,bot-mi:200 g,NL10:3 quả,bo-lat:1,duong:100 g|Nghiền chuối, trộn trứng, bơ và bột. Đổ khuôn rồi nướng tới khi ruột bánh chín.
banh-bo-la-dua|Bánh bò lá dứa|55|4|bot-nang:220 g,cot-dua:1,NL10:5 quả,la-dua:1,duong:105 g|Trộn bột năng với trứng, cốt dừa và nước lá dứa. Lọc bột vào khuôn nóng rồi nướng chín.
rau-cau-dua|Rau câu dừa|25|4|bot-rau-cau:1,dua-tuoi:2,cot-dua:1,duong:70 g|Đun bột rau câu với nước dừa và đường. Đổ một lớp rau câu trong, thêm lớp cốt dừa rồi làm lạnh.
rau-cau-ca-phe|Rau câu cà phê sữa|25|4|bot-rau-cau:1,ca-phe:1,sua-dac:1,duong:55 g|Đun rau câu, chia phần cà phê và phần sữa. Rót xen kẽ khi mỗi lớp vừa se mặt rồi làm lạnh.
sinh-to-bo|Sinh tố bơ|10|2|bo:350 g,sua-tuoi:1,sua-dac:1|Xay bơ với một phần sữa tươi, thêm sữa đặc vừa vị và đá.
sinh-to-xoai|Sinh tố xoài sữa chua|10|2|NL07:370 g,sua-chua:2,sua-tuoi:1|Xay xoài chín với sữa chua và ít sữa tươi, thêm đá rồi dùng lạnh.
sinh-to-dau|Sinh tố dâu sữa chua|10|2|dau-tay:330 g,sua-chua:2,sua-tuoi:1|Rửa và bỏ cuống dâu, xay với sữa chua và sữa tươi tới mịn.
sua-chua-trai-cay|Sữa chua trái cây|12|3|sua-chua:3,thanh-long:220 g,nho:140 g,NL07:200 g,hat-chia:1|Cắt trái cây vừa ăn, chia vào ly rồi thêm sữa chua và một ít hạt chia.
tra-tac|Trà tắc|15|3|tra-den:1,tac:250 g,duong:65 g|Ủ trà, pha đường khi trà còn ấm. Vắt tắc sau khi trà nguội, thêm đá.
nuoc-chanh-day|Nước chanh dây|12|3|chanh-day:430 g,duong:80 g|Lọc hoặc giữ hạt chanh dây tùy thích, khuấy với đường và nước lạnh rồi thêm đá.
nuoc-ep-oi|Nước ép ổi|12|2|oi:550 g,NL16:60 g|Rửa và cắt ổi, ép lấy nước rồi thêm một ít nước chanh.
nuoc-ep-dua-hau|Nước ép dưa hấu|10|2|dua-hau:700 g,NL16:60 g|Bỏ vỏ và hạt, ép dưa hấu hoặc xay rồi lọc, thêm chanh và dùng lạnh.
ca-phe-sua-da|Cà phê sữa đá|15|2|ca-phe:1,sua-dac:1|Pha cà phê bằng phin, khuấy với lượng sữa đặc vừa khẩu vị rồi rót lên đá.
cacao-sua-nong|Ca cao sữa nóng|10|2|cacao:1,sua-tuoi:1,sua-dac:1|Hòa ca cao với ít nước nóng, thêm sữa tươi đã làm nóng và sữa đặc, khuấy mịn.
`],
  ['DM08', `
dau-hu-sot-ca|Đậu hũ sốt cà chua|28|3|dau-hu:5,ca-chua:420 g,hanh-la:1,xi-dau:22 ml|Chiên sơ đậu hũ. Xào cà chua thành sốt, nêm nước tương rồi cho đậu vào rim.
dau-hu-kho-nam|Đậu hũ kho nấm rơm|34|3|dau-hu-chien:5,nam-rom:360 g,xi-dau:30 ml,hanh-tim:25 g,nuoc-mau:15 ml|Xào nấm với hành tím, thêm đậu hũ và nước tương, kho nhẹ để nấm và đậu thấm.
dau-hu-chien-sa|Đậu hũ chiên sả ớt|25|3|dau-hu:5,sa:75 g,ot:15 g,dau-an:1,xi-dau:20 ml|Chiên đậu đến vàng. Xào sả ớt rồi xóc cùng đậu hũ và chút nước tương.
dau-hu-non-hap-nam|Đậu hũ non hấp nấm hương|26|3|dau-hu-non:2,nam-huong:170 g,xi-dau:24 ml,gung:15 g,hanh-la:1|Đặt nấm và gừng lên đậu hũ non, hấp nóng. Rưới nước tương và rắc hành.
ca-tim-nuong-mo-hanh|Cà tím nướng mỡ hành|32|3|ca-tim:530 g,hanh-la:3,dau-an:30 ml,xi-dau:25 ml,dau-phong:45 g|Nướng cà nguyên quả tới mềm, bóc vỏ và chan dầu hành, nước tương, thêm đậu phộng.
ca-tim-kho-sa|Cà tím kho sả|27|3|ca-tim:490 g,sa:75 g,ot:12 g,xi-dau:27 ml,duong:18 g|Áp chảo cà tím, phi sả ớt rồi kho cà với nước tương và đường cho thấm.
bi-do-kho-dau|Bí đỏ kho đậu hũ|32|3|bi-do:440 g,dau-hu:4,xi-dau:27 ml,gung:14 g,me-trang:25 g|Kho bí đỏ với gừng và nước tương. Thêm đậu hũ gần cuối, rắc mè khi dọn.
bong-cai-xao-nam|Bông cải xào nấm|21|3|bong-cai:300 g,sup-lo:240 g,nam-mo:180 g,toi:15 g,xi-dau:18 ml|Chần bông cải. Xào tỏi với nấm, cho rau vào đảo với nước tương rồi dọn ngay.
cai-thao-cuon-nam|Cải thảo cuộn nấm hấp|36|3|cai-thao:520 g,nam-bao-ngu:250 g,dau-hu:3,ca-rot:130 g,xi-dau:20 ml|Chần lá cải. Cuốn nấm xào, đậu hũ và cà rốt trong lá rồi hấp nóng, dùng với nước tương.
mien-xao-chay|Miến dong xào rau củ|29|3|mien:290 g,ca-rot:160 g,bap-cai:220 g,nam-huong:150 g,dau-hu-chien:3,xi-dau:25 ml|Ngâm miến mềm, xào rau, nấm và đậu hũ. Cho miến vào đảo, nêm nước tương.
mi-quang-chay|Mì Quảng chay|42|3|mi-quang:650 g,dau-hu-chien:5,nam-rom:270 g,nghe:18 g,dau-phong:60 g,banh-trang:1|Xào nấm và đậu hũ với nghệ, thêm nước nấu đậm vị. Chan lên mì, rắc đậu phộng và dùng với bánh tráng.
bun-rieu-chay|Bún riêu chay|45|4|bun:760 g,dau-hu-non:2,dau-hu-chien:4,ca-chua:430 g,nam-rom:270 g,me:32 g|Nấu cà chua, me và nấm làm nước dùng. Dằm một ít đậu hũ non, thêm đậu chiên rồi chan bún.
chao-nam-hat-sen|Cháo nấm hạt sen|48|3|gao:185 g,hat-sen:180 g,nam-huong:160 g,ca-rot:110 g,hanh-la:1|Ninh gạo và hạt sen, thêm nấm cùng cà rốt đã xào. Nêm rồi rắc hành.
com-lut-nam|Cơm gạo lứt nấm nướng|50|2|gao-lut:210 g,nam-dui-ga:300 g,bong-cai:200 g,xi-dau:20 ml,dau-me:12 ml|Nấu gạo lứt. Ướp nấm với nước tương và dầu mè rồi áp chảo, dùng cùng bông cải hấp.
`],
];

const existingIngredients = { 'cai-thia': 'NL11', 'rau-muong': 'NL03' };
const recipes = sections.flatMap(([category, rows]) => rows.trim().split('\n').map(row => {
  const [key, name, minutes, servings, measures, directions] = row.split('|');
  const ingredients = measures.split(',').map(entry => {
    const [reference, value] = entry.split(':');
    const [amount, ...unit] = value.split(' ');
    const id = reference.startsWith('NL') ? reference : existingIngredients[reference] || 'NLX-' + reference;
    return [id, Number(amount), unit.join(' ')];
  });
  return { id: 'MAX-' + key, name, category, minutes: Number(minutes), servings: Number(servings), ingredients, directions };
}));

module.exports = { recipes };
