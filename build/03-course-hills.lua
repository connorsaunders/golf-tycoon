-- Hilly run-down 9-hole course. Paste into the Studio Command Bar while the game is stopped. SAVE FIRST.
-- Layout: (c) OpenStreetMap contributors, ODbL (openstreetmap.org/copyright). Elevation: USGS 3DEP/NED.
local FAIRWAYS = {{{292,222,297,220,305,220,313,223,321,228,397,363,406,387,402,407,397,411,382,413,373,412,363,403,345,376,280,247,278,241,282,226}},{{-244,20,-222,62,-224,73,-242,90,-252,91,-256,86,-280,43,-291,35,-295,29,-296,21,-292,12,-283,4,-273,0,-257,6},{-281,11,-273,8,-260,10,-251,20,-248,32,-249,42,-256,49,-270,50,-286,28,-287,18}},{{-141,-23,-125,-25,-123,-23,-122,-18,-125,-14,-142,-11,-156,-4,-171,-1,-178,-2,-183,-7,-187,-15,-189,-26,-187,-34,-184,-39,-171,-42,-165,-40,-154,-29},{-164,-4,-145,-12,-144,-17,-148,-24,-156,-27,-165,-36,-174,-37,-184,-32,-185,-23,-184,-13,-177,-5,-171,-4}},{{-85,-117,-66,-120,-32,-120,-4,-115,25,-103,50,-84,91,-57,97,-59,106,-56,115,-44,115,-27,121,-21,129,-19,140,-22,153,-38,152,-55,136,-76,80,-117,31,-146,7,-158,-23,-164,-55,-161,-87,-154,-106,-136,-105,-127,-97,-119},{128,-22,138,-27,149,-39,149,-54,137,-62,123,-61,116,-50,119,-31}},{{354,617,359,616,397,569,407,548,410,536,414,532,428,528,447,515,457,511,486,505,490,499,483,477,470,460,455,461,437,472,420,487,326,598,325,603,327,608,332,613,347,619},{403,536,427,522,428,516,425,507,418,502,409,503,392,521,390,529,392,534,395,537}},{{295,687,304,686,311,683,324,671,335,657,343,654,357,659,360,665,355,672,343,676,338,684,331,706,315,707,300,717,291,717,283,710,281,701,285,691},{291,693,315,687,324,679,331,681,333,686,328,702,323,704,315,705,309,707,301,714,297,714,289,712,286,706,286,699}},{{193,816,200,806,226,795,243,797,192,863,189,886,179,904,166,910,154,910,145,905,141,899,140,888,151,870,164,866,174,868,181,865,184,857,176,851,178,842},{158,872,167,873,179,875,182,880,181,894,167,906,157,908,147,903,143,896,145,885,150,876}},{{-93,677,-103,689,-116,691,-146,703,-149,707,-149,717,-139,723,-111,729,-98,725,-80,715,-66,711,-58,706,-52,700,-50,691,-52,682,-58,674,-71,670,-82,671},{-92,680,-83,676,-71,675,-57,683,-56,695,-64,704,-84,709,-92,706,-96,699,-98,690}},{{-76,441,-71,438,-67,431,-69,420,-85,387,-91,370,-97,362,-106,358,-116,359,-123,364,-126,372,-126,380,-112,410,-107,428,-95,445,-82,444},{-110,365,-105,365,-97,370,-90,387,-91,396,-95,404,-108,406,-114,396,-120,379,-119,369}},{{97,696,-58,841,-151,802,-245,739,-261,765,-165,828,-46,869,117,718}}}
local GREENS = {{{465,553,476,534,485,531,495,533,502,541,503,551,494,567,484,573,475,573,468,568,465,562}},{{291,693,298,691,306,690,315,687,319,683,324,679,331,681,333,686,328,702,323,704,315,705,309,707,301,714,297,714,289,712,286,706,286,699}},{{158,872,167,873,179,875,182,880,181,894,167,906,157,908,147,903,143,896,145,885,150,876}},{{403,536,427,522,428,516,425,507,418,502,409,503,392,521,390,529,392,534,395,537}},{{-243,768,-238,766,-237,759,-239,745,-246,737,-264,725,-270,726,-274,730,-277,737,-278,742,-277,749,-273,756,-253,767}},{{-92,680,-83,676,-71,675,-57,683,-56,695,-64,704,-84,709,-92,706,-96,699,-98,690}},{{-110,365,-105,365,-97,370,-90,387,-91,396,-95,404,-108,406,-114,396,-120,379,-119,369}},{{-281,11,-273,8,-260,10,-251,20,-248,32,-249,42,-256,49,-270,50,-286,28,-287,18}},{{128,-22,138,-27,149,-39,149,-54,137,-62,123,-61,116,-50,119,-31}},{{-164,-4,-150,-9,-145,-12,-144,-17,-148,-24,-156,-27,-165,-36,-174,-37,-184,-32,-185,-23,-184,-13,-177,-5,-171,-4}}}
local TEES = {{{249,144,268,138,262,117,242,122}},{{254,165,265,162,273,187,261,190}},{{488,609,510,589,514,596,493,614,489,613}},{{254,764,281,737,288,739,291,745,266,773,257,771}},{{156,769,182,742,186,741,192,746,194,752,169,780,161,779,156,776}},{{252,563,252,568,259,572,279,557,276,548,269,549,254,560}},{{157,677,165,686,154,695,146,685}},{{-319,674,-288,680,-284,683,-285,687,-287,691,-291,692,-319,690,-323,685,-324,680}},{{21,609,26,612,32,631,25,635,13,615}},{{-31,609,-24,614,-18,611,-17,605,-29,578,-40,578,-41,586}},{{-194,250,-187,245,-183,238,-193,218,-201,217,-208,223,-204,240}},{{-258,-116,-243,-116,-240,-112,-243,-107,-255,-104,-260,-110}},{{-362,-75,-338,-83,-330,-82,-328,-75,-356,-64,-366,-68}},{{-148,223,-147,217,-142,212,-133,210,-125,213,-108,254,-111,260,-116,265,-123,265,-129,259}}}
local BUNKERS = {{{500,566,507,558,511,558,513,562,511,571,505,576,497,575}},{{304,715,315,709,319,708,319,711,310,721,305,720}},{{163,859,167,855,176,851,184,857,181,865,174,868,164,866,162,862}},{{416,548,420,547,424,541,425,537,424,533,419,531,411,536,410,541,411,546}},{{-256,772,-251,777,-242,779,-238,782,-241,788,-247,788,-263,779,-263,776,-262,773,-259,772}},{{-83,718,-73,714,-65,718,-63,724,-63,729,-66,734,-75,738,-81,737,-86,732,-88,728,-88,724}},{{-121,390,-118,394,-116,403,-112,410,-114,413,-118,413,-130,393,-128,390,-125,388}},{{-286,39,-280,44,-277,53,-274,59,-276,67,-281,71,-290,64,-295,57,-296,48,-294,43,-290,39}},{{103,-31,109,-31,114,-35,115,-44,106,-56,97,-59,91,-57,89,-42,95,-36}},{{-154,-48,-151,-52,-139,-52,-129,-45,-130,-36,-138,-32,-150,-35,-156,-42,-157,-46}}}
local RANGE = {{{-87,243,-9,160,35,138,99,120,144,117,222,120,224,124,311,459,312,481,164,560,107,569,0,300,-28,312}}}
local MINI = {{{-49,71,8,53,30,119,-27,150}}}
local PARKING = {{{70,35,89,101,199,95,198,65,177,9}}}
local SHELTER = {{{-6,154,34,134,97,118,140,115,140,99,93,102,30,119,-12,142}}}
local POND = {{{127,838,115,840,106,845,94,833,77,821,55,822,51,838,42,854,36,858,28,860,18,845,20,822,31,803,67,800,78,795,121,801,137,808,146,804,151,797,157,796,166,798,168,803,162,821,152,833,142,839}}}
local PATHS = {{160,667,187,650,239,599,264,578,302,554,354,529,376,524,307,608,285,625,189,702},{178,793,158,838,141,852,128,859,126,855,128,849,132,844,154,841},{-258,792,-290,762,-299,726,-295,703,-236,681,-187,678,-118,688,-102,683,-74,648},{39,593,5,563,-59,377,-95,321,-162,232,-176,173,-178,79,-211,62,-235,5,-238,-11},{-353,-47,-344,-60,-298,-70,-138,-142,-106,-153},{318,732,327,729,476,625,485,609,494,598,516,578,521,571,522,564,502,522},{224,775,241,767,251,752,267,739,287,727,306,727},{183,708,164,739,160,751,148,762,144,771,153,781,166,786,173,793,183,794,202,779,216,776},{20,796,151,675},{495,508,492,497}}
local BRIDGES = {{306,727,318,732},{216,776,224,775},{189,702,183,708},{151,675,160,667},{502,522,495,508}}
local STREAM = {{224,790,221,781,219,749,212,730,202,719,189,709,135,651,138,642,206,584,325,502}}
local ROADS = {{10,{93,32,82,22,64,16,43,15,-52,46,-78,51,-140,27,-204,10,-242,-14,-270,-27,-329,-43,-403,-59,-435,-69}},{22,{-29,-283,248,-429}},{22,{195,-428,121,-389}},{22,{-559,-4,-548,-10}},{22,{-435,-69,-144,-222}},{22,{-463,-82,-555,-34}},{22,{121,-389,19,-335}},{22,{-364,-134,-463,-82}},{22,{-548,-10,-435,-69}},{22,{-165,-238,-364,-134}},{22,{-47,-301,-165,-238}},{22,{19,-335,-33,-308}},{22,{-144,-222,-29,-283}},{22,{-33,-308,-47,-301}},{10,{93,32,101,43,166,32,179,39,187,62,188,79,99,84,93,84,83,46,101,43}},{10,{-380,-53,-314,76,-268,125,-263,141,-253,228,-257,250,-333,460,-342,526,-360,569,-364,587,-365,611,-362,636,-353,660,-318,725,-309,783,-245,852,-199,886,-161,898,-133,904,-81,894}},{10,{-78,51,-88,79,-75,107,-76,148}}}
local HOLES = {{1,4,290,{255,131,483,554},483,553},{2,3,150,{500,604,319,691},309,697},{3,3,118,{270,760,161,890},161,888},{4,3,208,{175,761,402,527},408,521},{5,5,418,{266,559,-52,855,-158,815,-253,752},-259,747},{6,3,150,{-307,684,-73,694},-79,692},{7,3,159,{23,622,-104,380},-105,384},{8,3,123,{-196,233,-254,35},-266,27},{9,4,310,{-347,-73,-100,-132,-9,-139,135,-44},132,-43}}
local TREES = {-69,-207,67,-174,119,2,-503,472,-484,-100,389,456,-507,574,-196,-154,-9,-234,-504,-186,53,-296,-527,-381,-36,720,43,600,-476,972,90,-203,63,-208,-525,832,-536,953,-89,790,33,-221,-452,990,59,-266,-466,789,-526,674,-513,-210,-73,-229,24,-258,322,430,-473,945,-153,772,129,-109,-432,896,221,539,-42,786,-406,816,-504,749,156,589,162,-41,77,681,-482,537,-486,449,-434,397,-437,809,-472,399,-375,862,-485,346,83,541,43,623,-32,-194,366,490,-544,-109,-198,734,-529,-178,-493,408,-532,749,-124,-168,34,664,-541,912,15,693,-444,441,-140,-187,103,-251,-9,677,350,458,-507,520,0,725,-409,841,57,544,132,622,-460,879,-161,-160,153,-74,117,-165,-517,856,-495,855,-509,612,-539,-355,383,432,-157,734,356,417,-415,915,-371,904,-516,982,90,-232,-445,950,-518,496,-98,-160,8,763,-520,553,-543,541,260,519,-446,924,-116,742,-530,-242,-365,834,125,652,-491,784,-399,877,63,660,-534,-414,43,687,158,-15,-118,805,-506,941,-45,763,-80,765,-438,834,65,500,-352,865,-463,470,-257,721,-381,926,-437,366,-540,361,-538,609,101,-140,-532,638,-507,-120,-529,712,80,-276,167,566,28,724,200,552,109,-191,-480,807,-440,867,90,644,-510,899,102,625,-527,315,145,5,74,564,-523,777,-472,498,-542,808,-116,-190,-482,891,-472,846,94,-173,410,464,389,505,-224,736,-93,-210,332,473,-130,773,-173,750,345,502,70,619,-525,-149,-474,430,190,-5,22,567,-535,-67,-469,327,-412,945,-492,-160,127,592,-415,382,-22,799,-523,590,-49,815,1,-211,192,-29,312,493,-527,-92,-502,373,-494,322,-542,571,-457,416,315,406,-14,-262,142,572,-512,345,94,602,-27,742,40,-199,-486,-136,-49,-180,113,-226,244,546,176,-68,-538,987,-46,-249,136,-152,50,714,100,568,-497,917,-82,-177,-497,828,-47,-224,445,387,-205,82,-9,-103,405,600,-147,856,-75,508,-89,646,424,603,-29,-97,-192,-69,439,671,190,913,316,670,-81,-85,253,190,331,649,241,743,-130,426,-126,877,300,145,261,827,268,235,61,593,-97,733,265,625,-234,821,282,581,431,372,-57,548,57,-51,-125,654,455,680,32,-160,-246,187,444,554,-229,717,79,-135,245,842,-28,423,433,586,-143,413,-194,642,-111,463,513,506,-109,644,14,500,-115,444,-177,721,243,865,-160,650,268,604,-72,815,341,221,411,576,336,524,319,349,346,628,320,151,13,537,221,865,63,-150,36,546,451,429,208,769,298,790,138,-91,-272,-47,-244,652,-281,726,221,657}
local ELEV_BASE = -48.6
local ELEV = {
"2r2v303q393y404d4r50595m5x6o717h838g8r969b9zalb2b5b8b9bcccdfdte5eheqewfihejzlblrlnlrllliljlmlhlakykykkk7k5",
"2r303m2z3o3x3m3w4u4y585j606o6z7e8f8e8o9k9ja7b2b9b5b8bgchd1dcdne3e6ejgcijkylllululvlvlslkljljlal5ktkhk6k0jd",
"2s2z3j363v4047484j4z575x6b6f6i6y7z8j8n9n9ta3ayb1b6bfcdcjcwdbdidpfphok8ldlbllm3m1lylulsljldl9l3kqkgk0jqjdj1",
"2u2x3l3p3v434e4s4o4z5t5y63686e6p7t8p8l94a1a3ahawbgbwc5cjcsd5eph2iukulklmlhljlym6m0lslnljl3kykokek2jtjej3io",
"2v3d443x3w454i4o4w585k5t636c6k707h8d8b8ra2abaiazbgbrc3chd6fdhxjbk8l2lhlkliljlolslolklflckwkokik2jqjij4ioic",
"3847474540494l4p50585k5w6a6j6v707b7s818sa0aaanb0bbbkcidmf4guicj8k0ksl2l9lclhlnlmlnlgl3kwkmkfk7jqjeivimi9ht",
"3e4c4746484b4h4l4x5d5r5y6d6j6r727f7w8n9e9xa9aiarbscedeebffgri6irjnkaklkvl5lcljlllgl8kxkkkck5jwjdiwihiahsha",
"344d4e4e4d4f4g4p515g5q62676i6t7b7x8p959j9r9zambqcfcydee7f9gchsikj3jvkdklkvl7lhlil8l0kokdk1jsjljaili8i7hbgr",
"2z3u4o4j4m4j4k4u535h5m5z6b6q747s8f8q919a9parbebwcgcydie7f0g2h0hyivjmk2kekokzlbl9kzkokek7jyjij7ipi5hsh9h0gk",
"2x334j4q4p4v4w4u565b5r666k787p818b8l8t9oacaubcbxcid0dme8evftgkhgijjbk0k7kgkqkvkskkkgkdk2joj9j5ifhwhhh3gsg6",
"2y353n4v4y4y4w50555k5y6d6z7a7n7t848q9d9uaeavbhc0cid3dpe9f1fxgihfijj7jmk0k9kekfkjkekck6jwj9j2iqichphegtgdfo",
"363c374c4w4u4t4w5h5p656k6t74797p888t9d9zakb0bic1cnd8dueef3g2grhgi8j1jjjxk5kbk9kbkek2jwjlj7iuijhyhoh6gqg5fg",
"3h3o3e3j4t4q4x525i5q636d6k6q717l848m9ca0akb3bmc7csdddxekfafzgqhfi7iujgjvk2kckak5k8k1jsjgj0ipihhohcgyg8fvfb",
"3q3w3v3i444l4v565f5m5t666n75747l848o959ralb7bnc7cudfe3erffg3gwhqiaiwjljsjwk4k5k2k2jxjljaiuili3hlh4gfg5feev",
"3x4146434b4o4w51565i5x6b6n727g7w8e8w9ha0akb4blc6cudhe9ewfngfh4hwicixjhjsjrjujtjujojmjfizini9huh9gofxf8ene1",
"4044434c4h4l4q4t5l5z656f6u7b7t8b8r9e9qagb1bcbscactdge7f5fzgqhii5ilj4jgjojmjnjnjkjgj9j1isibhzh2gcfqfoesdlc7",
"4043474a4d4e4n4w5a5p636l737k848v9tabafanbbbtc0cjd5dqegfbglh8hviqj5jljqjpjkjijfjcj7ivini8hxhag9fgeuesekc0be",
"4144434548474b4y5f5u686o797s8b9bajaoapb3bjc1cbcodadwepflgeh0hwisjijwjxjsjkjcj7iziuili5hnh9gpfxf3eedrcxbwbc",
"3z40404245483v4m5e5v696y7o7y8m9dalb6brbrbxcacqd5dhe3eufsg6gsh5hvj2jwjsjjjfj9izirili7hpgxgtg5fjexe4dtcnc6bk",
"3x3y414341413u3v565l687i7w878i9bafbabycmcgckd0didqe5eyfng2geglh2idizj4j6j6izirili8hxhbgmgjfxfdf0e1dpd6c7bl",
"4142464d4g473v3o4e5a5v737m7u898yagbhckd2dadfdie5f6foftftfyg5gbgghjipipiqimiiiai5hyhmgogjgbg4f0evdzdfcxbxbf",
"434c4643403t3s3q3s4r5c6l707d7x8w9gapc6dodkegflftfrftfwfxfxg2g6g8gui0hyi8i1hxhthnhch4glgag3fsfaecdmcucbbrb6",
"3b46413v3p3r3s3s3l47525r6n737v9jaibjctdwdze9fqftfxfufwfxfyg0g1g0goh5h8hohrhkhbh1grgkgcg2fmf4eoe2decoc0bgb0",
"2m3u3q3n3o3r3r3r3q3o4o5a646r7p9pb4cbdedve3e9fkfufwfvfuftfsfsfsfqg0gxgvgzhah6gygqghgbg3fof9ese8drd7cfbob4an",
"293q3n3k3k3o3r3s3t3m43505t6l85a2becmdkdwe0e4fdftfpfnflfjfhfffgfjfggigggagsgogngdg7g3fpf5etegdydacwc8b7ab9n",
"1u3l3n3i3g3h3n3s3s3n3u5n667d94akbucwdsdydze1fhfmfefefcf9f8f8f9f8f8fvg3frfzgbg2fwfqfff8esecdzducwc5biaa9i81",
"1p2x3p3g3d3e3i3k3n3j3x5t728va6bcccd0dpdvdyepfmf7f8f7f5f3f0exexeyewf8fff8f1fog0ftf5ezepehdzdmdeckbbab927o6g",
"1s1r3q3g3d38373a3j42465s839pbac8chd5e1dudwfqf6eyexexeweterepemelelemetemedebfgegelefe4dtdld8cwc3ah8e7f6261",
"1v1o2y303132313e3m4a4c5q809vbecdcrd4e2e7e7e8epemeoepeoelehedecedede3e9dzdrdjdmdododqdkdjdacqc5b6a37g635q5t",
"1c1n1g1r232d2q3f3f3t4l6l8oa6bcchcxdadyefesefe8e9ededebe9e6e4e2e2dxdodqdfd9cxcrczcwczd3cyctc6bia18w6k5i5n5k",
"0z120w0y121p1w2i2s3e537l9ba8bdcgcydadreiexf5ejebe4e4e0dxdudtdodqdhdadacycnc9c2btbqc1c9c3bvbkay9j765i5e5h5d",
"1r1j1l1f100u1d292l395o879ualbgc6cwdbdpegeyfdfiffe8drdqdndkdgdbdfd2cxcwcmc3bnbdb1akazb5b4b7b3a28e5i53595d59",
"1u1o1n1s1u1g0s1s2h3n5o84a0b0bkc3csdcdrefesf5fdfheodbdbddd7d3d6cxcrclcicbbqb7asag9t9ta7a6a59m8p7d524y565452",
"1x1p1m1o1p1q13172r3i5o7x9wb6bqc8cwdddveeeneuevfbf5d5cxcvcvcscrcwcgcdc6c1bfava89s9c8s9f9c8p886z5i4v4x524r56",
"201r1k1k1l1n0v1d2s3g51759lb7bwcld5dme2eeeeejeof2ezdeckcgcjckcec8c6c4bxbtb4ag9t988p7z8s8r7n6f594l4v4p4u515g",
"1y1p1l1j1l1e0j252s394m6b8rawc3cxdmeceje4e4e7ehelebdnc7c3c8c5bzbybwbtbobib0a69m8t817a7g79604r4f4i4s4o4l575s",
"1w1n1i1g1l140v272r3c4i648aahbxcodneaeqdxdydxdze4dvddc0bwbybnbnbkbhbgbcb5aw9u9e8u7o6j5x5g4k4c4c4j4k4m4k565x",
"211l1h1h1d0o12242t3e4d5x7y9wbicdd5dse7e4drdldjddd5cybzbqbfbebkb6b3b3axarak9p918e7c5s524m494f4c4g4b4a5i606a",
"291q1g1h1g0m15212v3c4258708wanbucrdadsdtdfd7cwcmcdc2bpb4b0b0ayavaoanaiacab998c7j5d4c4c4b4a424a42444x5w6e6j",
"2h1v1g1o150j1m212s3f404q65819vbac5clcydaczcqc8brbab4arawanaoalajafaaa99r937y7n5m474e3w404547414d5g5x6a6i73",
"281z1b1h140k1k1w2s3f404e556x90agbebtcbcmchc6bob1ah9y9qafaaacaaa8a79f8j7d796u5h3v42403j3q474b4n515y6e6h707m",
"281s191h0n161h1v2s383v484p5v7x9oambncbcac0brb9aqa09i949ka2a3a39m8i6z6f6e6b593x3j3n3f3p4b4m4o515z6b6k6y7h84",
"2d1w1c120f1j1f252n3d3m424n536f8ka7c8c7btbubmbaah9q978o8e8a8v8x755q5a5c55503x3f3f3f3j3t4b4s565t656g6x7e818r",
"2f1z180m0y1g1u2b2f383i3u4c4s697z9jaxaybibjbjbcan9z997w6s6d7j64504m4j4b473o3a3b3c383p424g535k5z6i707d808p9j",
"2h210z0k1b1g27212e2u3d3w4q4y6g7l8l9iagaub8bcb0ab9y9m7t5p5c4z4544403z3t3h3839373a3f3v4d4p5l63676z7k838p9had",
"2f220m1a1f1j2f212d2x3c444k5264758191a1amb0b5aua598866j534g3z3q3m3k3g3d37343236363x4b4x5i5m6a6u7i878x9jahbj",
"2a1s0n1e1f1i2f1w27303n3w4d505v6r7p8s9rapb7b6al9j7i654z413o3f3e3b3533313531342y3i484x5o5y6k767n89909taobycw",
"1y1m13121g1d2b2c2c2q3l3t484x5n6i7m8n9oajb7bbac8t6d4x403c332x2z2w2r2s2t3739303048585w6a6q7k818o9ba3b0c3d9ed",
"1s1j160j1h1d1l2c2b2f2z3f494w5i6g7i8p9oafaqat9t875k44392u2k2l2m2k2e2k2l2t342p3t5g676p777u8p979talbicfdoerfv",
"1t1k1e0g0x171c191o242l30494h4y62788b969pa19v976x4l3a2q2c292b2c2h2d2d2f2r2i3n5i6b727q8g979wajb4c2d2e3f7ghhs",
"1t1k1f1b0e0f0j181c1t252r3l47464r5z737w8e8y8s7p5g3f2k262124262f2a29292l2g3w5g6n7g888y9xakbac2ctdoepfpgri0jg",
"1r1h1e1i1a0j0j0f0s1h1y2a2p3h3r42494y656s736q5c3m2i211v1w1z231y1y221v2b44606p7r8q9eafb7bxcndneifggbh9iejokx",
"1r1g1c1b1e1a17160f111s202e2q3c3w4444494m4s483a2f231g1t1j1i1o1m1r22364q5x6z7z959uambocgdbe7f7fzgzhyiujxl4m4",
"1r1e19181b1c1d1c140d1f1v242e2s3b3u3y3w3n3c2y2l291u1j1y1r1m1s1h1t2h5265788f9aa4akb3codhejfjgnhiifjfkalam6mt",
"1s1c191a18191b1b1b0d131o1w272i2q373j3h382x2m2c221v1e1k1m1n1h1y264064738c939897a0agbge5fagkhqinjlkjl7m6mnn2",
"1t1e17161619171a1a0f151m1p1y282f2l2n2m2g2a251y1s1e1e1l18121o282i4r6i6k706u6v75859gavdpfpgzicjbk7l3lnmbmln2",
"1u1e181813141516160e171e1i1r202426241x1t1r1q1n1c190x12121f1o20293z4v5j5q5e4t546w869wc5elfyi6jvkkkzlclqlzm3",
"1y1k1a15130z12150r0g1b11180k0j0j111j1n1h1g1z1d160v0r0w181g1m1s23282f2q342q313o4s6b8g9wbxdtgeizjjjvk8kck5jz",
"221m1c14130y0y0h0m15140v0r0p0p0m0i0f0f0j1010150w0j0l111e1i0z191d1b1c1f1i1p242p3i4l6g86a3bwemgrhtieiji1hjhb",
"231o1d13110p0c0i1d1c110s0s0q0r0o0l0l0j0g0g0h0s0b0p0s0y0v0p0b0f0j0h0k0m0o0t1e212p3t586m8facc6dhf6g7g4fnfifd",
"1z1j18110r0i0x0z18160s0p0n0n0o0p0m0k0j0h0h0g0j0c0l0j0g0f0c0a0a0707030000040d14253141526a809manc7d9djdmdse1"
}

local ServerStorage = game:GetService("ServerStorage")
local Terrain = workspace.Terrain
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material
local rng = Random.new(9)
local X0, Z0, NX, NZ = -560, -432, 310, 361 -- map corner and size in 4-stud cells
local GX, GZ, STEP = 53, 61, 24 -- elevation grid

-- Put earlier maps and the flat ground away
local function stash(item)
	if not item then return end
	if item:GetAttribute("HillsMap") then
		item:Destroy()
		return
	end
	local folder = ServerStorage:FindFirstChild("MapBackup")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "MapBackup"
		folder.Parent = ServerStorage
	end
	item.Parent = folder
end
for _, name in {"ValleyMap", "CourseMap", "Hole1_Old", "Hole1", "Buttons", "Baseplate"} do
	stash(workspace:FindFirstChild(name))
end
for _, s in game:GetService("ServerScriptService"):GetChildren() do
	if s:IsA("Script") and s.Source:find("STARTING_CASH", 1, true) then
		s.Enabled = false
	end
end

-- Elevation lookup (smooth between grid points)
local function sample(i, j)
	i = math.clamp(i, 0, GX - 1)
	j = math.clamp(j, 0, GZ - 1)
	return tonumber(ELEV[j + 1]:sub(i * 2 + 1, i * 2 + 2), 36) / 10 + ELEV_BASE
end
local function cubic(a, b, c, d, t)
	return b + 0.5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))
end
local function elevation(x, z)
	local fx, fz = (x + 560) / STEP, (z + 430) / STEP
	local i, j = math.floor(fx), math.floor(fz)
	local rows = {}
	for n = -1, 2 do
		rows[n + 2] = cubic(sample(i - 1, j + n), sample(i, j + n), sample(i + 1, j + n), sample(i + 2, j + n), fx - i)
	end
	return cubic(rows[1], rows[2], rows[3], rows[4], fz - j)
end

local height, paint = {}, {}
for i = 1, NX do
	height[i], paint[i] = {}, {}
	for j = 1, NZ do
		height[i][j] = elevation(X0 + i * 4 - 2, Z0 + j * 4 - 2)
		paint[i][j] = M.Grass
	end
end
task.wait()

-- Cells inside an outline. rings = { {x,z,x,z,...}, ... }
local function cellsIn(rings)
	local cells, low, high = {}, math.huge, -math.huge
	for _, r in rings do
		for i = 2, #r, 2 do
			low = math.min(low, r[i])
			high = math.max(high, r[i])
		end
	end
	for j = math.max(1, math.floor((low - Z0) / 4)), math.min(NZ, math.ceil((high - Z0) / 4) + 1) do
		local mid = Z0 + j * 4 - 2
		local hits = {}
		for _, r in rings do
			local n = #r
			for i = 1, n, 2 do
				local x1, z1 = r[i], r[i + 1]
				local k = (i + 2 > n) and 1 or i + 2
				local x2, z2 = r[k], r[k + 1]
				if (z1 > mid) ~= (z2 > mid) then
					table.insert(hits, x1 + (mid - z1) * (x2 - x1) / (z2 - z1))
				end
			end
		end
		table.sort(hits)
		for h = 1, #hits - 1, 2 do
			for i = math.max(1, math.ceil((hits[h] - X0 + 2) / 4)), math.min(NX, math.floor((hits[h + 1] - X0 + 2) / 4)) do
				table.insert(cells, {i, j})
			end
		end
	end
	return cells
end

-- Cells within `width / 2` of a line
local function cellsNear(pts, width)
	local cells, r = {}, width / 2
	for n = 1, #pts - 3, 2 do
		local ax, az, bx, bz = pts[n], pts[n + 1], pts[n + 2], pts[n + 3]
		local dx, dz = bx - ax, bz - az
		local len = math.max(dx * dx + dz * dz, 0.01)
		for i = math.max(1, math.floor((math.min(ax, bx) - r - X0) / 4)), math.min(NX, math.ceil((math.max(ax, bx) + r - X0) / 4) + 1) do
			for j = math.max(1, math.floor((math.min(az, bz) - r - Z0) / 4)), math.min(NZ, math.ceil((math.max(az, bz) + r - Z0) / 4) + 1) do
				local x, z = X0 + i * 4 - 2, Z0 + j * 4 - 2
				local t = math.clamp(((x - ax) * dx + (z - az) * dz) / len, 0, 1)
				local ex, ez = x - ax - t * dx, z - az - t * dz
				if ex * ex + ez * ez <= r * r then
					table.insert(cells, {i, j})
				end
			end
		end
	end
	return cells
end

local function paintCells(cells, material)
	for _, c in cells do
		paint[c[1]][c[2]] = material
	end
end

-- keep = how much of the original slope stays (0 is level)
local function level(cells, keep)
	if #cells == 0 then return end
	local total = 0
	for _, c in cells do
		total = total + height[c[1]][c[2]]
	end
	local mean = total / #cells
	for _, c in cells do
		height[c[1]][c[2]] = mean + (height[c[1]][c[2]] - mean) * keep
	end
end

local function lower(cells, depth)
	local seen = {}
	for _, c in cells do
		local key = c[1] * 1000 + c[2]
		if not seen[key] then
			seen[key] = true
			height[c[1]][c[2]] = height[c[1]][c[2]] - depth
		end
	end
end

local function blur()
	local new = {}
	for i = 1, NX do
		new[i] = {}
		for j = 1, NZ do
			local total, count = 0, 0
			for a = math.max(1, i - 1), math.min(NX, i + 1) do
				for b = math.max(1, j - 1), math.min(NZ, j + 1) do
					total = total + height[a][b]
					count = count + 1
				end
			end
			new[i][j] = total / count
		end
	end
	height = new
	task.wait()
end

-- Paint surfaces and level the important ones
local function each(list, material, keep)
	for _, f in list do
		local cells = cellsIn(f)
		paintCells(cells, material)
		if keep then level(cells, keep) end
	end
end
-- Flat pad for the spawn, sign and pro shop
for i = 1, NX do
	for j = 1, NZ do
		local x, z = X0 + i * 4 - 2, Z0 + j * 4 - 2
		local dx = math.max(-60 - x, x - 88, 0)
		local dz = math.max(-54 - z, z - 24, 0)
		local t = math.clamp(math.sqrt(dx * dx + dz * dz) / 50, 0, 1)
		t = t * t * (3 - 2 * t)
		height[i][j] = -1 + (height[i][j] + 1) * t
	end
end
each(RANGE, M.LeafyGrass)
each(FAIRWAYS, M.LeafyGrass)
each(MINI, M.Ground, 0)
each(PARKING, M.Asphalt, 0.3)
each(SHELTER, M.Ground, 0.1)
for _, r in ROADS do
	paintCells(cellsNear(r[2], r[1] + 2), M.Asphalt)
end
for _, p in PATHS do
	paintCells(cellsNear(p, 8), M.Concrete)
end
each(TEES, M.Snow, 0)
each(GREENS, M.Snow, 0.25)

blur()
blur()
for _, f in BUNKERS do
	local cells = cellsIn(f)
	paintCells(cells, M.Sand)
	lower(cells, 3)
end
for _, f in POND do
	local cells = cellsIn(f)
	paintCells(cells, M.Mud)
	level(cells, 0)
	lower(cells, 5)
end
for _, s in STREAM do
	paintCells(cellsNear(s, 12), M.Mud)
	lower(cellsNear(s, 10), 5)
end
blur()

-- Write the terrain
Terrain:Clear()
Terrain:SetMaterialColor(M.Grass, rgb(110, 102, 60))
Terrain:SetMaterialColor(M.LeafyGrass, rgb(140, 130, 70))
Terrain:SetMaterialColor(M.Snow, rgb(112, 124, 60))
Terrain:SetMaterialColor(M.Sand, rgb(160, 138, 100))
Terrain:SetMaterialColor(M.Mud, rgb(84, 70, 52))
Terrain:SetMaterialColor(M.Ground, rgb(98, 90, 62))
Terrain:SetMaterialColor(M.Asphalt, rgb(72, 72, 70))
Terrain:SetMaterialColor(M.Concrete, rgb(132, 124, 110))
local CHUNK = 60
for ci = 0, NX - 1, CHUNK do
	for cj = 0, NZ - 1, CHUNK do
		local w, d = math.min(CHUNK, NX - ci), math.min(CHUNK, NZ - cj)
		local low, high = math.huge, -math.huge
		for i = 1, w do
			for j = 1, d do
				low = math.min(low, height[ci + i][cj + j])
				high = math.max(high, height[ci + i][cj + j])
			end
		end
		local y0 = math.floor(low / 4) * 4 - 16
		local ny = math.ceil((high - y0) / 4) + 2
		local materials, occupancy = table.create(w), table.create(w)
		for i = 1, w do
			materials[i], occupancy[i] = table.create(ny), table.create(ny)
			for y = 1, ny do
				local mrow, orow = table.create(d), table.create(d)
				local bottom = y0 + (y - 1) * 4
				for j = 1, d do
					local o = math.clamp((height[ci + i][cj + j] - bottom) / 4, 0, 1)
					orow[j] = o
					mrow[j] = (o > 0) and paint[ci + i][cj + j] or M.Air
				end
				materials[i][y], occupancy[i][y] = mrow, orow
			end
		end
		local corner = V(X0 + ci * 4, y0, Z0 + cj * 4)
		Terrain:WriteVoxels(Region3.new(corner, corner + V(w * 4, ny * 4, d * 4)), 4, materials, occupancy)
		task.wait()
	end
end
task.wait(0.5)

-- Objects sit on the terrain
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
rayParams.FilterDescendantsInstances = {Terrain}
local function ground(x, z)
	local hit = workspace:Raycast(V(x, 300, z), V(0, -700, 0), rayParams)
	if hit then return hit.Position.Y end
	local i = math.clamp(math.ceil((x - X0) / 4), 1, NX)
	local j = math.clamp(math.ceil((z - Z0) / 4), 1, NZ)
	return height[i][j]
end
local function on(x, z, up)
	return V(x, ground(x, z) + (up or 0), z)
end

local map = Instance.new("Model")
map.Name = "ValleyMap"
map:SetAttribute("HillsMap", true)
local parent = map
local function group(name)
	parent = Instance.new("Model")
	parent.Name = name
	parent.Parent = map
end
local function add(name, size, cf, color, material, solid, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = solid == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function rot(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local function pole(name, frame, tall, width, color, material)
	add(name, V(tall, width, width), frame * CFrame.new(0, tall / 2, 0) * rot(0, 0, 90), color, material, true, Enum.PartType.Cylinder)
end
local function text(part, value)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = value
	label.TextScaled = true
	label.TextColor3 = rgb(225, 215, 185)
	label.Parent = gui
end
local function center(ring)
	local x, z, n = 0, 0, #ring / 2
	for i = 1, #ring, 2 do
		x = x + ring[i] / n
		z = z + ring[i + 1] / n
	end
	return x, z
end

group("Plaza")
add("PlazaGround", V(124, 6, 58), CFrame.new(16, -3, -13), rgb(110, 102, 60), M.Grass, true)

group("Bridges")
for _, b in BRIDGES do
	local n = #b
	local a, c = V(b[1], 0, b[2]), V(b[n - 1], 0, b[n])
	local dir = (c - a).Unit
	a, c = a - dir * 8, c + dir * 8
	a, c = on(a.X, a.Z, 0.4), on(c.X, c.Z, 0.4)
	add("Bridge", V(8, 0.8, (c - a).Magnitude + 2), CFrame.lookAt((a + c) / 2, c), rgb(90, 68, 48), M.WoodPlanks, true)
end

group("DrivingRange")
local rx = center(RANGE[1][1])
for i = 1, 4 do
	local x, z = rx - 30 + i * 12, 110 + i * 91
	local sign = add("DistanceSign", V(10, 5, 0.4), CFrame.new(on(x, z, 5)) * rot(0, 0, rng:NextNumber(-14, 14)), rgb(120, 110, 90), M.WoodPlanks)
	text(sign, tostring(i * 50))
	add("SignPost", V(0.6, 6, 0.6), CFrame.new(on(x, z + 0.6, 1.5)), rgb(80, 60, 42), M.Wood)
end
for i = 1, 70 do
	add("RangeBall", V(0.5, 0.5, 0.5), CFrame.new(on(rx + rng:NextNumber(-60, 60), rng:NextNumber(170, 430), 0.2)), rgb(205, 200, 180), M.SmoothPlastic, false, Enum.PartType.Ball)
end
for _, f in SHELTER do
	local r = f[1]
	local total = 0
	for i = 1, #r, 2 do
		total = total + ground(r[i], r[i + 1]) / (#r / 2)
	end
	for _, c in cellsIn(f) do
		add("RangeRoof", V(4, 0.4, 4), CFrame.new(X0 + c[1] * 4 - 2, total + 11, Z0 + c[2] * 4 - 2), rgb(95, 72, 55), M.CorrodedMetal, true)
	end
	for i = 1, #r, 2 do
		local y = ground(r[i], r[i + 1]) - 1
		pole("RangePost", CFrame.new(r[i], y, r[i + 1]), total + 11 - y, 0.8, rgb(85, 65, 50), M.Wood)
	end
end

group("MiniGolf")
for _, f in MINI do
	local cx, cz = center(f[1])
	for row = -1, 1 do
		for col = -1, 1 do
			local c = CFrame.new(on(cx + col * 18, cz + row * 22, 0.2)) * rot(0, rng:NextNumber(-25, 25), 0)
			add("MiniFelt", V(6, 0.6, 14), c, rgb(70, 110, 80), M.Fabric, true)
			add("MiniRail", V(0.5, 1.4, 14), c * CFrame.new(-3.2, 0.3, 0), rgb(105, 75, 55), M.Wood, true)
			add("MiniRail", V(0.5, 1.4, 14), c * CFrame.new(3.2, 0.3, 0), rgb(105, 75, 55), M.Wood, true)
		end
	end
end

-- Cups, flags, signs and weeds: {number, par, yards, line, green x, green z}
for _, h in HOLES do
	group("Hole" .. h[1])
	local pts, gx, gz = h[4], h[5], h[6]
	add("Cup", V(1, 4, 4), CFrame.new(on(gx, gz, -0.3)) * rot(0, 0, 90), rgb(15, 15, 15), M.SmoothPlastic, false, Enum.PartType.Cylinder)
	local flag = CFrame.new(on(gx, gz, -1)) * rot(rng:NextNumber(-8, 8), rng:NextNumber(0, 360), rng:NextNumber(6, 16))
	pole("FlagPole", flag, 13, 0.3, rgb(110, 85, 60), M.CorrodedMetal)
	add("Flag", V(2, 1.2, 0.1), flag * CFrame.new(1, 11.5, 0), rgb(120, 70, 65), M.Fabric)

	local start = V(pts[1], 0, pts[2])
	local dir = (V(pts[3], 0, pts[4]) - start).Unit
	local side = dir:Cross(V(0, 1, 0))
	local s = start + side * 12
	local spot = on(s.X, s.Z, 4)
	local sign = add("HoleSign", V(7, 3.5, 0.4), CFrame.lookAt(spot, spot - dir) * rot(0, 0, rng:NextNumber(-9, 9)), rgb(95, 78, 58), M.WoodPlanks)
	text(sign, "HOLE " .. h[1] .. "\nPAR " .. h[2] .. "  " .. h[3] .. " YDS")
	add("SignPost", V(0.5, 5, 0.5), CFrame.new(spot - V(0, 2.5, 0) + dir * 0.5), rgb(80, 60, 42), M.Wood, true)

	for i = 1, #pts - 3, 2 do
		local a, b = V(pts[i], 0, pts[i + 1]), V(pts[i + 2], 0, pts[i + 3])
		local across = (b - a).Unit:Cross(V(0, 1, 0))
		for _ = 1, math.floor((b - a).Magnitude / 5) do
			local tall = rng:NextNumber(1, 2.8)
			local p = a:Lerp(b, rng:NextNumber(0.1, 0.85)) + across * rng:NextNumber(-28, 28)
			add("Weed", V(0.2, tall, 0.2), CFrame.new(on(p.X, p.Z, tall / 2 - 0.3)) * rot(rng:NextNumber(-18, 18), 0, rng:NextNumber(-18, 18)), rgb(100, 102, 50), M.Grass)
		end
	end
end

group("DeadTrees")
local bark = rgb(75, 62, 50)
for i = 1, #TREES, 2 do
	local tall = rng:NextNumber(15, 27)
	local frame = CFrame.new(on(TREES[i], TREES[i + 1], -1.5)) * rot(rng:NextNumber(-9, 9), rng:NextNumber(0, 360), rng:NextNumber(-9, 9))
	pole("Trunk", frame, tall, 1.8, bark, M.Wood)
	for n = 1, 3 do
		add("Branch", V(0.5, 6, 0.5), frame * CFrame.new(0, tall * (0.4 + n * 0.15), 0) * rot(0, n * 115, 0) * rot(0, 0, 50) * CFrame.new(0, 3, 0), bark, M.Wood)
	end
end

map.Parent = workspace
print("Hills built: " .. #map:GetDescendants() .. " objects")
