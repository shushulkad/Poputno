-- GeoNames cities15000, snapshot 2026-11-19. CC BY 4.0.
-- https://download.geonames.org/export/dump/readme.txt
-- https://creativecommons.org/licenses/by/4.0/
-- Capitals and 20 largest cities per country, plus all Belarus cities in cities15000.
-- Country names localized with Intl.DisplayNames. Russian city names from GeoNames
-- alternate names where available, otherwise the source's primary name.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('poputno:destination-catalog'));
WITH source(title, region) AS (VALUES
  ('Adelaide', 'Австралия'), -- GeoNames 2078025
  ('Ballarat', 'Австралия'), -- GeoNames 2177091
  ('Brisbane', 'Австралия'), -- GeoNames 2174003
  ('Cairns', 'Австралия'), -- GeoNames 2172797
  ('Canberra', 'Австралия'), -- GeoNames 2172517
  ('Central Coast', 'Австралия'), -- GeoNames 8310663
  ('Darwin', 'Австралия'), -- GeoNames 2073124
  ('Geelong', 'Австралия'), -- GeoNames 2165798
  ('Gold Coast', 'Австралия'), -- GeoNames 2165087
  ('Hobart', 'Австралия'), -- GeoNames 2163355
  ('Logan City', 'Австралия'), -- GeoNames 7281838
  ('Mandurah', 'Австралия'), -- GeoNames 2067119
  ('Melbourne', 'Австралия'), -- GeoNames 2158177
  ('Newcastle', 'Австралия'), -- GeoNames 2155472
  ('Perth', 'Австралия'), -- GeoNames 2063523
  ('Sunshine Coast', 'Австралия'), -- GeoNames 10630449
  ('Sydney', 'Австралия'), -- GeoNames 2147714
  ('Toowoomba', 'Австралия'), -- GeoNames 2146268
  ('Townsville', 'Австралия'), -- GeoNames 2146142
  ('Wollongong', 'Австралия'), -- GeoNames 2171507
  ('Ansfelden', 'Австрия'), -- GeoNames 2782480
  ('Baden', 'Австрия'), -- GeoNames 2782067
  ('Bregenz', 'Австрия'), -- GeoNames 2781503
  ('Dornbirn', 'Австрия'), -- GeoNames 2780741
  ('Eisenzicken', 'Австрия'), -- GeoNames 2780180
  ('Feldkirch', 'Австрия'), -- GeoNames 2779674
  ('Graz', 'Австрия'), -- GeoNames 2778067
  ('Innsbruck', 'Австрия'), -- GeoNames 2775220
  ('Klagenfurt am Wörthersee', 'Австрия'), -- GeoNames 2774326
  ('Linz', 'Австрия'), -- GeoNames 2772400
  ('Lustenau', 'Австрия'), -- GeoNames 2772173
  ('Mödling', 'Австрия'), -- GeoNames 2771335
  ('Salzburg', 'Австрия'), -- GeoNames 2766824
  ('Sankt Pölten', 'Австрия'), -- GeoNames 2766429
  ('Steyr', 'Австрия'), -- GeoNames 2764359
  ('Traun', 'Австрия'), -- GeoNames 2763423
  ('Vienna', 'Австрия'), -- GeoNames 2761369
  ('Villach', 'Австрия'), -- GeoNames 2762372
  ('Wiener Neustadt', 'Австрия'), -- GeoNames 2761353
  ('Wolfsberg', 'Австрия'), -- GeoNames 2760910
  ('Aghjabadi', 'Азербайджан'), -- GeoNames 587384
  ('Bakıxanov', 'Азербайджан'), -- GeoNames 824003
  ('Baku', 'Азербайджан'), -- GeoNames 587084
  ('Barda', 'Азербайджан'), -- GeoNames 587057
  ('Bilajari', 'Азербайджан'), -- GeoNames 587078
  ('Ganja', 'Азербайджан'), -- GeoNames 586523
  ('Göyçay', 'Азербайджан'), -- GeoNames 586427
  ('Khirdalan', 'Азербайджан'), -- GeoNames 585915
  ('Lankaran', 'Азербайджан'), -- GeoNames 147622
  ('Lerik', 'Азербайджан'), -- GeoNames 147611
  ('Mingachevir', 'Азербайджан'), -- GeoNames 585514
  ('Naxçıvan', 'Азербайджан'), -- GeoNames 147429
  ('Qaraçuxur', 'Азербайджан'), -- GeoNames 585103
  ('Shamakhi', 'Азербайджан'), -- GeoNames 585156
  ('Shamkhir', 'Азербайджан'), -- GeoNames 585152
  ('Sheki', 'Азербайджан'), -- GeoNames 585170
  ('Şirvan', 'Азербайджан'), -- GeoNames 148565
  ('Sumgayit', 'Азербайджан'), -- GeoNames 584923
  ('Xaçmaz', 'Азербайджан'), -- GeoNames 584717
  ('Yevlakh', 'Азербайджан'), -- GeoNames 584649
  ('Mariehamn', 'Аландские о-ва'), -- GeoNames 3041732
  ('Berat', 'Албания'), -- GeoNames 3186084
  ('Bulqizë', 'Албания'), -- GeoNames 783508
  ('Durrës', 'Албания'), -- GeoNames 3185728
  ('Elbasan', 'Албания'), -- GeoNames 783263
  ('Fier', 'Албания'), -- GeoNames 3185672
  ('Gjirokastër', 'Албания'), -- GeoNames 783148
  ('Kavajë', 'Албания'), -- GeoNames 3185211
  ('Korçë', 'Албания'), -- GeoNames 782756
  ('Krujë', 'Албания'), -- GeoNames 3185082
  ('Kuçovë', 'Албания'), -- GeoNames 3185060
  ('Kukës', 'Албания'), -- GeoNames 782661
  ('Librazhd', 'Албания'), -- GeoNames 782519
  ('Lushnjë', 'Албания'), -- GeoNames 3184862
  ('Patos Fshat', 'Албания'), -- GeoNames 3184517
  ('Pogradec', 'Албания'), -- GeoNames 781988
  ('Rrashbull', 'Албания'), -- GeoNames 3184271
  ('Sarandë', 'Албания'), -- GeoNames 363243
  ('Shkodër', 'Албания'), -- GeoNames 3184081
  ('Tirana', 'Албания'), -- GeoNames 3183875
  ('Vlorë', 'Албания'), -- GeoNames 3183719
  ('Algiers', 'Алжир'), -- GeoNames 2507480
  ('Annaba', 'Алжир'), -- GeoNames 2506999
  ('Bab Ezzouar', 'Алжир'), -- GeoNames 2505854
  ('Batna', 'Алжир'), -- GeoNames 2505572
  ('Béchar', 'Алжир'), -- GeoNames 2505530
  ('Béjaïa', 'Алжир'), -- GeoNames 2505329
  ('Biskra', 'Алжир'), -- GeoNames 2503826
  ('Blida', 'Алжир'), -- GeoNames 2503769
  ('Chlef', 'Алжир'), -- GeoNames 2498611
  ('Constantine', 'Алжир'), -- GeoNames 2501152
  ('Djelfa', 'Алжир'), -- GeoNames 2500017
  ('El Oued', 'Алжир'), -- GeoNames 2497411
  ('Oran', 'Алжир'), -- GeoNames 2485926
  ('Ouargla', 'Алжир'), -- GeoNames 2485801
  ('Sétif', 'Алжир'), -- GeoNames 2481700
  ('Sidi Bel Abbes', 'Алжир'), -- GeoNames 2481007
  ('Skikda', 'Алжир'), -- GeoNames 2479536
  ('Tébessa', 'Алжир'), -- GeoNames 2477461
  ('Tiaret', 'Алжир'), -- GeoNames 2476897
  ('Tlemcen', 'Алжир'), -- GeoNames 2475687
  ('Pago Pago', 'Американское Самоа'), -- GeoNames 5881576
  ('The Valley', 'Ангилья'), -- GeoNames 3573374
  ('Benguela', 'Ангола'), -- GeoNames 3351663
  ('Cabinda', 'Ангола'), -- GeoNames 2243271
  ('Calumbo', 'Ангола'), -- GeoNames 2242906
  ('Camama', 'Ангола'), -- GeoNames 2591957
  ('Cazenga', 'Ангола'), -- GeoNames 2591949
  ('Golfe', 'Ангола'), -- GeoNames 2591953
  ('Hoji ya Henda', 'Ангола'), -- GeoNames 13631351
  ('Huambo', 'Ангола'), -- GeoNames 3348313
  ('Kikolo', 'Ангола'), -- GeoNames 7758790
  ('Kima Kieza', 'Ангола'), -- GeoNames 13608165
  ('Lobito', 'Ангола'), -- GeoNames 3347939
  ('Luanda', 'Ангола'), -- GeoNames 2240449
  ('Lubango', 'Ангола'), -- GeoNames 3347762
  ('Maianga', 'Ангола'), -- GeoNames 2239888
  ('Malanje', 'Ангола'), -- GeoNames 2239862
  ('Mulenvos', 'Ангола'), -- GeoNames 8307074
  ('Nova Vida', 'Ангола'), -- GeoNames 11592397
  ('Saurimo', 'Ангола'), -- GeoNames 145531
  ('Talatona', 'Ангола'), -- GeoNames 2591976
  ('Viana', 'Ангола'), -- GeoNames 2236500
  ('Andorra la Vella', 'Андорра'), -- GeoNames 3041563
  ('les Escaldes', 'Андорра'), -- GeoNames 3040051
  ('Saint John’s', 'Антигуа и Барбуда'), -- GeoNames 3576022
  ('Avellaneda', 'Аргентина'), -- GeoNames 7535637
  ('Bahía Blanca', 'Аргентина'), -- GeoNames 3865086
  ('Buenos Aires', 'Аргентина'), -- GeoNames 3435910
  ('Córdoba', 'Аргентина'), -- GeoNames 3860259
  ('Corrientes', 'Аргентина'), -- GeoNames 3435217
  ('José C. Paz', 'Аргентина'), -- GeoNames 12076997
  ('Laferrere', 'Аргентина'), -- GeoNames 3432555
  ('Mar del Plata', 'Аргентина'), -- GeoNames 3430863
  ('Merlo', 'Аргентина'), -- GeoNames 3430697
  ('Neuquén', 'Аргентина'), -- GeoNames 3843123
  ('Paraná', 'Аргентина'), -- GeoNames 3841956
  ('Posadas', 'Аргентина'), -- GeoNames 3429886
  ('Quilmes', 'Аргентина'), -- GeoNames 3429652
  ('Resistencia', 'Аргентина'), -- GeoNames 3429577
  ('Rosario', 'Аргентина'), -- GeoNames 3838583
  ('Salta', 'Аргентина'), -- GeoNames 3838233
  ('San Miguel de Tucumán', 'Аргентина'), -- GeoNames 3836873
  ('San Salvador de Jujuy', 'Аргентина'), -- GeoNames 3836564
  ('Santa Fe', 'Аргентина'), -- GeoNames 3836277
  ('Santiago del Estero', 'Аргентина'), -- GeoNames 3835869
  ('Абовян', 'Армения'), -- GeoNames 617026
  ('Арарат', 'Армения'), -- GeoNames 174991
  ('Армавир', 'Армения'), -- GeoNames 616631
  ('Арташат', 'Армения'), -- GeoNames 174979
  ('Артик', 'Армения'), -- GeoNames 616887
  ('Аштарак', 'Армения'), -- GeoNames 616877
  ('Вагаршапат', 'Армения'), -- GeoNames 616062
  ('Ванадзор', 'Армения'), -- GeoNames 616530
  ('Гавар', 'Армения'), -- GeoNames 616599
  ('Горис', 'Армения'), -- GeoNames 174895
  ('Гюмри', 'Армения'), -- GeoNames 616635
  ('Дилижан', 'Армения'), -- GeoNames 616752
  ('Ереван', 'Армения'), -- GeoNames 616052
  ('Иджеван', 'Армения'), -- GeoNames 616627
  ('Капан', 'Армения'), -- GeoNames 174875
  ('Масис', 'Армения'), -- GeoNames 616435
  ('Раздан', 'Армения'), -- GeoNames 616629
  ('Севан', 'Армения'), -- GeoNames 616250
  ('Чаренцаван', 'Армения'), -- GeoNames 616785
  ('Noord', 'Аруба'), -- GeoNames 3577159
  ('Oranjestad', 'Аруба'), -- GeoNames 3577154
  ('Santa Cruz', 'Аруба'), -- GeoNames 3577102
  ('Tanki Leendert', 'Аруба'), -- GeoNames 3577072
  ('Baghlān', 'Афганистан'), -- GeoNames 1147540
  ('Bagrām', 'Афганистан'), -- GeoNames 1147513
  ('Balkh', 'Афганистан'), -- GeoNames 1147290
  ('Bāmyān', 'Афганистан'), -- GeoNames 1147242
  ('Bāzārak', 'Афганистан'), -- GeoNames 1429434
  ('Gardez', 'Афганистан'), -- GeoNames 1141857
  ('Ghazni', 'Афганистан'), -- GeoNames 1141269
  ('Herāt', 'Афганистан'), -- GeoNames 1140026
  ('Jalālābād', 'Афганистан'), -- GeoNames 1139715
  ('Kabul', 'Афганистан'), -- GeoNames 1138958
  ('Kandahār', 'Афганистан'), -- GeoNames 1138336
  ('Khanabad', 'Афганистан'), -- GeoNames 1137168
  ('Khōst', 'Афганистан'), -- GeoNames 1136469
  ('Khulm', 'Афганистан'), -- GeoNames 1136575
  ('Kunduz', 'Афганистан'), -- GeoNames 1135689
  ('Maymana', 'Афганистан'), -- GeoNames 1133453
  ('Mazār-e Sharīf', 'Афганистан'), -- GeoNames 1133616
  ('Pul-e Khumrī', 'Афганистан'), -- GeoNames 1130490
  ('Shibirghān', 'Афганистан'), -- GeoNames 1125444
  ('Taloqan', 'Афганистан'), -- GeoNames 1123004
  ('Freeport', 'Багамы'), -- GeoNames 3572375
  ('Killarney', 'Багамы'), -- GeoNames 3572106
  ('Lucaya', 'Багамы'), -- GeoNames 3571971
  ('Nassau', 'Багамы'), -- GeoNames 3571824
  ('Bagerhat', 'Бангладеш'), -- GeoNames 1185281
  ('Bhatara', 'Бангладеш'), -- GeoNames 1209106
  ('Bogura', 'Бангладеш'), -- GeoNames 1337233
  ('Brāhmanbāria', 'Бангладеш'), -- GeoNames 1336142
  ('Chattogram', 'Бангладеш'), -- GeoNames 1205733
  ('Comilla', 'Бангладеш'), -- GeoNames 1185186
  ('Dhaka', 'Бангладеш'), -- GeoNames 1185241
  ('Gazipur', 'Бангладеш'), -- GeoNames 1200109
  ('Hāthazāri', 'Бангладеш'), -- GeoNames 1462674
  ('Kafrul', 'Бангладеш'), -- GeoNames 1199503
  ('Khulna', 'Бангладеш'), -- GeoNames 1336135
  ('Mohammadpur', 'Бангладеш'), -- GeoNames 1194041
  ('Nagar Naluākot', 'Бангладеш'), -- GeoNames 1193745
  ('Narsingdi', 'Бангладеш'), -- GeoNames 1185117
  ('Natore', 'Бангладеш'), -- GeoNames 7483813
  ('Rajshahi', 'Бангладеш'), -- GeoNames 1185128
  ('Rangpur', 'Бангладеш'), -- GeoNames 1185188
  ('Savar', 'Бангладеш'), -- GeoNames 1349452
  ('Shibganj', 'Бангладеш'), -- GeoNames 1185107
  ('Tungi', 'Бангладеш'), -- GeoNames 1185098
  ('Bridgetown', 'Барбадос'), -- GeoNames 3374036
  ('Al Muharraq', 'Бахрейн'), -- GeoNames 290332
  ('Ar Rifā‘', 'Бахрейн'), -- GeoNames 385038
  ('Dār Kulayb', 'Бахрейн'), -- GeoNames 290269
  ('Jidd Ḩafş', 'Бахрейн'), -- GeoNames 290215
  ('Madīnat ‘Īsá', 'Бахрейн'), -- GeoNames 290187
  ('Madīnat Ḩamad', 'Бахрейн'), -- GeoNames 290247
  ('Manama', 'Бахрейн'), -- GeoNames 290340
  ('Sitrah', 'Бахрейн'), -- GeoNames 290104
  ('Барановичи', 'Беларусь'), -- GeoNames 630429
  ('Берёза', 'Беларусь'), -- GeoNames 629454
  ('Бобруйск', 'Беларусь'), -- GeoNames 630468
  ('Борисов', 'Беларусь'), -- GeoNames 630376
  ('Брест', 'Беларусь'), -- GeoNames 629634
  ('Быхов', 'Беларусь'), -- GeoNames 629447
  ('Вилейка', 'Беларусь'), -- GeoNames 620181
  ('Витебск', 'Беларусь'), -- GeoNames 620127
  ('Волковыск', 'Беларусь'), -- GeoNames 620391
  ('Глубокое', 'Беларусь'), -- GeoNames 627908
  ('Гомель', 'Беларусь'), -- GeoNames 627907
  ('Горки', 'Беларусь'), -- GeoNames 627905
  ('Гродно', 'Беларусь'), -- GeoNames 627904
  ('Дзержинск', 'Беларусь'), -- GeoNames 628634
  ('Добруш', 'Беларусь'), -- GeoNames 629018
  ('Житковичи', 'Беларусь'), -- GeoNames 618815
  ('Жлобин', 'Беларусь'), -- GeoNames 618806
  ('Жодино', 'Беларусь'), -- GeoNames 618800
  ('Заславль', 'Беларусь'), -- GeoNames 619066
  ('Иваново', 'Беларусь'), -- GeoNames 627811
  ('Ивацевичи', 'Беларусь'), -- GeoNames 627800
  ('Калинковичи', 'Беларусь'), -- GeoNames 627751
  ('Кобрин', 'Беларусь'), -- GeoNames 627145
  ('Колодищи', 'Беларусь'), -- GeoNames 627083
  ('Кричев', 'Беларусь'), -- GeoNames 626450
  ('Лепель', 'Беларусь'), -- GeoNames 625743
  ('Лида', 'Беларусь'), -- GeoNames 626081
  ('Логойск', 'Беларусь'), -- GeoNames 625972
  ('Лунинец', 'Беларусь'), -- GeoNames 625818
  ('Марьина Горка', 'Беларусь'), -- GeoNames 625409
  ('Минск', 'Беларусь'), -- GeoNames 625144
  ('Могилёв', 'Беларусь'), -- GeoNames 625665
  ('Мозырь', 'Беларусь'), -- GeoNames 625324
  ('Молодечно', 'Беларусь'), -- GeoNames 625625
  ('Несвиж', 'Беларусь'), -- GeoNames 624700
  ('Новогрудок', 'Беларусь'), -- GeoNames 624785
  ('Новополоцк', 'Беларусь'), -- GeoNames 624784
  ('Орша', 'Беларусь'), -- GeoNames 624079
  ('Осиповичи', 'Беларусь'), -- GeoNames 624034
  ('Островец', 'Беларусь'), -- GeoNames 623941
  ('Ошмяны', 'Беларусь'), -- GeoNames 630515
  ('Пинск', 'Беларусь'), -- GeoNames 623549
  ('Полоцк', 'Беларусь'), -- GeoNames 623317
  ('Поставы', 'Беларусь'), -- GeoNames 623760
  ('Пружаны', 'Беларусь'), -- GeoNames 622997
  ('Речица', 'Беларусь'), -- GeoNames 622794
  ('Рогачев', 'Беларусь'), -- GeoNames 622739
  ('Светлогорск', 'Беларусь'), -- GeoNames 621074
  ('Слоним', 'Беларусь'), -- GeoNames 621754
  ('Слуцк', 'Беларусь'), -- GeoNames 621741
  ('Смолевичи', 'Беларусь'), -- GeoNames 621729
  ('Сморгонь', 'Беларусь'), -- GeoNames 621713
  ('Солигорск', 'Беларусь'), -- GeoNames 622428
  ('Столбцы', 'Беларусь'), -- GeoNames 621266
  ('Фаниполь', 'Беларусь'), -- GeoNames 6846555
  ('Щучин', 'Беларусь'), -- GeoNames 622113
  ('Belize City', 'Белиз'), -- GeoNames 3582677
  ('Belmopan', 'Белиз'), -- GeoNames 3582672
  ('Orange Walk', 'Белиз'), -- GeoNames 3581514
  ('San Ignacio', 'Белиз'), -- GeoNames 3581194
  ('San Pedro', 'Белиз'), -- GeoNames 3581164
  ('Aalst', 'Бельгия'), -- GeoNames 2803448
  ('Anderlecht', 'Бельгия'), -- GeoNames 2803201
  ('Antwerp', 'Бельгия'), -- GeoNames 2803138
  ('Brugge', 'Бельгия'), -- GeoNames 2800931
  ('Brussels', 'Бельгия'), -- GeoNames 2800866
  ('Charleroi', 'Бельгия'), -- GeoNames 2800481
  ('Deurne', 'Бельгия'), -- GeoNames 2799478
  ('Gent', 'Бельгия'), -- GeoNames 2797656
  ('Hasselt', 'Бельгия'), -- GeoNames 2796491
  ('Ixelles', 'Бельгия'), -- GeoNames 2795011
  ('Kortrijk', 'Бельгия'), -- GeoNames 2794055
  ('La Louvière', 'Бельгия'), -- GeoNames 2793508
  ('Leuven', 'Бельгия'), -- GeoNames 2792482
  ('Liège', 'Бельгия'), -- GeoNames 2792413
  ('Mechelen', 'Бельгия'), -- GeoNames 2791537
  ('Molenbeek-Saint-Jean', 'Бельгия'), -- GeoNames 2791018
  ('Mons', 'Бельгия'), -- GeoNames 2790869
  ('Namur', 'Бельгия'), -- GeoNames 2790471
  ('Schaerbeek', 'Бельгия'), -- GeoNames 2787149
  ('Uccle', 'Бельгия'), -- GeoNames 2785123
  ('Abomey', 'Бенин'), -- GeoNames 2395915
  ('Abomey-Calavi', 'Бенин'), -- GeoNames 2395914
  ('Bassila', 'Бенин'), -- GeoNames 2395261
  ('Bohicon', 'Бенин'), -- GeoNames 2395049
  ('Cové', 'Бенин'), -- GeoNames 2394814
  ('Djougou', 'Бенин'), -- GeoNames 2394560
  ('Ekpé', 'Бенин'), -- GeoNames 2394427
  ('Godomè', 'Бенин'), -- GeoNames 2394092
  ('Kandi', 'Бенин'), -- GeoNames 2393693
  ('Kérou', 'Бенин'), -- GeoNames 2393561
  ('Lokossa', 'Бенин'), -- GeoNames 2392897
  ('Malanville', 'Бенин'), -- GeoNames 2392837
  ('Natitingou', 'Бенин'), -- GeoNames 2392601
  ('Nikki', 'Бенин'), -- GeoNames 2392505
  ('Ouidah', 'Бенин'), -- GeoNames 2392308
  ('Parakou', 'Бенин'), -- GeoNames 2392204
  ('Pobé', 'Бенин'), -- GeoNames 2392108
  ('Porto-Novo', 'Бенин'), -- GeoNames 2392087
  ('Sakété', 'Бенин'), -- GeoNames 2392009
  ('Tchaourou', 'Бенин'), -- GeoNames 2391377
  ('Hamilton', 'Бермудские о-ва'), -- GeoNames 3573197
  ('Asenovgrad', 'Болгария'), -- GeoNames 733618
  ('Blagoevgrad', 'Болгария'), -- GeoNames 733191
  ('Burgas', 'Болгария'), -- GeoNames 732770
  ('Dobrich', 'Болгария'), -- GeoNames 726418
  ('Gabrovo', 'Болгария'), -- GeoNames 731549
  ('Haskovo', 'Болгария'), -- GeoNames 730435
  ('Kazanlak', 'Болгария'), -- GeoNames 730496
  ('Pazardzhik', 'Болгария'), -- GeoNames 728378
  ('Pernik', 'Болгария'), -- GeoNames 728330
  ('Pleven', 'Болгария'), -- GeoNames 728203
  ('Plovdiv', 'Болгария'), -- GeoNames 728193
  ('Ruse', 'Болгария'), -- GeoNames 727523
  ('Shumen', 'Болгария'), -- GeoNames 727233
  ('Sliven', 'Болгария'), -- GeoNames 727079
  ('Sofia', 'Болгария'), -- GeoNames 727011
  ('Stara Zagora', 'Болгария'), -- GeoNames 726848
  ('Varna', 'Болгария'), -- GeoNames 726050
  ('Veliko Tŭrnovo', 'Болгария'), -- GeoNames 725993
  ('Vratsa', 'Болгария'), -- GeoNames 725712
  ('Yambol', 'Болгария'), -- GeoNames 725578
  ('Caranavi', 'Боливия'), -- GeoNames 3922037
  ('Cochabamba', 'Боливия'), -- GeoNames 3919968
  ('Colcapirhua', 'Боливия'), -- GeoNames 3919902
  ('Guayaramerín', 'Боливия'), -- GeoNames 3915350
  ('Montero', 'Боливия'), -- GeoNames 3910027
  ('Oruro', 'Боливия'), -- GeoNames 3909234
  ('Potosí', 'Боливия'), -- GeoNames 3907584
  ('Quillacollo', 'Боливия'), -- GeoNames 3906791
  ('Riberalta', 'Боливия'), -- GeoNames 3906466
  ('Sacaba', 'Боливия'), -- GeoNames 3906194
  ('Santa Cruz de la Sierra', 'Боливия'), -- GeoNames 3904906
  ('Sipe Sipe', 'Боливия'), -- GeoNames 3904221
  ('Sucre', 'Боливия'), -- GeoNames 3903987
  ('Tarija', 'Боливия'), -- GeoNames 3903320
  ('Tiquipaya', 'Боливия'), -- GeoNames 3902949
  ('Trinidad', 'Боливия'), -- GeoNames 3902377
  ('Viacha', 'Боливия'), -- GeoNames 3901742
  ('Villamontes', 'Боливия'), -- GeoNames 3901547
  ('Vinto', 'Боливия'), -- GeoNames 3901435
  ('Yacuiba', 'Боливия'), -- GeoNames 3901178
  ('Kralendijk', 'Бонэйр, Синт-Эстатиус и Саба'), -- GeoNames 3513563
  ('Banja Luka', 'Босния и Герцеговина'), -- GeoNames 3204541
  ('Bihać', 'Босния и Герцеговина'), -- GeoNames 3204222
  ('Bijeljina', 'Босния и Герцеговина'), -- GeoNames 3204186
  ('Brčko', 'Босния и Герцеговина'), -- GeoNames 3203521
  ('Bugojno', 'Босния и Герцеговина'), -- GeoNames 3203099
  ('Cazin', 'Босния и Герцеговина'), -- GeoNames 3202822
  ('Doboj', 'Босния и Герцеговина'), -- GeoNames 3201984
  ('Goražde', 'Босния и Герцеговина'), -- GeoNames 3200396
  ('Ilidža', 'Босния и Герцеговина'), -- GeoNames 3199145
  ('Konjic', 'Босния и Герцеговина'), -- GeoNames 3337476
  ('Lukavac', 'Босния и Герцеговина'), -- GeoNames 3196079
  ('Mostar', 'Босния и Герцеговина'), -- GeoNames 3194828
  ('Prijedor', 'Босния и Герцеговина'), -- GeoNames 3192409
  ('Sarajevo', 'Босния и Герцеговина'), -- GeoNames 3191281
  ('Travnik', 'Босния и Герцеговина'), -- GeoNames 3188924
  ('Trebinje', 'Босния и Герцеговина'), -- GeoNames 3188893
  ('Tuzla', 'Босния и Герцеговина'), -- GeoNames 3188582
  ('Velika Kladuša', 'Босния и Герцеговина'), -- GeoNames 3188225
  ('Visoko', 'Босния и Герцеговина'), -- GeoNames 3187609
  ('Zenica', 'Босния и Герцеговина'), -- GeoNames 3186573
  ('Bobonong', 'Ботсвана'), -- GeoNames 933885
  ('Francistown', 'Ботсвана'), -- GeoNames 933778
  ('Gaborone', 'Ботсвана'), -- GeoNames 933773
  ('Kanye', 'Ботсвана'), -- GeoNames 933685
  ('Letlhakane', 'Ботсвана'), -- GeoNames 933535
  ('Lobatse', 'Ботсвана'), -- GeoNames 933521
  ('Mahalapye', 'Ботсвана'), -- GeoNames 933471
  ('Maun', 'Ботсвана'), -- GeoNames 933366
  ('Mmopone', 'Ботсвана'), -- GeoNames 1106213
  ('Mochudi', 'Ботсвана'), -- GeoNames 933340
  ('Mogoditshane', 'Ботсвана'), -- GeoNames 933331
  ('Molepolole', 'Ботсвана'), -- GeoNames 933305
  ('Mosopa', 'Ботсвана'), -- GeoNames 933271
  ('Palapye', 'Ботсвана'), -- GeoNames 933182
  ('Ramotswa', 'Ботсвана'), -- GeoNames 933141
  ('Selebi-Phikwe', 'Ботсвана'), -- GeoNames 933099
  ('Serowe', 'Ботсвана'), -- GeoNames 933088
  ('Thamaga', 'Ботсвана'), -- GeoNames 933018
  ('Tlokweng', 'Ботсвана'), -- GeoNames 933004
  ('Tonota', 'Ботсвана'), -- GeoNames 933000
  ('Belém', 'Бразилия'), -- GeoNames 3405870
  ('Belo Horizonte', 'Бразилия'), -- GeoNames 3470127
  ('Brasília', 'Бразилия'), -- GeoNames 3469058
  ('Campinas', 'Бразилия'), -- GeoNames 3467865
  ('Campo Grande', 'Бразилия'), -- GeoNames 3467747
  ('Curitiba', 'Бразилия'), -- GeoNames 3464975
  ('Duque de Caxias', 'Бразилия'), -- GeoNames 3464374
  ('Fortaleza', 'Бразилия'), -- GeoNames 3399415
  ('Goiânia', 'Бразилия'), -- GeoNames 3462377
  ('Guarulhos', 'Бразилия'), -- GeoNames 3461786
  ('Maceió', 'Бразилия'), -- GeoNames 3395981
  ('Manaus', 'Бразилия'), -- GeoNames 3663517
  ('Natal', 'Бразилия'), -- GeoNames 3394023
  ('Porto Alegre', 'Бразилия'), -- GeoNames 3452925
  ('Recife', 'Бразилия'), -- GeoNames 3390760
  ('Rio de Janeiro', 'Бразилия'), -- GeoNames 3451190
  ('Salvador', 'Бразилия'), -- GeoNames 3450554
  ('São Luís', 'Бразилия'), -- GeoNames 3388368
  ('São Paulo', 'Бразилия'), -- GeoNames 3448439
  ('Teresina', 'Бразилия'), -- GeoNames 3386496
  ('Bandar Seri Begawan', 'Бруней'), -- GeoNames 1820906
  ('Kuala Belait', 'Бруней'), -- GeoNames 1820491
  ('Liang', 'Бруней'), -- GeoNames 1820557
  ('Mentiri', 'Бруней'), -- GeoNames 1820635
  ('Sengkurong', 'Бруней'), -- GeoNames 1820575
  ('Serasa', 'Бруней'), -- GeoNames 1820574
  ('Tutong', 'Бруней'), -- GeoNames 1820071
  ('Banfora', 'Буркина-Фасо'), -- GeoNames 2362909
  ('Bobo-Dioulasso', 'Буркина-Фасо'), -- GeoNames 2362344
  ('Dédougou', 'Буркина-Фасо'), -- GeoNames 2361477
  ('Djibo', 'Буркина-Фасо'), -- GeoNames 2361177
  ('Dori', 'Буркина-Фасо'), -- GeoNames 2361082
  ('Fada N''gourma', 'Буркина-Фасо'), -- GeoNames 2360886
  ('Houndé', 'Буркина-Фасо'), -- GeoNames 2360073
  ('Kaya', 'Буркина-Фасо'), -- GeoNames 2359608
  ('Kongoussi', 'Буркина-Фасо'), -- GeoNames 2359142
  ('Koudougou', 'Буркина-Фасо'), -- GeoNames 2358946
  ('Koupéla', 'Буркина-Фасо'), -- GeoNames 2358738
  ('Léo', 'Буркина-Фасо'), -- GeoNames 2358382
  ('Nioko I', 'Буркина-Фасо'), -- GeoNames 2357109
  ('Ouagadougou', 'Буркина-Фасо'), -- GeoNames 2357048
  ('Ouahigouya', 'Буркина-Фасо'), -- GeoNames 2357043
  ('Pouytenga', 'Буркина-Фасо'), -- GeoNames 2356300
  ('Saaba', 'Буркина-Фасо'), -- GeoNames 2356157
  ('Saonré', 'Буркина-Фасо'), -- GeoNames 2355886
  ('Tenkodogo', 'Буркина-Фасо'), -- GeoNames 2354675
  ('Titao', 'Буркина-Фасо'), -- GeoNames 2354349
  ('Bubanza', 'Бурунди'), -- GeoNames 428515
  ('Bujumbura', 'Бурунди'), -- GeoNames 425378
  ('Cendajuru', 'Бурунди'), -- GeoNames 427204
  ('Cibitoke', 'Бурунди'), -- GeoNames 430021
  ('Gatumba', 'Бурунди'), -- GeoNames 425309
  ('Gitega', 'Бурунди'), -- GeoNames 426272
  ('Karusi', 'Бурунди'), -- GeoNames 428219
  ('Kayanza', 'Бурунди'), -- GeoNames 430952
  ('Kirundo', 'Бурунди'), -- GeoNames 432456
  ('Mpanda', 'Бурунди'), -- GeoNames 428632
  ('Ngozi', 'Бурунди'), -- GeoNames 430569
  ('Rumonge', 'Бурунди'), -- GeoNames 423549
  ('Vyanda', 'Бурунди'), -- GeoNames 421930
  ('Zanandore', 'Бурунди'), -- GeoNames 426423
  ('Phuntsholing', 'Бутан'), -- GeoNames 1252484
  ('Punākha', 'Бутан'), -- GeoNames 1252479
  ('Thimphu', 'Бутан'), -- GeoNames 1252416
  ('Tsirang', 'Бутан'), -- GeoNames 1252608
  ('Port-Vila', 'Вануату'), -- GeoNames 2135171
  ('Vatican City', 'Ватикан'), -- GeoNames 6691831
  ('Белфаст', 'Великобритания'), -- GeoNames 2655984
  ('Биркенхед', 'Великобритания'), -- GeoNames 2655613
  ('Бирмингем', 'Великобритания'), -- GeoNames 2655603
  ('Брадфорд', 'Великобритания'), -- GeoNames 2654993
  ('Бристоль', 'Великобритания'), -- GeoNames 2654675
  ('Глазго', 'Великобритания'), -- GeoNames 2648579
  ('Ислингтон', 'Великобритания'), -- GeoNames 2646003
  ('Кардифф', 'Великобритания'), -- GeoNames 2653822
  ('Кингстон-апон-Халл', 'Великобритания'), -- GeoNames 2645425
  ('Ковентри', 'Великобритания'), -- GeoNames 2652221
  ('Лестер', 'Великобритания'), -- GeoNames 2644668
  ('Ливерпуль', 'Великобритания'), -- GeoNames 2644210
  ('Лидс', 'Великобритания'), -- GeoNames 2644688
  ('Лондон', 'Великобритания'), -- GeoNames 2643743
  ('Манчестер', 'Великобритания'), -- GeoNames 2643123
  ('Ноттингем', 'Великобритания'), -- GeoNames 2641170
  ('Престон', 'Великобритания'), -- GeoNames 2639912
  ('Рединг', 'Великобритания'), -- GeoNames 2639577
  ('Шеффилд', 'Великобритания'), -- GeoNames 2638077
  ('Эдинбург', 'Великобритания'), -- GeoNames 2650225
  ('Békéscsaba', 'Венгрия'), -- GeoNames 722437
  ('Budapest', 'Венгрия'), -- GeoNames 3054643
  ('Debrecen', 'Венгрия'), -- GeoNames 721472
  ('Dunaújváros', 'Венгрия'), -- GeoNames 3053438
  ('Eger', 'Венгрия'), -- GeoNames 721239
  ('Érd', 'Венгрия'), -- GeoNames 3053281
  ('Győr', 'Венгрия'), -- GeoNames 3052009
  ('Kaposvár', 'Венгрия'), -- GeoNames 3050616
  ('Kecskemét', 'Венгрия'), -- GeoNames 3050434
  ('Miskolc', 'Венгрия'), -- GeoNames 717582
  ('Nyíregyháza', 'Венгрия'), -- GeoNames 716935
  ('Pécs', 'Венгрия'), -- GeoNames 3046526
  ('Sopron', 'Венгрия'), -- GeoNames 3045190
  ('Szeged', 'Венгрия'), -- GeoNames 715429
  ('Székesfehérvár', 'Венгрия'), -- GeoNames 3044774
  ('Szolnok', 'Венгрия'), -- GeoNames 715126
  ('Szombathely', 'Венгрия'), -- GeoNames 3044310
  ('Tatabánya', 'Венгрия'), -- GeoNames 3044082
  ('Veszprém', 'Венгрия'), -- GeoNames 3042929
  ('Zalaegerszeg', 'Венгрия'), -- GeoNames 3042638
  ('Alto Barinas', 'Венесуэла'), -- GeoNames 3487903
  ('Barcelona', 'Венесуэла'), -- GeoNames 3648559
  ('Barinas', 'Венесуэла'), -- GeoNames 3648546
  ('Barquisimeto', 'Венесуэла'), -- GeoNames 3648522
  ('Cabimas', 'Венесуэла'), -- GeoNames 3647651
  ('Caracas', 'Венесуэла'), -- GeoNames 3646738
  ('Ciudad Bolívar', 'Венесуэла'), -- GeoNames 3645532
  ('Ciudad Guayana', 'Венесуэла'), -- GeoNames 3645528
  ('Cumaná', 'Венесуэла'), -- GeoNames 3644768
  ('Los Teques', 'Венесуэла'), -- GeoNames 3633622
  ('Maracaibo', 'Венесуэла'), -- GeoNames 3633009
  ('Maracay', 'Венесуэла'), -- GeoNames 3632998
  ('Maturín', 'Венесуэла'), -- GeoNames 3778045
  ('Mérida', 'Венесуэла'), -- GeoNames 3632308
  ('Petare', 'Венесуэла'), -- GeoNames 3630297
  ('Puerto La Cruz', 'Венесуэла'), -- GeoNames 3629672
  ('San Cristóbal', 'Венесуэла'), -- GeoNames 3628473
  ('Santa Teresa del Tuy', 'Венесуэла'), -- GeoNames 3627047
  ('Turmero', 'Венесуэла'), -- GeoNames 3625829
  ('Valencia', 'Венесуэла'), -- GeoNames 3625549
  ('Road Town', 'Виргинские о-ва (Великобритания)'), -- GeoNames 3577430
  ('Charlotte Amalie', 'Виргинские о-ва (США)'), -- GeoNames 4795467
  ('Saint Croix', 'Виргинские о-ва (США)'), -- GeoNames 4796512
  ('Aileu', 'Восточный Тимор'), -- GeoNames 1651816
  ('Atsabe', 'Восточный Тимор'), -- GeoNames 1651079
  ('Baukau', 'Восточный Тимор'), -- GeoNames 1649539
  ('Dili', 'Восточный Тимор'), -- GeoNames 1645457
  ('Likisá', 'Восточный Тимор'), -- GeoNames 1637730
  ('Lospalos', 'Восточный Тимор'), -- GeoNames 1937274
  ('Maliana', 'Восточный Тимор'), -- GeoNames 1636670
  ('Maubara', 'Восточный Тимор'), -- GeoNames 1635826
  ('Suai', 'Восточный Тимор'), -- GeoNames 1626459
  ('Venilale', 'Восточный Тимор'), -- GeoNames 1943235
  ('Bắc Giang', 'Вьетнам'), -- GeoNames 1591527
  ('Biên Hòa', 'Вьетнам'), -- GeoNames 1587923
  ('Buôn Ma Thuột', 'Вьетнам'), -- GeoNames 1586896
  ('Cần Thơ', 'Вьетнам'), -- GeoNames 1586203
  ('Da Nang', 'Вьетнам'), -- GeoNames 1583992
  ('Dĩ An', 'Вьетнам'), -- GeoNames 1583518
  ('Haiphong', 'Вьетнам'), -- GeoNames 1581298
  ('Hanoi', 'Вьетнам'), -- GeoNames 1581130
  ('Ho Chi Minh City', 'Вьетнам'), -- GeoNames 1566083
  ('Huế', 'Вьетнам'), -- GeoNames 1580240
  ('Nam Định', 'Вьетнам'), -- GeoNames 1573517
  ('Nha Trang', 'Вьетнам'), -- GeoNames 1572151
  ('Qui Nhon', 'Вьетнам'), -- GeoNames 1568574
  ('Rạch Giá', 'Вьетнам'), -- GeoNames 1568510
  ('Thái Nguyên', 'Вьетнам'), -- GeoNames 1566319
  ('Thanh Hóa', 'Вьетнам'), -- GeoNames 1566166
  ('Thủ Đức', 'Вьетнам'), -- GeoNames 1565019
  ('Thuận An', 'Вьетнам'), -- GeoNames 12382296
  ('Vinh', 'Вьетнам'), -- GeoNames 1562798
  ('Vũng Tàu', 'Вьетнам'), -- GeoNames 1562414
  ('Akanda', 'Габон'), -- GeoNames 12640495
  ('Bitam', 'Габон'), -- GeoNames 2401578
  ('Franceville', 'Габон'), -- GeoNames 2400555
  ('Koulamoutou', 'Габон'), -- GeoNames 2399959
  ('Lambaréné', 'Габон'), -- GeoNames 2399888
  ('Libreville', 'Габон'), -- GeoNames 2399697
  ('Makokou', 'Габон'), -- GeoNames 2399371
  ('Moanda', 'Габон'), -- GeoNames 2398269
  ('Mouila', 'Габон'), -- GeoNames 2398073
  ('Ntoum', 'Габон'), -- GeoNames 2397169
  ('Owendo', 'Габон'), -- GeoNames 2396657
  ('Oyam', 'Габон'), -- GeoNames 2396651
  ('Oyem', 'Габон'), -- GeoNames 2396646
  ('Port-Gentil', 'Габон'), -- GeoNames 2396518
  ('Tchibanga', 'Габон'), -- GeoNames 2396253
  ('Arcahaie', 'Гаити'), -- GeoNames 3731088
  ('Cap-Haïtien', 'Гаити'), -- GeoNames 3728474
  ('Carrefour', 'Гаити'), -- GeoNames 6201369
  ('Cité Soleil', 'Гаити'), -- GeoNames 3740007
  ('Croix-des-Bouquets', 'Гаити'), -- GeoNames 3727135
  ('Delmas', 'Гаити'), -- GeoNames 3726786
  ('Dessalines', 'Гаити'), -- GeoNames 3726540
  ('Gonaïves', 'Гаити'), -- GeoNames 3724696
  ('Jacmel', 'Гаити'), -- GeoNames 3723779
  ('Jérémie', 'Гаити'), -- GeoNames 3723593
  ('Léogâne', 'Гаити'), -- GeoNames 3722286
  ('Les Cayes', 'Гаити'), -- GeoNames 3728097
  ('Miragoâne', 'Гаити'), -- GeoNames 3720824
  ('Pétionville', 'Гаити'), -- GeoNames 3719028
  ('Port-au-Prince', 'Гаити'), -- GeoNames 3718426
  ('Port-de-Paix', 'Гаити'), -- GeoNames 3718420
  ('Saint-Marc', 'Гаити'), -- GeoNames 3717588
  ('Saint-Michel de l''Atalaye', 'Гаити'), -- GeoNames 3717560
  ('Thomazeau', 'Гаити'), -- GeoNames 3716667
  ('Tigwav', 'Гаити'), -- GeoNames 3718962
  ('Georgetown', 'Гайана'), -- GeoNames 3378644
  ('Linden', 'Гайана'), -- GeoNames 3377408
  ('New Amsterdam', 'Гайана'), -- GeoNames 3376762
  ('Bakau', 'Гамбия'), -- GeoNames 2413920
  ('Bakoti', 'Гамбия'), -- GeoNames 2413915
  ('Banjul', 'Гамбия'), -- GeoNames 2413876
  ('Brikama', 'Гамбия'), -- GeoNames 2413753
  ('Brufut', 'Гамбия'), -- GeoNames 2413745
  ('Busumbala', 'Гамбия'), -- GeoNames 2413696
  ('Dippa Kunda', 'Гамбия'), -- GeoNames 2413565
  ('Faji Kunda', 'Гамбия'), -- GeoNames 2413525
  ('Farafenni', 'Гамбия'), -- GeoNames 2413515
  ('Gunjur', 'Гамбия'), -- GeoNames 2413419
  ('Kunkujang', 'Гамбия'), -- GeoNames 2412786
  ('Lamin', 'Гамбия'), -- GeoNames 2412749
  ('Manjai Kunda', 'Гамбия'), -- GeoNames 2412609
  ('Nema Kunku', 'Гамбия'), -- GeoNames 2412452
  ('New Jeshwang', 'Гамбия'), -- GeoNames 12640501
  ('Sanchaba', 'Гамбия'), -- GeoNames 2412186
  ('Serekunda', 'Гамбия'), -- GeoNames 2411989
  ('Sukuta', 'Гамбия'), -- GeoNames 2411880
  ('Talinding', 'Гамбия'), -- GeoNames 12640502
  ('Welingara', 'Гамбия'), -- GeoNames 2411700
  ('Accra', 'Гана'), -- GeoNames 2306104
  ('Amanfrom', 'Гана'), -- GeoNames 2304848
  ('Ashaiman', 'Гана'), -- GeoNames 2304121
  ('Atsiaman', 'Гана'), -- GeoNames 2306079
  ('Cape Coast', 'Гана'), -- GeoNames 2302357
  ('Ho', 'Гана'), -- GeoNames 2300379
  ('Hohoe', 'Гана'), -- GeoNames 2300372
  ('Japekrom', 'Гана'), -- GeoNames 2300182
  ('Koforidua', 'Гана'), -- GeoNames 2299522
  ('Kumasi', 'Гана'), -- GeoNames 2298890
  ('Medina Estates', 'Гана'), -- GeoNames 2298330
  ('Obuase', 'Гана'), -- GeoNames 2296606
  ('Sekondi', 'Гана'), -- GeoNames 11808941
  ('Sekondi-Takoradi', 'Гана'), -- GeoNames 2295458
  ('Sunyani', 'Гана'), -- GeoNames 2295021
  ('Takoradi', 'Гана'), -- GeoNames 2294915
  ('Tamale', 'Гана'), -- GeoNames 2294877
  ('Tema', 'Гана'), -- GeoNames 2294700
  ('Tema New Town', 'Гана'), -- GeoNames 11205476
  ('Twifu Praso', 'Гана'), -- GeoNames 2294308
  ('Baie-Mahault', 'Гваделупа'), -- GeoNames 3579767
  ('Basse-Terre', 'Гваделупа'), -- GeoNames 3579732
  ('Capesterre-Belle-Eau', 'Гваделупа'), -- GeoNames 3579585
  ('Le Gosier', 'Гваделупа'), -- GeoNames 3578978
  ('Le Moule', 'Гваделупа'), -- GeoNames 3578967
  ('Les Abymes', 'Гваделупа'), -- GeoNames 3578959
  ('Petit-Bourg', 'Гваделупа'), -- GeoNames 3578682
  ('Pointe-à-Pitre', 'Гваделупа'), -- GeoNames 3578599
  ('Sainte-Anne', 'Гваделупа'), -- GeoNames 3578466
  ('Sainte-Rose', 'Гваделупа'), -- GeoNames 3578447
  ('Chichicastenango', 'Гватемала'), -- GeoNames 3598655
  ('Chimaltenango', 'Гватемала'), -- GeoNames 3598572
  ('Chinautla', 'Гватемала'), -- GeoNames 3598529
  ('Chiquimula', 'Гватемала'), -- GeoNames 3598465
  ('Coatepeque', 'Гватемала'), -- GeoNames 3598122
  ('Cobán', 'Гватемала'), -- GeoNames 3598119
  ('Escuintla', 'Гватемала'), -- GeoNames 3595803
  ('Guatemala City', 'Гватемала'), -- GeoNames 3598132
  ('Jalapa', 'Гватемала'), -- GeoNames 3595237
  ('Jutiapa', 'Гватемала'), -- GeoNames 3595069
  ('Malacatán', 'Гватемала'), -- GeoNames 3592753
  ('Mixco', 'Гватемала'), -- GeoNames 3592519
  ('Petapa', 'Гватемала'), -- GeoNames 3591415
  ('Puerto Barrios', 'Гватемала'), -- GeoNames 3591062
  ('Quetzaltenango', 'Гватемала'), -- GeoNames 3590979
  ('San Juan Sacatepéquez', 'Гватемала'), -- GeoNames 3589885
  ('Santa Lucía Cotzumalguapa', 'Гватемала'), -- GeoNames 3589289
  ('Totonicapán', 'Гватемала'), -- GeoNames 3588258
  ('Villa Canales', 'Гватемала'), -- GeoNames 3587923
  ('Villa Nueva', 'Гватемала'), -- GeoNames 3587902
  ('Boké', 'Гвинея'), -- GeoNames 2422924
  ('Camayenne', 'Гвинея'), -- GeoNames 2422488
  ('Conakry', 'Гвинея'), -- GeoNames 2422465
  ('Coyah', 'Гвинея'), -- GeoNames 2422457
  ('Dixinn', 'Гвинея'), -- GeoNames 2421820
  ('Dubréka', 'Гвинея'), -- GeoNames 2421535
  ('Faranah', 'Гвинея'), -- GeoNames 2421273
  ('Fria', 'Гвинея'), -- GeoNames 2420884
  ('Gueckedou', 'Гвинея'), -- GeoNames 2420562
  ('Kamsar', 'Гвинея'), -- GeoNames 2416402
  ('Kankan', 'Гвинея'), -- GeoNames 2419992
  ('Kindia', 'Гвинея'), -- GeoNames 2419533
  ('Kissidougou', 'Гвинея'), -- GeoNames 2419472
  ('Kolaboui', 'Гвинея'), -- GeoNames 13562381
  ('Labé', 'Гвинея'), -- GeoNames 2418362
  ('Macenta', 'Гвинея'), -- GeoNames 2417988
  ('Mamou', 'Гвинея'), -- GeoNames 2417833
  ('Manéah', 'Гвинея'), -- GeoNames 2417786
  ('Nzérékoré', 'Гвинея'), -- GeoNames 2416969
  ('Siguiri', 'Гвинея'), -- GeoNames 2415703
  ('Bafatá', 'Гвинея-Бисау'), -- GeoNames 2375254
  ('Bissau', 'Гвинея-Бисау'), -- GeoNames 2374775
  ('Contumo', 'Гвинея-Бисау'), -- GeoNames 2373235
  ('Gabú', 'Гвинея-Бисау'), -- GeoNames 2372532
  ('Plaque', 'Гвинея-Бисау'), -- GeoNames 2370740
  ('Quelele', 'Гвинея-Бисау'), -- GeoNames 2370458
  ('Reino de Antula', 'Гвинея-Бисау'), -- GeoNames 2370318
  ('Reino de Bandim', 'Гвинея-Бисау'), -- GeoNames 2370317
  ('Xitole', 'Гвинея-Бисау'), -- GeoNames 2368657
  ('Берлин', 'Германия'), -- GeoNames 2950159
  ('Билефельд', 'Германия'), -- GeoNames 2949186
  ('Бонн', 'Германия'), -- GeoNames 2946447
  ('Бохум', 'Германия'), -- GeoNames 2947416
  ('Бремен', 'Германия'), -- GeoNames 2944388
  ('Вупперталь', 'Германия'), -- GeoNames 2805753
  ('Гамбург', 'Германия'), -- GeoNames 2911298
  ('Ганновер', 'Германия'), -- GeoNames 2910831
  ('Дортмунд', 'Германия'), -- GeoNames 2935517
  ('Дрезден', 'Германия'), -- GeoNames 2935022
  ('Дуйсбург', 'Германия'), -- GeoNames 2934691
  ('Дюссельдорф', 'Германия'), -- GeoNames 2934246
  ('Кёльн', 'Германия'), -- GeoNames 2886242
  ('Лейпциг', 'Германия'), -- GeoNames 2879139
  ('Мюнстер', 'Германия'), -- GeoNames 2867543
  ('Мюнхен', 'Германия'), -- GeoNames 2867714
  ('Нюрнберг', 'Германия'), -- GeoNames 2861650
  ('Франкфурт-на-Майне', 'Германия'), -- GeoNames 2925533
  ('Штутгарт', 'Германия'), -- GeoNames 2825297
  ('Эссен', 'Германия'), -- GeoNames 2928810
  ('Saint Peter Port', 'Гернси'), -- GeoNames 3042287
  ('Gibraltar', 'Гибралтар'), -- GeoNames 2411585
  ('Catacamas', 'Гондурас'), -- GeoNames 3613974
  ('Choloma', 'Гондурас'), -- GeoNames 3613533
  ('Ciudad Choluteca', 'Гондурас'), -- GeoNames 3613528
  ('Comayagua', 'Гондурас'), -- GeoNames 3613321
  ('Danlí', 'Гондурас'), -- GeoNames 3612907
  ('El Negrito', 'Гондурас'), -- GeoNames 3611150
  ('El Progreso', 'Гондурас'), -- GeoNames 3610613
  ('La Ceiba', 'Гондурас'), -- GeoNames 3608248
  ('Olanchito', 'Гондурас'), -- GeoNames 3604251
  ('Omoa', 'Гондурас'), -- GeoNames 3604229
  ('Puerto Cortez', 'Гондурас'), -- GeoNames 3600026
  ('Quimistán', 'Гондурас'), -- GeoNames 3602952
  ('San Pedro de Copán', 'Гондурас'), -- GeoNames 3601787
  ('San Pedro Sula', 'Гондурас'), -- GeoNames 3601782
  ('Santa Cruz de Yojoa', 'Гондурас'), -- GeoNames 3601627
  ('Siguatepeque', 'Гондурас'), -- GeoNames 3601311
  ('Sonaguera', 'Гондурас'), -- GeoNames 3601211
  ('Tegucigalpa', 'Гондурас'), -- GeoNames 3600949
  ('Tocoa', 'Гондурас'), -- GeoNames 3600704
  ('Aberdeen', 'Гонконг (САР)'), -- GeoNames 1819757
  ('Fanling', 'Гонконг (САР)'), -- GeoNames 1819873
  ('Hong Kong', 'Гонконг (САР)'), -- GeoNames 1819729
  ('Kowloon City', 'Гонконг (САР)'), -- GeoNames 1819607
  ('Kwai Chung', 'Гонконг (САР)'), -- GeoNames 1819595
  ('Ma On Shan', 'Гонконг (САР)'), -- GeoNames 1819400
  ('Sha Tin', 'Гонконг (САР)'), -- GeoNames 1818920
  ('Sham Shui Po', 'Гонконг (САР)'), -- GeoNames 1818953
  ('Tai Po', 'Гонконг (САР)'), -- GeoNames 1818673
  ('Tin Shui Wai', 'Гонконг (САР)'), -- GeoNames 1818558
  ('Tseung Kwan O', 'Гонконг (САР)'), -- GeoNames 1818506
  ('Tsing Yi Town', 'Гонконг (САР)'), -- GeoNames 1818483
  ('Tsuen Wan', 'Гонконг (САР)'), -- GeoNames 1818209
  ('Tuen Mun', 'Гонконг (САР)'), -- GeoNames 1818446
  ('Victoria', 'Гонконг (САР)'), -- GeoNames 1931681
  ('Wan Chai', 'Гонконг (САР)'), -- GeoNames 1818379
  ('Wong Tai Sin', 'Гонконг (САР)'), -- GeoNames 1818304
  ('Yuen Long', 'Гонконг (САР)'), -- GeoNames 1818225
  ('Yuen Long Kau Hui', 'Гонконг (САР)'), -- GeoNames 1818223
  ('Yuen Long San Hui', 'Гонконг (САР)'), -- GeoNames 1818222
  ('Saint George''s', 'Гренада'), -- GeoNames 3579925
  ('Nuuk', 'Гренландия'), -- GeoNames 3421319
  ('Афины', 'Греция'), -- GeoNames 264371
  ('Волос', 'Греция'), -- GeoNames 251833
  ('Ираклион', 'Греция'), -- GeoNames 261745
  ('Каламария', 'Греция'), -- GeoNames 736083
  ('Каллифея', 'Греция'), -- GeoNames 261414
  ('Лариса', 'Греция'), -- GeoNames 258576
  ('Патра', 'Греция'), -- GeoNames 255683
  ('Перистерион', 'Греция'), -- GeoNames 255524
  ('Пирей', 'Греция'), -- GeoNames 255274
  ('Салоники', 'Греция'), -- GeoNames 734077
  ('Acharnés', 'Греция'), -- GeoNames 265488
  ('Évosmos', 'Греция'), -- GeoNames 736291
  ('Glyfáda', 'Греция'), -- GeoNames 262036
  ('Ílion', 'Греция'), -- GeoNames 256601
  ('Ilioúpoli', 'Греция'), -- GeoNames 8310138
  ('Keratsíni', 'Греция'), -- GeoNames 260204
  ('Khalándrion', 'Греция'), -- GeoNames 260172
  ('Maroúsi', 'Греция'), -- GeoNames 265243
  ('Néa Smýrni', 'Греция'), -- GeoNames 256575
  ('Níkaia', 'Греция'), -- GeoNames 256429
  ('Ахалцихе', 'Грузия'), -- GeoNames 615860
  ('Батуми', 'Грузия'), -- GeoNames 615532
  ('Гори', 'Грузия'), -- GeoNames 614455
  ('Зестафони', 'Грузия'), -- GeoNames 610864
  ('Зугдиди', 'Грузия'), -- GeoNames 610824
  ('Кобулети', 'Грузия'), -- GeoNames 613762
  ('Кутаиси', 'Грузия'), -- GeoNames 613607
  ('Марнеули', 'Грузия'), -- GeoNames 613074
  ('Новый Афон', 'Грузия'), -- GeoNames 615912
  ('Поти', 'Грузия'), -- GeoNames 612366
  ('Рустави', 'Грузия'), -- GeoNames 612287
  ('Самтредиа', 'Грузия'), -- GeoNames 612126
  ('Сухум', 'Грузия'), -- GeoNames 611847
  ('Тбилиси', 'Грузия'), -- GeoNames 611717
  ('Телави', 'Грузия'), -- GeoNames 611694
  ('Хашури', 'Грузия'), -- GeoNames 613988
  ('Цхинвали', 'Грузия'), -- GeoNames 611403
  ('Dededo Village', 'Гуам'), -- GeoNames 4043909
  ('Hagåtña', 'Гуам'), -- GeoNames 4044012
  ('Mangilao Village', 'Гуам'), -- GeoNames 7268049
  ('Tamuning-Tumon-Harmon Village', 'Гуам'), -- GeoNames 4038659
  ('Yigo Village', 'Гуам'), -- GeoNames 4038794
  ('Aalborg', 'Дания'), -- GeoNames 2624886
  ('Århus', 'Дания'), -- GeoNames 2624652
  ('Avedøre', 'Дания'), -- GeoNames 2624427
  ('Copenhagen', 'Дания'), -- GeoNames 2618425
  ('Esbjerg', 'Дания'), -- GeoNames 2622447
  ('Frederiksberg', 'Дания'), -- GeoNames 2621942
  ('Greve', 'Дания'), -- GeoNames 2621215
  ('Hedensted', 'Дания'), -- GeoNames 2620583
  ('Herning', 'Дания'), -- GeoNames 2620425
  ('Horsens', 'Дания'), -- GeoNames 2619771
  ('Hørsholm', 'Дания'), -- GeoNames 2619856
  ('Hvidovre', 'Дания'), -- GeoNames 2619528
  ('Klinteby Frihed', 'Дания'), -- GeoNames 2618741
  ('Kolding', 'Дания'), -- GeoNames 2618528
  ('Næstved', 'Дания'), -- GeoNames 2616038
  ('Odense', 'Дания'), -- GeoNames 2615876
  ('Randers', 'Дания'), -- GeoNames 2615006
  ('Roskilde', 'Дания'), -- GeoNames 2614481
  ('Silkeborg', 'Дания'), -- GeoNames 2614030
  ('Vejle', 'Дания'), -- GeoNames 2610613
  ('Saint Helier', 'Джерси'), -- GeoNames 3042091
  ('Ali Sabih', 'Джибути'), -- GeoNames 225284
  ('Arta', 'Джибути'), -- GeoNames 225037
  ('Balbala', 'Джибути'), -- GeoNames 7648070
  ('Dikhil', 'Джибути'), -- GeoNames 223890
  ('Djibouti', 'Джибути'), -- GeoNames 223817
  ('Obock', 'Джибути'), -- GeoNames 221527
  ('Tadjoura', 'Джибути'), -- GeoNames 220782
  ('Roseau', 'Доминика'), -- GeoNames 3575635
  ('Azua', 'Доминиканская Республика'), -- GeoNames 3512208
  ('Bajos de Haina', 'Доминиканская Республика'), -- GeoNames 3512128
  ('Baní', 'Доминиканская Республика'), -- GeoNames 3512067
  ('Bonao', 'Доминиканская Республика'), -- GeoNames 3511233
  ('La Romana', 'Доминиканская Республика'), -- GeoNames 3500957
  ('La Vega', 'Доминиканская Республика'), -- GeoNames 3509382
  ('Mao', 'Доминиканская Республика'), -- GeoNames 3496831
  ('Moca', 'Доминиканская Республика'), -- GeoNames 3496331
  ('Puerto Plata', 'Доминиканская Республика'), -- GeoNames 3493175
  ('Punta Cana', 'Доминиканская Республика'), -- GeoNames 3494242
  ('Salvaleón de Higüey', 'Доминиканская Республика'), -- GeoNames 3493240
  ('San Cristóbal', 'Доминиканская Республика'), -- GeoNames 3511540
  ('San Francisco de Macorís', 'Доминиканская Республика'), -- GeoNames 3493146
  ('San Juan de la Maguana', 'Доминиканская Республика'), -- GeoNames 3493081
  ('San Pedro de Macorís', 'Доминиканская Республика'), -- GeoNames 3493032
  ('Santa Cruz de Barahona', 'Доминиканская Республика'), -- GeoNames 3492985
  ('Santiago de los Caballeros', 'Доминиканская Республика'), -- GeoNames 3492914
  ('Santo Domingo', 'Доминиканская Республика'), -- GeoNames 3492908
  ('Santo Domingo Este', 'Доминиканская Республика'), -- GeoNames 8601412
  ('Santo Domingo Oeste', 'Доминиканская Республика'), -- GeoNames 7874116
  ('6th of October City', 'Египет'), -- GeoNames 353219
  ('Al Fayyum', 'Египет'), -- GeoNames 361320
  ('Al Khuşūş', 'Египет'), -- GeoNames 360890
  ('Al Maḩallah al Kubrá', 'Египет'), -- GeoNames 360829
  ('Al Mansurah', 'Египет'), -- GeoNames 360761
  ('Alexandria', 'Египет'), -- GeoNames 361058
  ('Assiut', 'Египет'), -- GeoNames 359783
  ('Aswān', 'Египет'), -- GeoNames 359792
  ('Cairo', 'Египет'), -- GeoNames 360630
  ('Damanhur', 'Египет'), -- GeoNames 358448
  ('Esna', 'Египет'), -- GeoNames 355449
  ('Giza', 'Египет'), -- GeoNames 360995
  ('Ismailia', 'Египет'), -- GeoNames 361055
  ('Kom Ombo', 'Египет'), -- GeoNames 353802
  ('Luxor', 'Египет'), -- GeoNames 360502
  ('Port Said', 'Египет'), -- GeoNames 358619
  ('Shubrā al Khaymah', 'Египет'), -- GeoNames 349076
  ('Suez', 'Египет'), -- GeoNames 359796
  ('Tanta', 'Египет'), -- GeoNames 347497
  ('Zagazig', 'Египет'), -- GeoNames 359493
  ('Chililabombwe', 'Замбия'), -- GeoNames 919544
  ('Chingola', 'Замбия'), -- GeoNames 919009
  ('Chipata', 'Замбия'), -- GeoNames 918702
  ('Choma', 'Замбия'), -- GeoNames 917748
  ('Chunga', 'Замбия'), -- GeoNames 13132725
  ('Kabwe', 'Замбия'), -- GeoNames 916095
  ('Kafue', 'Замбия'), -- GeoNames 915883
  ('Kalulushi', 'Замбия'), -- GeoNames 914959
  ('Kasama', 'Замбия'), -- GeoNames 912764
  ('Kitwe', 'Замбия'), -- GeoNames 911148
  ('Livingstone', 'Замбия'), -- GeoNames 910111
  ('Luanshya', 'Замбия'), -- GeoNames 909863
  ('Lusaka', 'Замбия'), -- GeoNames 909137
  ('Mansa', 'Замбия'), -- GeoNames 907770
  ('Mazabuka', 'Замбия'), -- GeoNames 907111
  ('Mongu', 'Замбия'), -- GeoNames 906054
  ('Mufulira', 'Замбия'), -- GeoNames 905395
  ('Namalombwe', 'Замбия'), -- GeoNames 13132732
  ('Ndola', 'Замбия'), -- GeoNames 901344
  ('Solwezi', 'Замбия'), -- GeoNames 897045
  ('Boujdour', 'Западная Сахара'), -- GeoNames 2463029
  ('Dakhla', 'Западная Сахара'), -- GeoNames 2463447
  ('El Marsa', 'Западная Сахара'), -- GeoNames 2461993
  ('Laayoune', 'Западная Сахара'), -- GeoNames 2462881
  ('Beitbridge', 'Зимбабве'), -- GeoNames 895269
  ('Bindura', 'Зимбабве'), -- GeoNames 895061
  ('Bulawayo', 'Зимбабве'), -- GeoNames 894701
  ('Chegutu', 'Зимбабве'), -- GeoNames 894239
  ('Chinhoyi', 'Зимбабве'), -- GeoNames 893697
  ('Chiredzi', 'Зимбабве'), -- GeoNames 893485
  ('Chitungwiza', 'Зимбабве'), -- GeoNames 1106542
  ('Gweru', 'Зимбабве'), -- GeoNames 890422
  ('Harare', 'Зимбабве'), -- GeoNames 890299
  ('Hwange', 'Зимбабве'), -- GeoNames 889942
  ('Kadoma', 'Зимбабве'), -- GeoNames 889453
  ('Kwekwe', 'Зимбабве'), -- GeoNames 888710
  ('Marondera', 'Зимбабве'), -- GeoNames 886990
  ('Masvingo', 'Зимбабве'), -- GeoNames 886763
  ('Mutare', 'Зимбабве'), -- GeoNames 884979
  ('Norton', 'Зимбабве'), -- GeoNames 884141
  ('Redcliff', 'Зимбабве'), -- GeoNames 882599
  ('Rusape', 'Зимбабве'), -- GeoNames 882100
  ('Ruwa', 'Зимбабве'), -- GeoNames 882009
  ('Zvishavane', 'Зимбабве'), -- GeoNames 878549
  ('Ashdod', 'Израиль'), -- GeoNames 295629
  ('Ashkelon', 'Израиль'), -- GeoNames 295620
  ('Bat Yam', 'Израиль'), -- GeoNames 295548
  ('Beersheba', 'Израиль'), -- GeoNames 295530
  ('Bet Shemesh', 'Израиль'), -- GeoNames 295432
  ('Bnei Brak', 'Израиль'), -- GeoNames 295514
  ('Hadera', 'Израиль'), -- GeoNames 294946
  ('Haifa', 'Израиль'), -- GeoNames 294801
  ('Herzliya', 'Израиль'), -- GeoNames 294778
  ('H̱olon', 'Израиль'), -- GeoNames 294751
  ('Jerusalem', 'Израиль'), -- GeoNames 281184
  ('Kfar Saba', 'Израиль'), -- GeoNames 294514
  ('Lod', 'Израиль'), -- GeoNames 294421
  ('Modi‘in Makkabbim Re‘ut', 'Израиль'), -- GeoNames 282926
  ('Netanya', 'Израиль'), -- GeoNames 294071
  ('Petaẖ Tiqva', 'Израиль'), -- GeoNames 293918
  ('Ramat Gan', 'Израиль'), -- GeoNames 293788
  ('Reẖovot', 'Израиль'), -- GeoNames 293725
  ('Rishon LeTsiyyon', 'Израиль'), -- GeoNames 293703
  ('Tel Aviv', 'Израиль'), -- GeoNames 293397
  ('Ahmedabad', 'Индия'), -- GeoNames 1279233
  ('Bengaluru', 'Индия'), -- GeoNames 1277333
  ('Bhopal', 'Индия'), -- GeoNames 1275841
  ('Chennai', 'Индия'), -- GeoNames 1264527
  ('Coimbatore', 'Индия'), -- GeoNames 1273865
  ('Delhi', 'Индия'), -- GeoNames 1273294
  ('Hyderabad', 'Индия'), -- GeoNames 1269843
  ('Indore', 'Индия'), -- GeoNames 1269743
  ('Jaipur', 'Индия'), -- GeoNames 1269515
  ('Kanpur', 'Индия'), -- GeoNames 1267995
  ('Kolkata', 'Индия'), -- GeoNames 1275004
  ('Lucknow', 'Индия'), -- GeoNames 1264733
  ('Mumbai', 'Индия'), -- GeoNames 1275339
  ('Nagpur', 'Индия'), -- GeoNames 1262180
  ('New Delhi', 'Индия'), -- GeoNames 1261481
  ('Pimpri-Chinchwad', 'Индия'), -- GeoNames 7626690
  ('Pune', 'Индия'), -- GeoNames 1259229
  ('Rasapūdipalem', 'Индия'), -- GeoNames 1258393
  ('Surat', 'Индия'), -- GeoNames 1255364
  ('Thāne', 'Индия'), -- GeoNames 1254661
  ('Vadodara', 'Индия'), -- GeoNames 1253573
  ('Bandar Lampung', 'Индонезия'), -- GeoNames 1624917
  ('Bandung', 'Индонезия'), -- GeoNames 1650357
  ('Batam', 'Индонезия'), -- GeoNames 6295587
  ('Bekasi', 'Индонезия'), -- GeoNames 1649378
  ('Bogor', 'Индонезия'), -- GeoNames 1648473
  ('Depok', 'Индонезия'), -- GeoNames 1645524
  ('Jakarta', 'Индонезия'), -- GeoNames 1642911
  ('Jepara', 'Индонезия'), -- GeoNames 1642548
  ('Makassar', 'Индонезия'), -- GeoNames 1622786
  ('Malang', 'Индонезия'), -- GeoNames 1636722
  ('Medan', 'Индонезия'), -- GeoNames 1214520
  ('Padang', 'Индонезия'), -- GeoNames 1633419
  ('Palembang', 'Индонезия'), -- GeoNames 1633070
  ('Pekanbaru', 'Индонезия'), -- GeoNames 1631761
  ('Samarinda', 'Индонезия'), -- GeoNames 1629001
  ('Semarang', 'Индонезия'), -- GeoNames 1627896
  ('South Tangerang', 'Индонезия'), -- GeoNames 8581443
  ('Surabaya', 'Индонезия'), -- GeoNames 1625822
  ('Tangerang', 'Индонезия'), -- GeoNames 1625084
  ('Tasikmalaya', 'Индонезия'), -- GeoNames 1624647
  ('‘Ajlūn', 'Иордания'), -- GeoNames 250799
  ('Al Jubayhah', 'Иордания'), -- GeoNames 250637
  ('Amman', 'Иордания'), -- GeoNames 250441
  ('Aqaba', 'Иордания'), -- GeoNames 250774
  ('Ar Ramthā', 'Иордания'), -- GeoNames 250336
  ('As Salţ', 'Иордания'), -- GeoNames 250258
  ('Az̧ Z̧ulayl', 'Иордания'), -- GeoNames 10861986
  ('Irbid', 'Иордания'), -- GeoNames 248946
  ('Jarash', 'Иордания'), -- GeoNames 248875
  ('Khuraybat as Sūq', 'Иордания'), -- GeoNames 248460
  ('Ma''an', 'Иордания'), -- GeoNames 248382
  ('Mādabā', 'Иордания'), -- GeoNames 248370
  ('Mafraq', 'Иордания'), -- GeoNames 250582
  ('Marj Al Hamam', 'Иордания'), -- GeoNames 13308287
  ('Rukban', 'Иордания'), -- GeoNames 11428685
  ('Russeifa', 'Иордания'), -- GeoNames 7838895
  ('Saḩāb', 'Иордания'), -- GeoNames 247105
  ('Ṣuwayliḥ', 'Иордания'), -- GeoNames 13286467
  ('Wādī as Sīr', 'Иордания'), -- GeoNames 246013
  ('Zarqa', 'Иордания'), -- GeoNames 250090
  ('Abū al-Kahṣīb', 'Ирак'), -- GeoNames 13631407
  ('Abū Ghurayb', 'Ирак'), -- GeoNames 100077
  ('Al ‘Amārah', 'Ирак'), -- GeoNames 99608
  ('Al Diwaniyah', 'Ирак'), -- GeoNames 99762
  ('Al Hillah', 'Ирак'), -- GeoNames 99347
  ('Al Madīnah', 'Ирак'), -- GeoNames 99106
  ('Al-Kut', 'Ирак'), -- GeoNames 99131
  ('Baghdad', 'Ирак'), -- GeoNames 98182
  ('Basrah', 'Ирак'), -- GeoNames 99532
  ('Dihok', 'Ирак'), -- GeoNames 96994
  ('Erbil', 'Ирак'), -- GeoNames 95446
  ('Karbala', 'Ирак'), -- GeoNames 94824
  ('Kelar', 'Ирак'), -- GeoNames 95005
  ('Kirkuk', 'Ирак'), -- GeoNames 94787
  ('Mosul', 'Ирак'), -- GeoNames 99072
  ('Najaf', 'Ирак'), -- GeoNames 98860
  ('Nasiriyah', 'Ирак'), -- GeoNames 98854
  ('Sadr City', 'Ирак'), -- GeoNames 7802746
  ('Sulaymaniyah', 'Ирак'), -- GeoNames 98463
  ('Zaxo', 'Ирак'), -- GeoNames 89570
  ('Ahvaz', 'Иран'), -- GeoNames 144448
  ('Arāk', 'Иран'), -- GeoNames 143127
  ('Ardabīl', 'Иран'), -- GeoNames 143083
  ('Bandar Abbas', 'Иран'), -- GeoNames 141681
  ('Eslamshahr', 'Иран'), -- GeoNames 449504
  ('Hamadān', 'Иран'), -- GeoNames 132144
  ('Isfahan', 'Иран'), -- GeoNames 418863
  ('Karaj', 'Иран'), -- GeoNames 128747
  ('Kerman', 'Иран'), -- GeoNames 128234
  ('Kermanshah', 'Иран'), -- GeoNames 128226
  ('Mashhad', 'Иран'), -- GeoNames 124665
  ('Orūmīyeh', 'Иран'), -- GeoNames 121801
  ('Qom', 'Иран'), -- GeoNames 119208
  ('Rasht', 'Иран'), -- GeoNames 118743
  ('Shiraz', 'Иран'), -- GeoNames 115019
  ('Tabriz', 'Иран'), -- GeoNames 113646
  ('Tehran', 'Иран'), -- GeoNames 112931
  ('Yazd', 'Иран'), -- GeoNames 111822
  ('Zahedan', 'Иран'), -- GeoNames 1159301
  ('Zanjan', 'Иран'), -- GeoNames 111453
  ('An Muileann gCearr', 'Ирландия'), -- GeoNames 2962361
  ('Athlone', 'Ирландия'), -- GeoNames 3313472
  ('Bray', 'Ирландия'), -- GeoNames 2966022
  ('Carlow', 'Ирландия'), -- GeoNames 2965768
  ('Cork', 'Ирландия'), -- GeoNames 2965140
  ('Douglas', 'Ирландия'), -- GeoNames 2964690
  ('Drogheda', 'Ирландия'), -- GeoNames 2964661
  ('Droichead Nua', 'Ирландия'), -- GeoNames 2962290
  ('Dublin', 'Ирландия'), -- GeoNames 2964574
  ('Dún Laoghaire', 'Ирландия'), -- GeoNames 2964506
  ('Dundalk', 'Ирландия'), -- GeoNames 2964540
  ('Ennis', 'Ирландия'), -- GeoNames 2964405
  ('Galway', 'Ирландия'), -- GeoNames 2964180
  ('Limerick', 'Ирландия'), -- GeoNames 2962943
  ('Navan', 'Ирландия'), -- GeoNames 2962308
  ('Portlaoise', 'Ирландия'), -- GeoNames 2962026
  ('Swords', 'Ирландия'), -- GeoNames 2961297
  ('Tallaght', 'Ирландия'), -- GeoNames 2961284
  ('Tralee', 'Ирландия'), -- GeoNames 2961123
  ('Waterford', 'Ирландия'), -- GeoNames 2960992
  ('Akureyri', 'Исландия'), -- GeoNames 2633274
  ('Hafnarfjörður', 'Исландия'), -- GeoNames 3416706
  ('Keflavík', 'Исландия'), -- GeoNames 3415496
  ('Kópavogur', 'Исландия'), -- GeoNames 3415212
  ('Reykjanesbær', 'Исландия'), -- GeoNames 8644037
  ('Reykjavík', 'Исландия'), -- GeoNames 3413829
  ('Аликанте', 'Испания'), -- GeoNames 2521978
  ('Барселона', 'Испания'), -- GeoNames 3128760
  ('Бильбао', 'Испания'), -- GeoNames 3128026
  ('Валенсия', 'Испания'), -- GeoNames 2509954
  ('Вальядолид', 'Испания'), -- GeoNames 3106672
  ('Виго', 'Испания'), -- GeoNames 3105976
  ('Витория-Гастейс', 'Испания'), -- GeoNames 3104499
  ('Гранада', 'Испания'), -- GeoNames 2517117
  ('Кордова', 'Испания'), -- GeoNames 2519240
  ('Ла-Корунья', 'Испания'), -- GeoNames 3119841
  ('Лас-Пальмас-де-Гран-Канария', 'Испания'), -- GeoNames 2515270
  ('Мадрид', 'Испания'), -- GeoNames 3117735
  ('Малага', 'Испания'), -- GeoNames 2514256
  ('Мурсия', 'Испания'), -- GeoNames 2513416
  ('Оспиталет-де-Льобрегат', 'Испания'), -- GeoNames 3120619
  ('Пальма', 'Испания'), -- GeoNames 2512989
  ('Сарагоса', 'Испания'), -- GeoNames 3104324
  ('Севилья', 'Испания'), -- GeoNames 2510911
  ('Хихон', 'Испания'), -- GeoNames 3121424
  ('Эльч', 'Испания'), -- GeoNames 2518559
  ('Бари', 'Италия'), -- GeoNames 3182351
  ('Болонья', 'Италия'), -- GeoNames 3181928
  ('Брешиа', 'Италия'), -- GeoNames 3181554
  ('Верона', 'Италия'), -- GeoNames 3164527
  ('Генуя', 'Италия'), -- GeoNames 3176219
  ('Катания', 'Италия'), -- GeoNames 2525068
  ('Мессина', 'Италия'), -- GeoNames 2524170
  ('Милан', 'Италия'), -- GeoNames 3173435
  ('Модена', 'Италия'), -- GeoNames 3173331
  ('Неаполь', 'Италия'), -- GeoNames 3172394
  ('Падуя', 'Италия'), -- GeoNames 3171728
  ('Палермо', 'Италия'), -- GeoNames 2523920
  ('Парма', 'Италия'), -- GeoNames 3171457
  ('Прато', 'Италия'), -- GeoNames 3169921
  ('Реджо-ди-Калабрия', 'Италия'), -- GeoNames 2523630
  ('Рим', 'Италия'), -- GeoNames 3169070
  ('Таранто', 'Италия'), -- GeoNames 3165926
  ('Триест', 'Италия'), -- GeoNames 3165185
  ('Турин', 'Италия'), -- GeoNames 3165524
  ('Флоренция', 'Италия'), -- GeoNames 3176959
  ('‘Amrān', 'Йемен'), -- GeoNames 78428
  ('Aden', 'Йемен'), -- GeoNames 415189
  ('Al Bayda', 'Йемен'), -- GeoNames 79836
  ('Al Ḩudaydah', 'Йемен'), -- GeoNames 79415
  ('Ataq', 'Йемен'), -- GeoNames 77726
  ('Bājil', 'Йемен'), -- GeoNames 77408
  ('Bayt al Faqīh', 'Йемен'), -- GeoNames 76991
  ('Dhamār', 'Йемен'), -- GeoNames 76184
  ('Dhī as Sufāl', 'Йемен'), -- GeoNames 76154
  ('Ḩajjah', 'Йемен'), -- GeoNames 75337
  ('Ibb', 'Йемен'), -- GeoNames 74477
  ('Laḩij', 'Йемен'), -- GeoNames 73560
  ('Mukalla', 'Йемен'), -- GeoNames 78754
  ('Sa''dah', 'Йемен'), -- GeoNames 71334
  ('Saḩar', 'Йемен'), -- GeoNames 71273
  ('Sanaa', 'Йемен'), -- GeoNames 71137
  ('Sayyān', 'Йемен'), -- GeoNames 70979
  ('Taiz', 'Йемен'), -- GeoNames 70225
  ('Yarīm', 'Йемен'), -- GeoNames 69559
  ('Zabīd', 'Йемен'), -- GeoNames 69500
  ('Assomada', 'Кабо-Верде'), -- GeoNames 3374888
  ('Espargos', 'Кабо-Верде'), -- GeoNames 8521418
  ('Mindelo', 'Кабо-Верде'), -- GeoNames 3374462
  ('Praia', 'Кабо-Верде'), -- GeoNames 3374333
  ('Aktau', 'Казахстан'), -- GeoNames 610612
  ('Aktobe', 'Казахстан'), -- GeoNames 610611
  ('Almaty', 'Казахстан'), -- GeoNames 1526384
  ('Astana', 'Казахстан'), -- GeoNames 1526273
  ('Atyrau', 'Казахстан'), -- GeoNames 610529
  ('Ekibastuz', 'Казахстан'), -- GeoNames 1524325
  ('Karagandy', 'Казахстан'), -- GeoNames 609655
  ('Kokshetau', 'Казахстан'), -- GeoNames 1522203
  ('Kostanay', 'Казахстан'), -- GeoNames 1519928
  ('Kyzylorda', 'Казахстан'), -- GeoNames 1519922
  ('Oral', 'Казахстан'), -- GeoNames 608668
  ('Pavlodar', 'Казахстан'), -- GeoNames 1520240
  ('Petropavl', 'Казахстан'), -- GeoNames 1520172
  ('Rudnyy', 'Казахстан'), -- GeoNames 1519843
  ('Semey', 'Казахстан'), -- GeoNames 1519422
  ('Shymkent', 'Казахстан'), -- GeoNames 1518980
  ('Taraz', 'Казахстан'), -- GeoNames 1516905
  ('Temirtau', 'Казахстан'), -- GeoNames 1518262
  ('Turkistan', 'Казахстан'), -- GeoNames 1517945
  ('Ust-Kamenogorsk', 'Казахстан'), -- GeoNames 1520316
  ('Anlong Veaeng', 'Камбоджа'), -- GeoNames 1831898
  ('Battambang', 'Камбоджа'), -- GeoNames 1831797
  ('Bavet', 'Камбоджа'), -- GeoNames 1829516
  ('Dangkao', 'Камбоджа'), -- GeoNames 1830784
  ('Kampong Cham', 'Камбоджа'), -- GeoNames 1831173
  ('Kampong Chhnang', 'Камбоджа'), -- GeoNames 1831167
  ('Kampong Speu', 'Камбоджа'), -- GeoNames 1831133
  ('Kandoeng', 'Камбоджа'), -- GeoNames 1828090
  ('Kep', 'Камбоджа'), -- GeoNames 1830467
  ('Koh Kong', 'Камбоджа'), -- GeoNames 1830468
  ('Paoy Paet', 'Камбоджа'), -- GeoNames 1830194
  ('Phnom Penh', 'Камбоджа'), -- GeoNames 1821306
  ('Phumĭ Véal Srê', 'Камбоджа'), -- GeoNames 1822906
  ('Phumĭ Yoŭl Toŭng', 'Камбоджа'), -- GeoNames 1822827
  ('Preaek Prasab', 'Камбоджа'), -- GeoNames 1825978
  ('Pursat', 'Камбоджа'), -- GeoNames 1822768
  ('Siem Reap', 'Камбоджа'), -- GeoNames 1822214
  ('Sihanoukville', 'Камбоджа'), -- GeoNames 1831142
  ('Ta Khmau', 'Камбоджа'), -- GeoNames 1821935
  ('Takeo', 'Камбоджа'), -- GeoNames 1821940
  ('Bafoussam', 'Камерун'), -- GeoNames 2235189
  ('Bamenda', 'Камерун'), -- GeoNames 2234974
  ('Bertoua', 'Камерун'), -- GeoNames 2234359
  ('Buea', 'Камерун'), -- GeoNames 2233410
  ('Douala', 'Камерун'), -- GeoNames 2232593
  ('Dschang', 'Камерун'), -- GeoNames 2232444
  ('Ébolowa', 'Камерун'), -- GeoNames 2232283
  ('Edéa', 'Камерун'), -- GeoNames 2232239
  ('Foumban', 'Камерун'), -- GeoNames 2231506
  ('Kousséri', 'Камерун'), -- GeoNames 2229798
  ('Kribi', 'Камерун'), -- GeoNames 2229761
  ('Kumba', 'Камерун'), -- GeoNames 2229752
  ('Kumbo', 'Камерун'), -- GeoNames 2229748
  ('Limbe', 'Камерун'), -- GeoNames 2229411
  ('Maroua', 'Камерун'), -- GeoNames 2228373
  ('Mbalmayo', 'Камерун'), -- GeoNames 2228079
  ('Ngaoundéré', 'Камерун'), -- GeoNames 2224827
  ('Nkongsamba', 'Камерун'), -- GeoNames 2223763
  ('Tiko', 'Камерун'), -- GeoNames 2221504
  ('Yaoundé', 'Камерун'), -- GeoNames 2220957
  ('Brampton', 'Канада'), -- GeoNames 5907364
  ('Calgary', 'Канада'), -- GeoNames 5913490
  ('Edmonton', 'Канада'), -- GeoNames 5946768
  ('Etobicoke', 'Канада'), -- GeoNames 5950268
  ('Gatineau', 'Канада'), -- GeoNames 5959974
  ('Halifax', 'Канада'), -- GeoNames 6324729
  ('Hamilton', 'Канада'), -- GeoNames 5969782
  ('Laval', 'Канада'), -- GeoNames 6050610
  ('London', 'Канада'), -- GeoNames 6058560
  ('Markham', 'Канада'), -- GeoNames 6066513
  ('Mississauga', 'Канада'), -- GeoNames 6075357
  ('Montréal', 'Канада'), -- GeoNames 6077243
  ('Ottawa', 'Канада'), -- GeoNames 6094817
  ('Québec', 'Канада'), -- GeoNames 6325494
  ('Surrey', 'Канада'), -- GeoNames 6159905
  ('Toronto', 'Канада'), -- GeoNames 6167865
  ('Vancouver', 'Канада'), -- GeoNames 6173331
  ('Vaughan', 'Канада'), -- GeoNames 6173577
  ('Victoria', 'Канада'), -- GeoNames 6174041
  ('Winnipeg', 'Канада'), -- GeoNames 6183235
  ('Al Khawr', 'Катар'), -- GeoNames 289962
  ('Al Wakrah', 'Катар'), -- GeoNames 289915
  ('Ar Rayyān', 'Катар'), -- GeoNames 289888
  ('Az̧ Z̧a‘āyin', 'Катар'), -- GeoNames 289847
  ('Doha', 'Катар'), -- GeoNames 290030
  ('Lusail', 'Катар'), -- GeoNames 13512674
  ('Mu‘aydhir Rawḑat Rāshid', 'Катар'), -- GeoNames 289716
  ('Nu‘ayjah', 'Катар'), -- GeoNames 289698
  ('Umm Ghuwaylīnah', 'Катар'), -- GeoNames 289545
  ('Umm Şalāl Muḩammad', 'Катар'), -- GeoNames 289523
  ('Eldoret', 'Кения'), -- GeoNames 198629
  ('Garissa', 'Кения'), -- GeoNames 197745
  ('Jomvu', 'Кения'), -- GeoNames 195915
  ('Juja', 'Кения'), -- GeoNames 8299780
  ('Kakamega', 'Кения'), -- GeoNames 195272
  ('Karuri', 'Кения'), -- GeoNames 193624
  ('Kikuyu', 'Кения'), -- GeoNames 192126
  ('Kisumu', 'Кения'), -- GeoNames 191245
  ('Kitale', 'Кения'), -- GeoNames 191220
  ('Limuru', 'Кения'), -- GeoNames 189386
  ('Matuga', 'Кения'), -- GeoNames 187269
  ('Mombasa', 'Кения'), -- GeoNames 186301
  ('Mwala', 'Кения'), -- GeoNames 185131
  ('Nairobi', 'Кения'), -- GeoNames 184745
  ('Naivasha', 'Кения'), -- GeoNames 184707
  ('Nakuru', 'Кения'), -- GeoNames 184622
  ('Ongata Rongai', 'Кения'), -- GeoNames 189723
  ('Ruiru', 'Кения'), -- GeoNames 181032
  ('Thika', 'Кения'), -- GeoNames 179330
  ('Aglantziá', 'Кипр'), -- GeoNames 146619
  ('Aradíppou', 'Кипр'), -- GeoNames 146796
  ('Égkomi', 'Кипр'), -- GeoNames 146638
  ('Famagusta', 'Кипр'), -- GeoNames 146617
  ('Germasógeia', 'Кипр'), -- GeoNames 145963
  ('Káto Lakatámeia', 'Кипр'), -- GeoNames 146523
  ('Káto Polemídia', 'Кипр'), -- GeoNames 146516
  ('Kyrenia', 'Кипр'), -- GeoNames 146412
  ('Larnaca', 'Кипр'), -- GeoNames 146400
  ('Limassol', 'Кипр'), -- GeoNames 146384
  ('Mórfou', 'Кипр'), -- GeoNames 146286
  ('Nicosia', 'Кипр'), -- GeoNames 146268
  ('Paphos', 'Кипр'), -- GeoNames 146214
  ('Protaras', 'Кипр'), -- GeoNames 18918
  ('Stróvolos', 'Кипр'), -- GeoNames 146054
  ('Balykchy', 'Киргизия'), -- GeoNames 1527004
  ('Batken', 'Киргизия'), -- GeoNames 1528735
  ('Bazar-Korgon', 'Киргизия'), -- GeoNames 1528717
  ('Belovodskoye', 'Киргизия'), -- GeoNames 1528702
  ('Bishkek', 'Киргизия'), -- GeoNames 1528675
  ('Iradan', 'Киргизия'), -- GeoNames 1528283
  ('Kara Suu', 'Киргизия'), -- GeoNames 1528091
  ('Kara-Balta', 'Киргизия'), -- GeoNames 1528182
  ('Kara-Kul’', 'Киргизия'), -- GeoNames 1528124
  ('Karakol', 'Киргизия'), -- GeoNames 1528121
  ('Kyzyl-Kyya', 'Киргизия'), -- GeoNames 1527719
  ('Manas', 'Киргизия'), -- GeoNames 1528249
  ('Naryn', 'Киргизия'), -- GeoNames 1527592
  ('Osh', 'Киргизия'), -- GeoNames 1527534
  ('Razzakov', 'Киргизия'), -- GeoNames 1222662
  ('Suzak', 'Киргизия'), -- GeoNames 1527317
  ('Talas', 'Киргизия'), -- GeoNames 1527299
  ('Tash-Kumyr', 'Киргизия'), -- GeoNames 1527260
  ('Tokmok', 'Киргизия'), -- GeoNames 1527199
  ('Uzgen', 'Киргизия'), -- GeoNames 1527513
  ('Tarawa', 'Кирибати'), -- GeoNames 2110257
  ('Beijing', 'Китай'), -- GeoNames 1816670
  ('Chengdu', 'Китай'), -- GeoNames 1815286
  ('Chongqing', 'Китай'), -- GeoNames 1814906
  ('Dalian', 'Китай'), -- GeoNames 1814087
  ('Dongguan', 'Китай'), -- GeoNames 1812545
  ('Foshan', 'Китай'), -- GeoNames 1811103
  ('Guangzhou', 'Китай'), -- GeoNames 1809858
  ('Hangzhou', 'Китай'), -- GeoNames 1808926
  ('Harbin', 'Китай'), -- GeoNames 2037013
  ('Hefei', 'Китай'), -- GeoNames 1808722
  ('Jinan', 'Китай'), -- GeoNames 1805753
  ('Nanjing', 'Китай'), -- GeoNames 1799962
  ('Shanghai', 'Китай'), -- GeoNames 1796236
  ('Shenyang', 'Китай'), -- GeoNames 2034937
  ('Shenzhen', 'Китай'), -- GeoNames 1795565
  ('Tianjin', 'Китай'), -- GeoNames 1792947
  ('Weifang', 'Китай'), -- GeoNames 1791681
  ('Wuhan', 'Китай'), -- GeoNames 1791247
  ('Wuzhong', 'Китай'), -- GeoNames 1790842
  ('Xi’an', 'Китай'), -- GeoNames 1790630
  ('Changam-ch’on', 'КНДР'), -- GeoNames 2045220
  ('Chongjin', 'КНДР'), -- GeoNames 2044757
  ('Haeju', 'КНДР'), -- GeoNames 1877615
  ('Hamhŭng', 'КНДР'), -- GeoNames 1877449
  ('Hŭngnam', 'КНДР'), -- GeoNames 1877030
  ('Hyesan', 'КНДР'), -- GeoNames 2043837
  ('Kaech’ŏn', 'КНДР'), -- GeoNames 1876401
  ('Kaesŏng', 'КНДР'), -- GeoNames 1876373
  ('Kanggye', 'КНДР'), -- GeoNames 2043572
  ('Man’gyŏngdae-ri', 'КНДР'), -- GeoNames 1874533
  ('Namp’o', 'КНДР'), -- GeoNames 1873757
  ('Paech’ŏn-ŭp', 'КНДР'), -- GeoNames 1873014
  ('Pyongyang', 'КНДР'), -- GeoNames 1871859
  ('Sariwŏn-si', 'КНДР'), -- GeoNames 1870883
  ('Sinp’o', 'КНДР'), -- GeoNames 2040959
  ('Sinŭiju', 'КНДР'), -- GeoNames 2040893
  ('Songnim-ni', 'КНДР'), -- GeoNames 1869446
  ('Sunch’ŏn', 'КНДР'), -- GeoNames 1869012
  ('Tŏkch’ŏn', 'КНДР'), -- GeoNames 1868144
  ('Wŏnsan', 'КНДР'), -- GeoNames 1866923
  ('West Island', 'Кокосовые о-ва'), -- GeoNames 7304591
  ('Barranquilla', 'Колумбия'), -- GeoNames 3689147
  ('Bello', 'Колумбия'), -- GeoNames 3688928
  ('Bogotá', 'Колумбия'), -- GeoNames 3688689
  ('Bucaramanga', 'Колумбия'), -- GeoNames 3688465
  ('Buenaventura', 'Колумбия'), -- GeoNames 3688452
  ('Cali', 'Колумбия'), -- GeoNames 3687925
  ('Cartagena', 'Колумбия'), -- GeoNames 3687238
  ('Cúcuta', 'Колумбия'), -- GeoNames 3685533
  ('Ibagué', 'Колумбия'), -- GeoNames 3680656
  ('Manizales', 'Колумбия'), -- GeoNames 3675443
  ('Medellín', 'Колумбия'), -- GeoNames 3674962
  ('Montería', 'Колумбия'), -- GeoNames 3674453
  ('Neiva', 'Колумбия'), -- GeoNames 3673899
  ('Pasto', 'Колумбия'), -- GeoNames 3672778
  ('Pereira', 'Колумбия'), -- GeoNames 3672486
  ('Santa Marta', 'Колумбия'), -- GeoNames 3668605
  ('Soacha', 'Колумбия'), -- GeoNames 3667905
  ('Soledad', 'Колумбия'), -- GeoNames 3667849
  ('Valledupar', 'Колумбия'), -- GeoNames 3666304
  ('Villavicencio', 'Колумбия'), -- GeoNames 3665900
  ('Fomboni', 'Коморы'), -- GeoNames 921889
  ('Moroni', 'Коморы'), -- GeoNames 921772
  ('Moutsamoudou', 'Коморы'), -- GeoNames 921753
  ('Bouansa', 'Конго - Браззавиль'), -- GeoNames 2258604
  ('Brazzaville', 'Конго - Браззавиль'), -- GeoNames 2260535
  ('Dolisie', 'Конго - Браззавиль'), -- GeoNames 2258261
  ('Gamboma', 'Конго - Браззавиль'), -- GeoNames 2259947
  ('Impfondo', 'Конго - Браззавиль'), -- GeoNames 2259655
  ('Kayes', 'Конго - Браззавиль'), -- GeoNames 2259383
  ('Loandjili', 'Конго - Браззавиль'), -- GeoNames 2258378
  ('Loudima', 'Конго - Браззавиль'), -- GeoNames 2258248
  ('Loutété', 'Конго - Браззавиль'), -- GeoNames 2258080
  ('Makoua', 'Конго - Браззавиль'), -- GeoNames 2257879
  ('Mindouli', 'Конго - Браззавиль'), -- GeoNames 2565524
  ('Mossaka', 'Конго - Браззавиль'), -- GeoNames 2256900
  ('Mossendjo', 'Конго - Браззавиль'), -- GeoNames 2256895
  ('Mouyondzi', 'Конго - Браззавиль'), -- GeoNames 2257329
  ('Nkayi', 'Конго - Браззавиль'), -- GeoNames 8521334
  ('Ouesso', 'Конго - Браззавиль'), -- GeoNames 2255564
  ('Owando', 'Конго - Браззавиль'), -- GeoNames 2255542
  ('Oyo', 'Конго - Браззавиль'), -- GeoNames 2569660
  ('Pointe-Noire', 'Конго - Браззавиль'), -- GeoNames 2255414
  ('Sibiti', 'Конго - Браззавиль'), -- GeoNames 2255285
  ('Boma', 'Конго - Киншаса'), -- GeoNames 2316702
  ('Bukavu', 'Конго - Киншаса'), -- GeoNames 217831
  ('Bunia', 'Конго - Киншаса'), -- GeoNames 217695
  ('Butembo', 'Конго - Киншаса'), -- GeoNames 217562
  ('Isiro', 'Конго - Киншаса'), -- GeoNames 215771
  ('Kananga', 'Конго - Киншаса'), -- GeoNames 214481
  ('Kikwit', 'Конго - Киншаса'), -- GeoNames 2314705
  ('Kindu', 'Конго - Киншаса'), -- GeoNames 212902
  ('Kinshasa', 'Конго - Киншаса'), -- GeoNames 2314302
  ('Kisangani', 'Конго - Киншаса'), -- GeoNames 212730
  ('Kolwezi', 'Конго - Киншаса'), -- GeoNames 922773
  ('Likasi', 'Конго - Киншаса'), -- GeoNames 922741
  ('Lubumbashi', 'Конго - Киншаса'), -- GeoNames 922704
  ('Masina', 'Конго - Киншаса'), -- GeoNames 2593460
  ('Matadi', 'Конго - Киншаса'), -- GeoNames 2313002
  ('Mbandaka', 'Конго - Киншаса'), -- GeoNames 2312895
  ('Mbuji-Mayi', 'Конго - Киншаса'), -- GeoNames 209228
  ('Mwene', 'Конго - Киншаса'), -- GeoNames 8461573
  ('Tshikapa', 'Конго - Киншаса'), -- GeoNames 204953
  ('Uvira', 'Конго - Киншаса'), -- GeoNames 204405
  ('Deçan', 'Косово'), -- GeoNames 791580
  ('Dragash', 'Косово'), -- GeoNames 791122
  ('Ferizaj', 'Косово'), -- GeoNames 784759
  ('Gjakovë', 'Косово'), -- GeoNames 791646
  ('Gjilan', 'Косово'), -- GeoNames 790674
  ('Glogovac', 'Косово'), -- GeoNames 790701
  ('Istok', 'Косово'), -- GeoNames 789996
  ('Leposaviq', 'Косово'), -- GeoNames 788731
  ('Llazicë', 'Косово'), -- GeoNames 788470
  ('Mitrovicë', 'Косово'), -- GeoNames 789225
  ('Orahovac', 'Косово'), -- GeoNames 787456
  ('Pejë', 'Косово'), -- GeoNames 787157
  ('Podujeva', 'Косово'), -- GeoNames 786950
  ('Pristina', 'Косово'), -- GeoNames 786714
  ('Prizren', 'Косово'), -- GeoNames 786712
  ('Shtime', 'Косово'), -- GeoNames 785485
  ('Suva Reka', 'Косово'), -- GeoNames 785238
  ('Vitina', 'Косово'), -- GeoNames 784372
  ('Vushtrri', 'Косово'), -- GeoNames 784097
  ('Zvečan', 'Косово'), -- GeoNames 783770
  ('Alajuela', 'Коста-Рика'), -- GeoNames 3624955
  ('Cartago', 'Коста-Рика'), -- GeoNames 3624370
  ('Chacarita', 'Коста-Рика'), -- GeoNames 3624288
  ('Curridabat', 'Коста-Рика'), -- GeoNames 3623977
  ('Liberia', 'Коста-Рика'), -- GeoNames 3623076
  ('Limón', 'Коста-Рика'), -- GeoNames 3622247
  ('Paraíso', 'Коста-Рика'), -- GeoNames 3622547
  ('Puntarenas', 'Коста-Рика'), -- GeoNames 3622228
  ('Purral', 'Коста-Рика'), -- GeoNames 3622217
  ('Quesada', 'Коста-Рика'), -- GeoNames 3622190
  ('San Isidro', 'Коста-Рика'), -- GeoNames 3621889
  ('San José', 'Коста-Рика'), -- GeoNames 3621849
  ('San Juan', 'Коста-Рика'), -- GeoNames 3621819
  ('San Miguel', 'Коста-Рика'), -- GeoNames 3621753
  ('San Pedro', 'Коста-Рика'), -- GeoNames 3621717
  ('San Rafael Abajo', 'Коста-Рика'), -- GeoNames 3621659
  ('San Vicente', 'Коста-Рика'), -- GeoNames 3621505
  ('San Vicente de Moravia', 'Коста-Рика'), -- GeoNames 6612154
  ('Turrialba', 'Коста-Рика'), -- GeoNames 3621184
  ('Abengourou', 'Кот-д’Ивуар'), -- GeoNames 2293549
  ('Abidjan', 'Кот-д’Ивуар'), -- GeoNames 2293538
  ('Abobo', 'Кот-д’Ивуар'), -- GeoNames 2293521
  ('Anyama', 'Кот-д’Ивуар'), -- GeoNames 2292852
  ('Bondoukou', 'Кот-д’Ивуар'), -- GeoNames 2291136
  ('Bonon', 'Кот-д’Ивуар'), -- GeoNames 7849539
  ('Bouaké', 'Кот-д’Ивуар'), -- GeoNames 2290956
  ('Dabou', 'Кот-д’Ивуар'), -- GeoNames 2290582
  ('Daloa', 'Кот-д’Ивуар'), -- GeoNames 2290486
  ('Divo', 'Кот-д’Ивуар'), -- GeoNames 2289887
  ('Duekoué', 'Кот-д’Ивуар'), -- GeoNames 2289549
  ('Gagnoa', 'Кот-д’Ивуар'), -- GeoNames 2288829
  ('Korhogo', 'Кот-д’Ивуар'), -- GeoNames 2286304
  ('Koumassi', 'Кот-д’Ивуар'), -- GeoNames 2285853
  ('Man', 'Кот-д’Ивуар'), -- GeoNames 2284647
  ('Marcory', 'Кот-д’Ивуар'), -- GeoNames 2595323
  ('San-Pédro', 'Кот-д’Ивуар'), -- GeoNames 2282006
  ('Sinfra', 'Кот-д’Ивуар'), -- GeoNames 2281606
  ('Soubré', 'Кот-д’Ивуар'), -- GeoNames 2596935
  ('Yamoussoukro', 'Кот-д’Ивуар'), -- GeoNames 2279755
  ('Arroyo Naranjo', 'Куба'), -- GeoNames 3568342
  ('Bayamo', 'Куба'), -- GeoNames 3567597
  ('Camagüey', 'Куба'), -- GeoNames 3566067
  ('Cárdenas', 'Куба'), -- GeoNames 3565432
  ('Ciego de Ávila', 'Куба'), -- GeoNames 3564178
  ('Cienfuegos', 'Куба'), -- GeoNames 3564124
  ('Fontanar', 'Куба'), -- GeoNames 3558729
  ('Guanabacoa', 'Куба'), -- GeoNames 3557846
  ('Guantánamo', 'Куба'), -- GeoNames 3557689
  ('Havana', 'Куба'), -- GeoNames 3553478
  ('Holguín', 'Куба'), -- GeoNames 3556969
  ('Las Tunas', 'Куба'), -- GeoNames 3550598
  ('Manzanillo', 'Куба'), -- GeoNames 3547867
  ('Matanzas', 'Куба'), -- GeoNames 3547398
  ('Palma Soriano', 'Куба'), -- GeoNames 3545064
  ('Pinar del Río', 'Куба'), -- GeoNames 3544091
  ('San Miguel del Padrón', 'Куба'), -- GeoNames 3538803
  ('Sancti Spíritus', 'Куба'), -- GeoNames 3540667
  ('Santa Clara', 'Куба'), -- GeoNames 3537906
  ('Santiago de Cuba', 'Куба'), -- GeoNames 3536729
  ('Ad Dasmah', 'Кувейт'), -- GeoNames 285856
  ('Al Aḩmadī', 'Кувейт'), -- GeoNames 285839
  ('Al Faḩāḩīl', 'Кувейт'), -- GeoNames 285811
  ('Al Farwānīyah', 'Кувейт'), -- GeoNames 285815
  ('Al Finţās', 'Кувейт'), -- GeoNames 285812
  ('Al Jahrā’', 'Кувейт'), -- GeoNames 285799
  ('Al Mahbūlah', 'Кувейт'), -- GeoNames 285782
  ('Al Manqaf', 'Кувейт'), -- GeoNames 285778
  ('Ar Riqqah', 'Кувейт'), -- GeoNames 285728
  ('Ḩawallī', 'Кувейт'), -- GeoNames 285629
  ('Janūb as Surrah', 'Кувейт'), -- GeoNames 285603
  ('Kuwait City', 'Кувейт'), -- GeoNames 285787
  ('Şabāḩ as Sālim', 'Кувейт'), -- GeoNames 412800
  ('Bandariba', 'Кюрасао'), -- GeoNames 13308487
  ('Willemstad', 'Кюрасао'), -- GeoNames 3513090
  ('Ban Houakhoua', 'Лаос'), -- GeoNames 1904391
  ('Ban Kèngkok', 'Лаос'), -- GeoNames 1663246
  ('Ban Khoan', 'Лаос'), -- GeoNames 11244752
  ('Ban Laongam', 'Лаос'), -- GeoNames 1662589
  ('Ban Xénô', 'Лаос'), -- GeoNames 1658073
  ('Borikhan', 'Лаос'), -- GeoNames 1657897
  ('Luang Prabang', 'Лаос'), -- GeoNames 1655559
  ('Muang Phônsavan', 'Лаос'), -- GeoNames 1655123
  ('Muang Sing', 'Лаос'), -- GeoNames 1655107
  ('Muang Xay', 'Лаос'), -- GeoNames 1655078
  ('Pakse', 'Лаос'), -- GeoNames 1654379
  ('Pakxan', 'Лаос'), -- GeoNames 1655140
  ('Savannakhet', 'Лаос'), -- GeoNames 1653316
  ('Sekong', 'Лаос'), -- GeoNames 9948272
  ('Thakhèk', 'Лаос'), -- GeoNames 1655199
  ('Vang Vieng', 'Лаос'), -- GeoNames 1655087
  ('Vientiane', 'Лаос'), -- GeoNames 1651944
  ('Xam Nua', 'Лаос'), -- GeoNames 1652203
  ('Валмиера', 'Латвия'), -- GeoNames 453754
  ('Вентспил', 'Латвия'), -- GeoNames 454310
  ('Даугавпилс', 'Латвия'), -- GeoNames 460413
  ('Екабпилс', 'Латвия'), -- GeoNames 459283
  ('Елгава', 'Латвия'), -- GeoNames 459279
  ('Лиепая', 'Латвия'), -- GeoNames 457954
  ('Марупе', 'Латвия'), -- GeoNames 864723
  ('Огре', 'Латвия'), -- GeoNames 457065
  ('Резекне', 'Латвия'), -- GeoNames 456202
  ('Рига', 'Латвия'), -- GeoNames 456172
  ('Саласпилс', 'Латвия'), -- GeoNames 455898
  ('Тукумс', 'Латвия'), -- GeoNames 454768
  ('Цесис', 'Латвия'), -- GeoNames 460570
  ('Юрмала', 'Латвия'), -- GeoNames 459201
  ('Butha-Buthe', 'Лесото'), -- GeoNames 932886
  ('Hlotse', 'Лесото'), -- GeoNames 932698
  ('Mabote', 'Лесото'), -- GeoNames 11237575
  ('Mafeteng', 'Лесото'), -- GeoNames 932614
  ('Maputsoe', 'Лесото'), -- GeoNames 932521
  ('Maseru', 'Лесото'), -- GeoNames 932505
  ('Mohale''s Hoek', 'Лесото'), -- GeoNames 932438
  ('Qacha’s Nek', 'Лесото'), -- GeoNames 932218
  ('Quthing', 'Лесото'), -- GeoNames 932183
  ('Teyateyaneng', 'Лесото'), -- GeoNames 932035
  ('Thaba-Tseka', 'Лесото'), -- GeoNames 1106835
  ('Buchanan', 'Либерия'), -- GeoNames 2278158
  ('Foya Kamara', 'Либерия'), -- GeoNames 2277301
  ('Ganta', 'Либерия'), -- GeoNames 2277241
  ('Gbarnga', 'Либерия'), -- GeoNames 2277060
  ('Greenville', 'Либерия'), -- GeoNames 2276600
  ('Harbel', 'Либерия'), -- GeoNames 2276506
  ('Harper', 'Либерия'), -- GeoNames 2276492
  ('Kakata', 'Либерия'), -- GeoNames 2276086
  ('Monrovia', 'Либерия'), -- GeoNames 2274895
  ('New Yekepa', 'Либерия'), -- GeoNames 2272790
  ('Pleebo City', 'Либерия'), -- GeoNames 2274372
  ('Saclepea', 'Либерия'), -- GeoNames 2274222
  ('Sanniquellie', 'Либерия'), -- GeoNames 2274129
  ('Tubmanburg', 'Либерия'), -- GeoNames 2273435
  ('Voinjama', 'Либерия'), -- GeoNames 2273312
  ('Zwedru', 'Либерия'), -- GeoNames 2272491
  ('Aarsâl', 'Ливан'), -- GeoNames 273675
  ('Aley', 'Ливан'), -- GeoNames 280425
  ('Baalbek', 'Ливан'), -- GeoNames 277130
  ('Beirut', 'Ливан'), -- GeoNames 276781
  ('Bsharri', 'Ливан'), -- GeoNames 276359
  ('Byblos', 'Ливан'), -- GeoNames 273203
  ('Chmistâr', 'Ливан'), -- GeoNames 267305
  ('El Hermel', 'Ливан'), -- GeoNames 279997
  ('En Nâqoûra', 'Ливан'), -- GeoNames 278832
  ('Ghazieh', 'Ливан'), -- GeoNames 280155
  ('Habboûch', 'Ливан'), -- GeoNames 274874
  ('Jounieh', 'Ливан'), -- GeoNames 273140
  ('Nabatîyé et Tahta', 'Ливан'), -- GeoNames 278913
  ('Sidon', 'Ливан'), -- GeoNames 268064
  ('Tripoli', 'Ливан'), -- GeoNames 266826
  ('Tyre', 'Ливан'), -- GeoNames 267008
  ('Zahlé', 'Ливан'), -- GeoNames 266045
  ('Ajdabiya', 'Ливия'), -- GeoNames 89113
  ('Al Ajaylat', 'Ливия'), -- GeoNames 2219701
  ('Al Bayḑā’', 'Ливия'), -- GeoNames 89055
  ('Al Jadīd', 'Ливия'), -- GeoNames 2219960
  ('Al Jumayl', 'Ливия'), -- GeoNames 2219936
  ('Al Khums', 'Ливия'), -- GeoNames 2219905
  ('Al Marj', 'Ливия'), -- GeoNames 88903
  ('Az Zāwīyah', 'Ливия'), -- GeoNames 2218970
  ('Benghazi', 'Ливия'), -- GeoNames 88319
  ('Darnah', 'Ливия'), -- GeoNames 87205
  ('Janzūr', 'Ливия'), -- GeoNames 2216349
  ('Misratah', 'Ливия'), -- GeoNames 2214846
  ('Qaşr Bin Ghashīr', 'Ливия'), -- GeoNames 2213618
  ('Sabha', 'Ливия'), -- GeoNames 2212775
  ('Sirte', 'Ливия'), -- GeoNames 2210554
  ('Tājūrā’', 'Ливия'), -- GeoNames 2210394
  ('Tobruk', 'Ливия'), -- GeoNames 81302
  ('Tripoli', 'Ливия'), -- GeoNames 2210247
  ('Zawiya', 'Ливия'), -- GeoNames 2216885
  ('Zliten', 'Ливия'), -- GeoNames 2208485
  ('Алитус', 'Литва'), -- GeoNames 601084
  ('Вильнюс', 'Литва'), -- GeoNames 593116
  ('Висагинас', 'Литва'), -- GeoNames 593063
  ('Гаргждай', 'Литва'), -- GeoNames 599506
  ('Ионава', 'Литва'), -- GeoNames 598818
  ('Каунас', 'Литва'), -- GeoNames 598316
  ('Кедайняй', 'Литва'), -- GeoNames 598272
  ('Клайпеда', 'Литва'), -- GeoNames 598098
  ('Кретинга', 'Литва'), -- GeoNames 597989
  ('Мажейкяй', 'Литва'), -- GeoNames 597188
  ('Мариямполе', 'Литва'), -- GeoNames 597231
  ('Паланга', 'Литва'), -- GeoNames 596238
  ('Паневежис', 'Литва'), -- GeoNames 596128
  ('Плунге', 'Литва'), -- GeoNames 595689
  ('Радвилишкис', 'Литва'), -- GeoNames 595449
  ('Таураге', 'Литва'), -- GeoNames 593959
  ('Тельшяй', 'Литва'), -- GeoNames 593926
  ('Укмерге', 'Литва'), -- GeoNames 593733
  ('Утена', 'Литва'), -- GeoNames 593672
  ('Шяуляй', 'Литва'), -- GeoNames 594739
  ('Vaduz', 'Лихтенштейн'), -- GeoNames 3042030
  ('Dudelange', 'Люксембург'), -- GeoNames 2960634
  ('Esch-sur-Alzette', 'Люксембург'), -- GeoNames 2960596
  ('Luxembourg', 'Люксембург'), -- GeoNames 2960316
  ('Baie du Tombeau', 'Маврикий'), -- GeoNames 1106616
  ('Bambous', 'Маврикий'), -- GeoNames 934778
  ('Beau Bassin-Rose Hill', 'Маврикий'), -- GeoNames 934765
  ('Bel Air Rivière Sèche', 'Маврикий'), -- GeoNames 934750
  ('Centre de Flacq', 'Маврикий'), -- GeoNames 934631
  ('Curepipe', 'Маврикий'), -- GeoNames 934570
  ('Goodlands', 'Маврикий'), -- GeoNames 934488
  ('Le Hochet', 'Маврикий'), -- GeoNames 1106809
  ('Mahébourg', 'Маврикий'), -- GeoNames 934322
  ('Port Louis', 'Маврикий'), -- GeoNames 934154
  ('Quatre Bornes', 'Маврикий'), -- GeoNames 934131
  ('Saint Pierre', 'Маврикий'), -- GeoNames 934032
  ('Triolet', 'Маврикий'), -- GeoNames 933959
  ('Vacoas', 'Маврикий'), -- GeoNames 933945
  ('Aleg', 'Мавритания'), -- GeoNames 2381659
  ('Atar', 'Мавритания'), -- GeoNames 2381334
  ('Ayoun El Atrous', 'Мавритания'), -- GeoNames 2381291
  ('Bogué', 'Мавритания'), -- GeoNames 2380954
  ('Bougadoum', 'Мавритания'), -- GeoNames 2380817
  ('Boutilimitt', 'Мавритания'), -- GeoNames 2380670
  ('Dar Naim', 'Мавритания'), -- GeoNames 11496397
  ('El ’Ayoûn', 'Мавритания'), -- GeoNames 2380066
  ('Guerou', 'Мавритания'), -- GeoNames 12718653
  ('Kaédi', 'Мавритания'), -- GeoNames 2378736
  ('Kiffa', 'Мавритания'), -- GeoNames 2378538
  ('Ksar', 'Мавритания'), -- GeoNames 2595352
  ('Mbera', 'Мавритания'), -- GeoNames 12718654
  ('Néma', 'Мавритания'), -- GeoNames 2377539
  ('Nouadhibou', 'Мавритания'), -- GeoNames 2377457
  ('Nouakchott', 'Мавритания'), -- GeoNames 2377450
  ('Sélibaby', 'Мавритания'), -- GeoNames 2376719
  ('Tékane', 'Мавритания'), -- GeoNames 2376189
  ('Tevragh Zeina', 'Мавритания'), -- GeoNames 11009418
  ('Zouérat', 'Мавритания'), -- GeoNames 2375558
  ('Ambanja', 'Мадагаскар'), -- GeoNames 1083724
  ('Ambilobe', 'Мадагаскар'), -- GeoNames 1082243
  ('Ambovombe', 'Мадагаскар'), -- GeoNames 1079048
  ('Antalaha', 'Мадагаскар'), -- GeoNames 1071296
  ('Antananarivo', 'Мадагаскар'), -- GeoNames 1070940
  ('Antanifotsy', 'Мадагаскар'), -- GeoNames 1070661
  ('Antsalova', 'Мадагаскар'), -- GeoNames 1069579
  ('Antsirabe', 'Мадагаскар'), -- GeoNames 1069166
  ('Antsiranana', 'Мадагаскар'), -- GeoNames 1069129
  ('Fianarantsoa', 'Мадагаскар'), -- GeoNames 1064890
  ('Hell-Ville', 'Мадагаскар'), -- GeoNames 1076105
  ('Imerintsiatosika', 'Мадагаскар'), -- GeoNames 1064121
  ('Ivato', 'Мадагаскар'), -- GeoNames 1063858
  ('Mahajanga', 'Мадагаскар'), -- GeoNames 1062663
  ('Moramanga', 'Мадагаскар'), -- GeoNames 1058532
  ('Morondava', 'Мадагаскар'), -- GeoNames 1058381
  ('Sambava', 'Мадагаскар'), -- GeoNames 1056899
  ('Toamasina', 'Мадагаскар'), -- GeoNames 1053384
  ('Tôlanaro', 'Мадагаскар'), -- GeoNames 1055433
  ('Toliara', 'Мадагаскар'), -- GeoNames 1055429
  ('Dzaoudzi', 'Майотта'), -- GeoNames 921900
  ('Kaouéni', 'Майотта'), -- GeoNames 1090239
  ('Koungou', 'Майотта'), -- GeoNames 1090225
  ('Labattoir', 'Майотта'), -- GeoNames 1090275
  ('Mamoudzou', 'Майотта'), -- GeoNames 921815
  ('Lai Chi Van', 'Макао (САР)'), -- GeoNames 1821279
  ('Luhuan', 'Макао (САР)'), -- GeoNames 1821292
  ('Macau', 'Макао (САР)'), -- GeoNames 1821274
  ('Sé', 'Макао (САР)'), -- GeoNames 13527317
  ('Taipa', 'Макао (САР)'), -- GeoNames 1821263
  ('Zhuojiacun', 'Макао (САР)'), -- GeoNames 1821294
  ('Balaka', 'Малави'), -- GeoNames 931865
  ('Blantyre', 'Малави'), -- GeoNames 931755
  ('Chitipa', 'Малави'), -- GeoNames 235751
  ('Dedza', 'Малави'), -- GeoNames 930025
  ('Karonga', 'Малави'), -- GeoNames 235715
  ('Kasungu', 'Малави'), -- GeoNames 928534
  ('Lilongwe', 'Малави'), -- GeoNames 927967
  ('Liwonde', 'Малави'), -- GeoNames 927834
  ('Mangochi', 'Малави'), -- GeoNames 927246
  ('Mchinji', 'Малави'), -- GeoNames 926747
  ('Mponela', 'Малави'), -- GeoNames 926087
  ('Mwanza', 'Малави'), -- GeoNames 925596
  ('Mzimba', 'Малави'), -- GeoNames 925498
  ('Mzuzu', 'Малави'), -- GeoNames 925475
  ('Nkhotakota', 'Малави'), -- GeoNames 924705
  ('Nsanje', 'Малави'), -- GeoNames 924572
  ('Ntcheu', 'Малави'), -- GeoNames 924492
  ('Rumphi', 'Малави'), -- GeoNames 924102
  ('Salima', 'Малави'), -- GeoNames 924055
  ('Zomba', 'Малави'), -- GeoNames 923295
  ('Bukit Rahman Putra', 'Малайзия'), -- GeoNames 13118225
  ('Ipoh', 'Малайзия'), -- GeoNames 1734634
  ('Iskandar Puteri', 'Малайзия'), -- GeoNames 10063567
  ('Johor Bahru', 'Малайзия'), -- GeoNames 1732752
  ('Kampung Baru Subang', 'Малайзия'), -- GeoNames 1771023
  ('Kampung Larkin Lama', 'Малайзия'), -- GeoNames 1732724
  ('Kota Bharu', 'Малайзия'), -- GeoNames 1736376
  ('Kota Damansara', 'Малайзия'), -- GeoNames 12514556
  ('Kota Kinabalu', 'Малайзия'), -- GeoNames 1733432
  ('Kota Kuala Muda', 'Малайзия'), -- GeoNames 6847550
  ('Kuala Lumpur', 'Малайзия'), -- GeoNames 1735161
  ('Kuantan', 'Малайзия'), -- GeoNames 1735227
  ('Malacca', 'Малайзия'), -- GeoNames 1734759
  ('Mukim Pulai', 'Малайзия'), -- GeoNames 12750654
  ('Pasir Gudang', 'Малайзия'), -- GeoNames 1732722
  ('Pelentong', 'Малайзия'), -- GeoNames 1732747
  ('Petaling Jaya', 'Малайзия'), -- GeoNames 1735158
  ('Selayang Baru Utara', 'Малайзия'), -- GeoNames 7795834
  ('Shah Alam', 'Малайзия'), -- GeoNames 1732903
  ('Sungai Petani', 'Малайзия'), -- GeoNames 1735498
  ('Bamako', 'Мали'), -- GeoNames 2460596
  ('Bougouni', 'Мали'), -- GeoNames 2459775
  ('Dialakorodji', 'Мали'), -- GeoNames 2594078
  ('Fana', 'Мали'), -- GeoNames 2457763
  ('Gao', 'Мали'), -- GeoNames 2457163
  ('Kati', 'Мали'), -- GeoNames 2455558
  ('Kayes', 'Мали'), -- GeoNames 2455518
  ('Kita', 'Мали'), -- GeoNames 2455216
  ('Kolokani', 'Мали'), -- GeoNames 2454955
  ('Koulikoro', 'Мали'), -- GeoNames 2454530
  ('Koutiala', 'Мали'), -- GeoNames 2454268
  ('Markala', 'Мали'), -- GeoNames 2453662
  ('Mopti', 'Мали'), -- GeoNames 2453348
  ('Niono', 'Мали'), -- GeoNames 2452655
  ('Nioro', 'Мали'), -- GeoNames 2452651
  ('Pèlèngana', 'Мали'), -- GeoNames 2457410
  ('San', 'Мали'), -- GeoNames 2451778
  ('Ségou', 'Мали'), -- GeoNames 2451478
  ('Sikasso', 'Мали'), -- GeoNames 2451185
  ('Timbuktu', 'Мали'), -- GeoNames 2449067
  ('Male', 'Мальдивы'), -- GeoNames 1282027
  ('Birkirkara', 'Мальта'), -- GeoNames 2563191
  ('Mosta', 'Мальта'), -- GeoNames 2562704
  ('Qormi', 'Мальта'), -- GeoNames 2562629
  ('San Pawl il-Baħar', 'Мальта'), -- GeoNames 2562541
  ('Sliema', 'Мальта'), -- GeoNames 2562501
  ('Valletta', 'Мальта'), -- GeoNames 2562305
  ('Żabbar', 'Мальта'), -- GeoNames 2562266
  ('Agadir', 'Марокко'), -- GeoNames 2561668
  ('Ait Melloul', 'Марокко'), -- GeoNames 10374934
  ('Al Hoceïma', 'Марокко'), -- GeoNames 2558545
  ('Beni Mellal', 'Марокко'), -- GeoNames 2555745
  ('Casablanca', 'Марокко'), -- GeoNames 2553604
  ('El Jadida', 'Марокко'), -- GeoNames 2550078
  ('Fes', 'Марокко'), -- GeoNames 2548885
  ('Kenitra', 'Марокко'), -- GeoNames 2544571
  ('Khouribga', 'Марокко'), -- GeoNames 2544248
  ('Marrakesh', 'Марокко'), -- GeoNames 2542997
  ('Meknes', 'Марокко'), -- GeoNames 2542715
  ('Mohammedia', 'Марокко'), -- GeoNames 2542051
  ('Oujda', 'Марокко'), -- GeoNames 2540483
  ('Rabat', 'Марокко'), -- GeoNames 2538475
  ('Safi', 'Марокко'), -- GeoNames 2537881
  ('Salé', 'Марокко'), -- GeoNames 2537763
  ('Salé Al Jadida', 'Марокко'), -- GeoNames 10920963
  ('Tangier', 'Марокко'), -- GeoNames 2530335
  ('Temara', 'Марокко'), -- GeoNames 2529013
  ('Tétouan', 'Марокко'), -- GeoNames 2528910
  ('Ducos', 'Мартиника'), -- GeoNames 3570785
  ('Fort-de-France', 'Мартиника'), -- GeoNames 3570675
  ('La Trinité', 'Мартиника'), -- GeoNames 3570446
  ('Le François', 'Мартиника'), -- GeoNames 3570429
  ('Le Lamentin', 'Мартиника'), -- GeoNames 3570428
  ('Le Robert', 'Мартиника'), -- GeoNames 3570412
  ('Saint-Joseph', 'Мартиника'), -- GeoNames 3569915
  ('Sainte-Marie', 'Мартиника'), -- GeoNames 3569926
  ('Dalap-Uliga-Dorrit', 'Маршалловы о-ва'), -- GeoNames 8347657
  ('Majuro', 'Маршалловы о-ва'), -- GeoNames 2113779
  ('Cancún', 'Мексика'), -- GeoNames 3531673
  ('Chihuahua', 'Мексика'), -- GeoNames 4014338
  ('Ciudad Juárez', 'Мексика'), -- GeoNames 4013708
  ('Ciudad Nezahualcoyotl', 'Мексика'), -- GeoNames 3530589
  ('Culiacán', 'Мексика'), -- GeoNames 4012176
  ('Ecatepec de Morelos', 'Мексика'), -- GeoNames 3529612
  ('Guadalajara', 'Мексика'), -- GeoNames 4005539
  ('Gustavo Adolfo Madero', 'Мексика'), -- GeoNames 3514674
  ('Hermosillo', 'Мексика'), -- GeoNames 4004898
  ('Iztapalapa', 'Мексика'), -- GeoNames 3526683
  ('León de los Aldama', 'Мексика'), -- GeoNames 3998655
  ('Mérida', 'Мексика'), -- GeoNames 3523349
  ('Mexicali', 'Мексика'), -- GeoNames 3996069
  ('Mexico City', 'Мексика'), -- GeoNames 3530597
  ('Monterrey', 'Мексика'), -- GeoNames 3995465
  ('Naucalpan de Juárez', 'Мексика'), -- GeoNames 3522790
  ('Puebla', 'Мексика'), -- GeoNames 3521081
  ('Santiago de Querétaro', 'Мексика'), -- GeoNames 3991164
  ('Tijuana', 'Мексика'), -- GeoNames 3981609
  ('Zapopan', 'Мексика'), -- GeoNames 3979770
  ('Angoche', 'Мозамбик'), -- GeoNames 1052944
  ('Beira', 'Мозамбик'), -- GeoNames 1052373
  ('Chimoio', 'Мозамбик'), -- GeoNames 1049261
  ('Cuamba', 'Мозамбик'), -- GeoNames 1047660
  ('Gurúè', 'Мозамбик'), -- GeoNames 1045512
  ('Inhambane', 'Мозамбик'), -- GeoNames 1045114
  ('Lichinga', 'Мозамбик'), -- GeoNames 1043893
  ('Mandimba', 'Мозамбик'), -- GeoNames 1041190
  ('Maputo', 'Мозамбик'), -- GeoNames 1040652
  ('Matola', 'Мозамбик'), -- GeoNames 1039854
  ('Maxixe', 'Мозамбик'), -- GeoNames 1039536
  ('Mocuba', 'Мозамбик'), -- GeoNames 1024694
  ('Montepuez', 'Мозамбик'), -- GeoNames 1037125
  ('Nacala', 'Мозамбик'), -- GeoNames 1035025
  ('Nampula', 'Мозамбик'), -- GeoNames 1033356
  ('Pemba', 'Мозамбик'), -- GeoNames 1028918
  ('Quelimane', 'Мозамбик'), -- GeoNames 1028434
  ('Ressano Garcia', 'Мозамбик'), -- GeoNames 1028079
  ('Tete', 'Мозамбик'), -- GeoNames 1026014
  ('Xai-Xai', 'Мозамбик'), -- GeoNames 1024552
  ('Bălţi', 'Молдова'), -- GeoNames 618605
  ('Bender', 'Молдова'), -- GeoNames 618577
  ('Cahul', 'Молдова'), -- GeoNames 618456
  ('Căuşeni', 'Молдова'), -- GeoNames 618120
  ('Ceadîr-Lunga', 'Молдова'), -- GeoNames 618450
  ('Chisinau', 'Молдова'), -- GeoNames 618426
  ('Codru', 'Молдова'), -- GeoNames 618054
  ('Comrat', 'Молдова'), -- GeoNames 618405
  ('Drochia', 'Молдова'), -- GeoNames 618370
  ('Dubăsari', 'Молдова'), -- GeoNames 618365
  ('Durleşti', 'Молдова'), -- GeoNames 618356
  ('Edineţ', 'Молдова'), -- GeoNames 617076
  ('Floreşti', 'Молдова'), -- GeoNames 618329
  ('Hînceşti', 'Молдова'), -- GeoNames 617993
  ('Orhei', 'Молдова'), -- GeoNames 617638
  ('Rîbniţa', 'Молдова'), -- GeoNames 617486
  ('Soroca', 'Молдова'), -- GeoNames 617367
  ('Strășeni', 'Молдова'), -- GeoNames 617302
  ('Tiraspol', 'Молдова'), -- GeoNames 617239
  ('Ungheni', 'Молдова'), -- GeoNames 617180
  ('Monaco', 'Монако'), -- GeoNames 2993458
  ('Altai', 'Монголия'), -- GeoNames 1516393
  ('Arvayheer', 'Монголия'), -- GeoNames 2032814
  ('Baruun-Urt', 'Монголия'), -- GeoNames 2032614
  ('Bayanhongor', 'Монголия'), -- GeoNames 2032533
  ('Bogd', 'Монголия'), -- GeoNames 2030474
  ('Choibalsan', 'Монголия'), -- GeoNames 2032054
  ('Dalandzadgad', 'Монголия'), -- GeoNames 2032007
  ('Darhan', 'Монголия'), -- GeoNames 2031964
  ('Dzüünharaa', 'Монголия'), -- GeoNames 2031533
  ('Erdenet', 'Монголия'), -- GeoNames 2031405
  ('Khovd', 'Монголия'), -- GeoNames 1516048
  ('Mörön', 'Монголия'), -- GeoNames 2029945
  ('Nalayh', 'Монголия'), -- GeoNames 2029901
  ('Ölgii', 'Монголия'), -- GeoNames 1515436
  ('Saynshand', 'Монголия'), -- GeoNames 2032081
  ('Sühbaatar', 'Монголия'), -- GeoNames 2029156
  ('Tsetserleg', 'Монголия'), -- GeoNames 2028606
  ('Ulaangom', 'Монголия'), -- GeoNames 1515029
  ('Ulan Bator', 'Монголия'), -- GeoNames 2028462
  ('Undurkhaan', 'Монголия'), -- GeoNames 2029656
  ('Plymouth', 'Монтсеррат'), -- GeoNames 3578069
  ('Amarapura', 'Мьянма (Бирма)'), -- GeoNames 1329221
  ('Bago', 'Мьянма (Бирма)'), -- GeoNames 1300466
  ('Hlaingthaya', 'Мьянма (Бирма)'), -- GeoNames 8740157
  ('Insein', 'Мьянма (Бирма)'), -- GeoNames 1321937
  ('Kalemyo', 'Мьянма (Бирма)'), -- GeoNames 1321218
  ('Kēng Tung', 'Мьянма (Бирма)'), -- GeoNames 1319364
  ('Kyaukpyu', 'Мьянма (Бирма)'), -- GeoNames 1316752
  ('Mandalay', 'Мьянма (Бирма)'), -- GeoNames 1311874
  ('Mawlamyine', 'Мьянма (Бирма)'), -- GeoNames 1308465
  ('Meiktila', 'Мьянма (Бирма)'), -- GeoNames 1309793
  ('Monywa', 'Мьянма (Бирма)'), -- GeoNames 1308522
  ('Mu-se', 'Мьянма (Бирма)'), -- GeoNames 1308318
  ('Myeik', 'Мьянма (Бирма)'), -- GeoNames 1309611
  ('Myingyan', 'Мьянма (Бирма)'), -- GeoNames 1307835
  ('Nay Pyi Taw', 'Мьянма (Бирма)'), -- GeoNames 6611854
  ('Pathein', 'Мьянма (Бирма)'), -- GeoNames 1328421
  ('Sittwe', 'Мьянма (Бирма)'), -- GeoNames 1295765
  ('Taunggyi', 'Мьянма (Бирма)'), -- GeoNames 1293960
  ('Yangon', 'Мьянма (Бирма)'), -- GeoNames 1298824
  ('Yawnghwe', 'Мьянма (Бирма)'), -- GeoNames 1285693
  ('Gobabis', 'Намибия'), -- GeoNames 3357247
  ('Grootfontein', 'Намибия'), -- GeoNames 3357114
  ('Helao Nafidi', 'Намибия'), -- GeoNames 12718704
  ('Katima Mulilo', 'Намибия'), -- GeoNames 877178
  ('Keetmanshoop', 'Намибия'), -- GeoNames 3356264
  ('Lüderitz', 'Намибия'), -- GeoNames 3355672
  ('Ndiyona', 'Намибия'), -- GeoNames 876961
  ('Okahandja', 'Намибия'), -- GeoNames 3354898
  ('Ondangwa', 'Намибия'), -- GeoNames 3354247
  ('Ongwediva', 'Намибия'), -- GeoNames 3354147
  ('Oshakati', 'Намибия'), -- GeoNames 3354021
  ('Otjiwarongo', 'Намибия'), -- GeoNames 3353811
  ('Rehoboth', 'Намибия'), -- GeoNames 3353540
  ('Rundu', 'Намибия'), -- GeoNames 3353383
  ('Swakopmund', 'Намибия'), -- GeoNames 3352844
  ('Tsumeb', 'Намибия'), -- GeoNames 3352593
  ('Walvis Bay', 'Намибия'), -- GeoNames 3359638
  ('Windhoek', 'Намибия'), -- GeoNames 3352136
  ('Yaren', 'Науру'), -- GeoNames 7626461
  ('Banepā', 'Непал'), -- GeoNames 1283679
  ('Bharatpur', 'Непал'), -- GeoNames 1283613
  ('Bhimdatta', 'Непал'), -- GeoNames 1283095
  ('Biratnagar', 'Непал'), -- GeoNames 1283582
  ('Birendranagar', 'Непал'), -- GeoNames 6254843
  ('Birgañj', 'Непал'), -- GeoNames 1283581
  ('Butwāl', 'Непал'), -- GeoNames 1283562
  ('Dhangaḍhi̇̄', 'Непал'), -- GeoNames 1283467
  ('Dharān', 'Непал'), -- GeoNames 1283460
  ('Gulariyā', 'Непал'), -- GeoNames 1283368
  ('Hetauda', 'Непал'), -- GeoNames 1283339
  ('Janakpur', 'Непал'), -- GeoNames 1283318
  ('Kathmandu', 'Непал'), -- GeoNames 1283240
  ('Lahān', 'Непал'), -- GeoNames 1283161
  ('Madhyapur Thimi', 'Непал'), -- GeoNames 8411054
  ('Nepalgunj', 'Непал'), -- GeoNames 6941099
  ('Pātan', 'Непал'), -- GeoNames 1282931
  ('Pokhara', 'Непал'), -- GeoNames 1282898
  ('Rājbirāj', 'Непал'), -- GeoNames 1282884
  ('Siddharthanagar', 'Непал'), -- GeoNames 1283621
  ('Agadez', 'Нигер'), -- GeoNames 2448085
  ('Alaghsas', 'Нигер'), -- GeoNames 2447938
  ('Arlit', 'Нигер'), -- GeoNames 2447513
  ('Birni N Konni', 'Нигер'), -- GeoNames 2437732
  ('Dakoro', 'Нигер'), -- GeoNames 2446267
  ('Diffa', 'Нигер'), -- GeoNames 2445704
  ('Dogondoutchi', 'Нигер'), -- GeoNames 2445553
  ('Dosso', 'Нигер'), -- GeoNames 2445488
  ('Gaya', 'Нигер'), -- GeoNames 2444489
  ('Madaoua', 'Нигер'), -- GeoNames 2441530
  ('Magaria', 'Нигер'), -- GeoNames 2441482
  ('Maradi', 'Нигер'), -- GeoNames 2441291
  ('Matamey', 'Нигер'), -- GeoNames 2441217
  ('Méhana', 'Нигер'), -- GeoNames 2440977
  ('Mirriah', 'Нигер'), -- GeoNames 2440921
  ('Niamey', 'Нигер'), -- GeoNames 2440485
  ('Tahoua', 'Нигер'), -- GeoNames 2439376
  ('Téra', 'Нигер'), -- GeoNames 2438855
  ('Tessaoua', 'Нигер'), -- GeoNames 2438823
  ('Zinder', 'Нигер'), -- GeoNames 2437798
  ('Aba', 'Нигерия'), -- GeoNames 2353151
  ('Abeokuta', 'Нигерия'), -- GeoNames 2352947
  ('Abuja', 'Нигерия'), -- GeoNames 2352778
  ('Akure', 'Нигерия'), -- GeoNames 2350841
  ('Amua Ichemidiara', 'Нигерия'), -- GeoNames 2338612
  ('Benin City', 'Нигерия'), -- GeoNames 2347283
  ('Enugu', 'Нигерия'), -- GeoNames 2343279
  ('Ibadan', 'Нигерия'), -- GeoNames 2339354
  ('Ilorin', 'Нигерия'), -- GeoNames 2337639
  ('Jos', 'Нигерия'), -- GeoNames 2335953
  ('Kaduna', 'Нигерия'), -- GeoNames 2335727
  ('Kano', 'Нигерия'), -- GeoNames 2335204
  ('Lagos', 'Нигерия'), -- GeoNames 2332459
  ('Maiduguri', 'Нигерия'), -- GeoNames 2331447
  ('Onitsha', 'Нигерия'), -- GeoNames 2326016
  ('Oyo', 'Нигерия'), -- GeoNames 2325200
  ('Port Harcourt', 'Нигерия'), -- GeoNames 2324774
  ('Sokoto', 'Нигерия'), -- GeoNames 2322911
  ('Warri', 'Нигерия'), -- GeoNames 2319133
  ('Zaria', 'Нигерия'), -- GeoNames 2317765
  ('''s-Hertogenbosch', 'Нидерланды'), -- GeoNames 2747351
  ('Almere Stad', 'Нидерланды'), -- GeoNames 2759879
  ('Amersfoort', 'Нидерланды'), -- GeoNames 2759821
  ('Amsterdam', 'Нидерланды'), -- GeoNames 2759794
  ('Apeldoorn', 'Нидерланды'), -- GeoNames 2759706
  ('Arnhem', 'Нидерланды'), -- GeoNames 2759661
  ('Breda', 'Нидерланды'), -- GeoNames 2758401
  ('Eindhoven', 'Нидерланды'), -- GeoNames 2756253
  ('Enschede', 'Нидерланды'), -- GeoNames 2756071
  ('Groningen', 'Нидерланды'), -- GeoNames 2755251
  ('Haarlem', 'Нидерланды'), -- GeoNames 2755003
  ('Hoofddorp', 'Нидерланды'), -- GeoNames 2753801
  ('Leeuwarden', 'Нидерланды'), -- GeoNames 2751792
  ('Maastricht', 'Нидерланды'), -- GeoNames 2751283
  ('Nijmegen', 'Нидерланды'), -- GeoNames 2750053
  ('Rotterdam', 'Нидерланды'), -- GeoNames 2747891
  ('Tilburg', 'Нидерланды'), -- GeoNames 2746301
  ('Utrecht', 'Нидерланды'), -- GeoNames 2745912
  ('Zaanstad', 'Нидерланды'), -- GeoNames 2744114
  ('Zwolle', 'Нидерланды'), -- GeoNames 2743477
  ('Bluefields', 'Никарагуа'), -- GeoNames 3620680
  ('Chichigalpa', 'Никарагуа'), -- GeoNames 3620390
  ('Chinandega', 'Никарагуа'), -- GeoNames 3620381
  ('Ciudad Sandino', 'Никарагуа'), -- GeoNames 3828262
  ('Diriamba', 'Никарагуа'), -- GeoNames 3620170
  ('El Viejo', 'Никарагуа'), -- GeoNames 3619267
  ('Estelí', 'Никарагуа'), -- GeoNames 3619194
  ('Granada', 'Никарагуа'), -- GeoNames 3619136
  ('Jinotega', 'Никарагуа'), -- GeoNames 3618929
  ('Juigalpa', 'Никарагуа'), -- GeoNames 3618908
  ('León', 'Никарагуа'), -- GeoNames 3618030
  ('Managua', 'Никарагуа'), -- GeoNames 3617763
  ('Masaya', 'Никарагуа'), -- GeoNames 3617723
  ('Matagalpa', 'Никарагуа'), -- GeoNames 3617708
  ('Mateare', 'Никарагуа'), -- GeoNames 3617697
  ('Nueva Guinea', 'Никарагуа'), -- GeoNames 3617459
  ('Ocotal', 'Никарагуа'), -- GeoNames 3617448
  ('Puerto Cabezas', 'Никарагуа'), -- GeoNames 3617154
  ('Rivas', 'Никарагуа'), -- GeoNames 3617052
  ('Tipitapa', 'Никарагуа'), -- GeoNames 3616035
  ('Alofi', 'Ниуэ'), -- GeoNames 4036284
  ('Auckland', 'Новая Зеландия'), -- GeoNames 2193733
  ('Christchurch', 'Новая Зеландия'), -- GeoNames 2192362
  ('Dunedin', 'Новая Зеландия'), -- GeoNames 2191562
  ('Hamilton', 'Новая Зеландия'), -- GeoNames 2190324
  ('Hastings', 'Новая Зеландия'), -- GeoNames 2190224
  ('Invercargill', 'Новая Зеландия'), -- GeoNames 2189529
  ('Lower Hutt', 'Новая Зеландия'), -- GeoNames 2188164
  ('Manukau City', 'Новая Зеландия'), -- GeoNames 2187404
  ('Napier', 'Новая Зеландия'), -- GeoNames 2186313
  ('Nelson', 'Новая Зеландия'), -- GeoNames 2186280
  ('New Plymouth', 'Новая Зеландия'), -- GeoNames 2186239
  ('Palmerston North', 'Новая Зеландия'), -- GeoNames 2185018
  ('Papatoetoe', 'Новая Зеландия'), -- GeoNames 6232008
  ('Porirua', 'Новая Зеландия'), -- GeoNames 2184397
  ('Rotorua', 'Новая Зеландия'), -- GeoNames 6241325
  ('Tauranga', 'Новая Зеландия'), -- GeoNames 2208032
  ('Upper Hutt', 'Новая Зеландия'), -- GeoNames 6244895
  ('Wellington', 'Новая Зеландия'), -- GeoNames 2179537
  ('Whanganui', 'Новая Зеландия'), -- GeoNames 2179670
  ('Whangarei', 'Новая Зеландия'), -- GeoNames 6230919
  ('Dumbéa', 'Новая Каледония'), -- GeoNames 2141394
  ('Mont-Dore', 'Новая Каледония'), -- GeoNames 2140066
  ('Nouméa', 'Новая Каледония'), -- GeoNames 2139521
  ('Ålesund', 'Норвегия'), -- GeoNames 3163392
  ('Åsane', 'Норвегия'), -- GeoNames 3162778
  ('Asker', 'Норвегия'), -- GeoNames 3162657
  ('Bergen', 'Норвегия'), -- GeoNames 3161732
  ('Drammen', 'Норвегия'), -- GeoNames 3159016
  ('Fredrikstad', 'Норвегия'), -- GeoNames 3156529
  ('Haugesund', 'Норвегия'), -- GeoNames 3153623
  ('Kristiansand', 'Норвегия'), -- GeoNames 3149318
  ('Lillestrøm', 'Норвегия'), -- GeoNames 3147465
  ('Moss', 'Норвегия'), -- GeoNames 3145375
  ('Nesttun', 'Норвегия'), -- GeoNames 3144631
  ('Oslo', 'Норвегия'), -- GeoNames 3143244
  ('Sandefjord', 'Норвегия'), -- GeoNames 3140390
  ('Sandnes', 'Норвегия'), -- GeoNames 3140321
  ('Sarpsborg', 'Норвегия'), -- GeoNames 3140084
  ('Skien', 'Норвегия'), -- GeoNames 3139075
  ('Stavanger', 'Норвегия'), -- GeoNames 3137115
  ('Tønsberg', 'Норвегия'), -- GeoNames 3134331
  ('Tromsø', 'Норвегия'), -- GeoNames 3133895
  ('Trondheim', 'Норвегия'), -- GeoNames 3133880
  ('Douglas', 'о-в Мэн'), -- GeoNames 3042237
  ('Kingston', 'о-в Норфолк'), -- GeoNames 2161314
  ('Flying Fish Cove', 'о-в Рождества'), -- GeoNames 2078127
  ('Jamestown', 'о-в Св. Елены'), -- GeoNames 3370903
  ('George Town', 'о-ва Кайман'), -- GeoNames 3580661
  ('West Bay', 'о-ва Кайман'), -- GeoNames 3580477
  ('Avarua', 'о-ва Кука'), -- GeoNames 4035715
  ('Adamstown', 'о-ва Питкэрн'), -- GeoNames 4030723
  ('Abu Dhabi', 'ОАЭ'), -- GeoNames 292968
  ('Ajman', 'ОАЭ'), -- GeoNames 292932
  ('Al Ain City', 'ОАЭ'), -- GeoNames 292913
  ('Al Sajaah', 'ОАЭ'), -- GeoNames 13118438
  ('Al Shamkhah City', 'ОАЭ'), -- GeoNames 12047416
  ('Bani Yas City', 'ОАЭ'), -- GeoNames 12042052
  ('Dubai', 'ОАЭ'), -- GeoNames 292223
  ('Fujairah', 'ОАЭ'), -- GeoNames 292878
  ('Jebel Ali', 'ОАЭ'), -- GeoNames 11524601
  ('Khalifah A City', 'ОАЭ'), -- GeoNames 8057551
  ('Lahbab', 'ОАЭ'), -- GeoNames 13118439
  ('Mohammed Bin Zayed City', 'ОАЭ'), -- GeoNames 13118447
  ('Musaffah', 'ОАЭ'), -- GeoNames 12042053
  ('Ras Al Khaimah', 'ОАЭ'), -- GeoNames 291074
  ('Reef Al Fujairah City', 'ОАЭ'), -- GeoNames 12047417
  ('Sharjah', 'ОАЭ'), -- GeoNames 292672
  ('Ţarīf Kalbā', 'ОАЭ'), -- GeoNames 290680
  ('Umm Al Quwain City', 'ОАЭ'), -- GeoNames 290594
  ('Warīsān', 'ОАЭ'), -- GeoNames 290503
  ('Zayed City', 'ОАЭ'), -- GeoNames 291580
  ('‘Ibrī', 'Оман'), -- GeoNames 287830
  ('Al Buraymī', 'Оман'), -- GeoNames 289317
  ('Al Khābūrah', 'Оман'), -- GeoNames 289199
  ('As Suwayq', 'Оман'), -- GeoNames 288955
  ('Bahlā’', 'Оман'), -- GeoNames 288899
  ('Bawshar', 'Оман'), -- GeoNames 288764
  ('Izkī', 'Оман'), -- GeoNames 287814
  ('Liwá', 'Оман'), -- GeoNames 289174
  ('Muscat', 'Оман'), -- GeoNames 287286
  ('Nizwá', 'Оман'), -- GeoNames 286987
  ('Qurayyāt', 'Оман'), -- GeoNames 286839
  ('Rustaq', 'Оман'), -- GeoNames 289011
  ('Şaḩam', 'Оман'), -- GeoNames 286647
  ('Şalālah', 'Оман'), -- GeoNames 286621
  ('Samā’il', 'Оман'), -- GeoNames 286590
  ('Seeb', 'Оман'), -- GeoNames 288967
  ('Shināş', 'Оман'), -- GeoNames 286402
  ('Sohar', 'Оман'), -- GeoNames 286282
  ('Sufālat Samā’il', 'Оман'), -- GeoNames 286293
  ('Sur', 'Оман'), -- GeoNames 286245
  ('Arifwala', 'Пакистан'), -- GeoNames 1184370
  ('Bahawalpur', 'Пакистан'), -- GeoNames 1183880
  ('Bannu', 'Пакистан'), -- GeoNames 1183460
  ('Battagram', 'Пакистан'), -- GeoNames 1183105
  ('Chunian', 'Пакистан'), -- GeoNames 1180942
  ('Dera Ismail Khan', 'Пакистан'), -- GeoNames 1180281
  ('Faisalabad', 'Пакистан'), -- GeoNames 1179400
  ('Gujranwala', 'Пакистан'), -- GeoNames 1177662
  ('Hyderabad', 'Пакистан'), -- GeoNames 1176734
  ('Islamabad', 'Пакистан'), -- GeoNames 1176615
  ('Jhang Sadr', 'Пакистан'), -- GeoNames 1175892
  ('Karachi', 'Пакистан'), -- GeoNames 1174872
  ('Lahore', 'Пакистан'), -- GeoNames 1172451
  ('Multan', 'Пакистан'), -- GeoNames 1169825
  ('Muzaffarābād', 'Пакистан'), -- GeoNames 1169607
  ('Peshawar', 'Пакистан'), -- GeoNames 1168197
  ('Quetta', 'Пакистан'), -- GeoNames 1167528
  ('Rawalpindi', 'Пакистан'), -- GeoNames 1166993
  ('Sargodha', 'Пакистан'), -- GeoNames 1166000
  ('Sialkot', 'Пакистан'), -- GeoNames 1164909
  ('Ngerulmud', 'Палау'), -- GeoNames 8063361
  ('Al Bīrah', 'Палестинские территории'), -- GeoNames 285108
  ('Al Burayj', 'Палестинские территории'), -- GeoNames 281161
  ('An Nuşayrāt', 'Палестинские территории'), -- GeoNames 281109
  ('Banī Suhaylā', 'Палестинские территории'), -- GeoNames 281148
  ('Bayt Ḩānūn', 'Палестинские территории'), -- GeoNames 281146
  ('Bayt Lāhyā', 'Палестинские территории'), -- GeoNames 281145
  ('Bethlehem', 'Палестинские территории'), -- GeoNames 284315
  ('Dayr al Balaḩ', 'Палестинские территории'), -- GeoNames 281141
  ('Gaza', 'Палестинские территории'), -- GeoNames 281133
  ('Hebron', 'Палестинские территории'), -- GeoNames 285066
  ('Jabālyā', 'Палестинские территории'), -- GeoNames 281129
  ('Janīn', 'Палестинские территории'), -- GeoNames 283506
  ('Khān Yūnis', 'Палестинские территории'), -- GeoNames 281124
  ('Nablus', 'Палестинские территории'), -- GeoNames 282615
  ('Qalqīlyah', 'Палестинские территории'), -- GeoNames 282457
  ('Rafaḩ', 'Палестинские территории'), -- GeoNames 281102
  ('Ramallah', 'Палестинские территории'), -- GeoNames 282239
  ('Shu‘fāţ', 'Палестинские территории'), -- GeoNames 281818
  ('Ţūlkarm', 'Палестинские территории'), -- GeoNames 281577
  ('Yaţţā', 'Палестинские территории'), -- GeoNames 281292
  ('Alcalde Díaz', 'Панама'), -- GeoNames 3714932
  ('Ancón', 'Панама'), -- GeoNames 3714734
  ('Arraiján', 'Панама'), -- GeoNames 3714637
  ('Cativá', 'Панама'), -- GeoNames 3712884
  ('Changuinola', 'Панама'), -- GeoNames 3712560
  ('Chilibre', 'Панама'), -- GeoNames 3712455
  ('Colón', 'Панама'), -- GeoNames 3712076
  ('Curundú', 'Панама'), -- GeoNames 3711699
  ('David', 'Панама'), -- GeoNames 3711668
  ('Juan Díaz', 'Панама'), -- GeoNames 3708306
  ('La Chorrera', 'Панама'), -- GeoNames 3707961
  ('La Concepción', 'Панама'), -- GeoNames 3707899
  ('Panama City', 'Панама'), -- GeoNames 3703443
  ('Pedregal', 'Панама'), -- GeoNames 3703229
  ('Penonomé', 'Панама'), -- GeoNames 3703068
  ('Sabanitas', 'Панама'), -- GeoNames 3701682
  ('San Miguelito', 'Панама'), -- GeoNames 3701329
  ('Santiago de Veraguas', 'Панама'), -- GeoNames 3701117
  ('Tocumen', 'Панама'), -- GeoNames 3700563
  ('Veracruz', 'Панама'), -- GeoNames 3700164
  ('Arawa', 'Папуа — Новая Гвинея'), -- GeoNames 2100633
  ('Bulolo', 'Папуа — Новая Гвинея'), -- GeoNames 2098869
  ('Daru', 'Папуа — Новая Гвинея'), -- GeoNames 2098329
  ('Goroka', 'Папуа — Новая Гвинея'), -- GeoNames 2096742
  ('Kimbe', 'Папуа — Новая Гвинея'), -- GeoNames 2093967
  ('Kokopo', 'Папуа — Новая Гвинея'), -- GeoNames 2093685
  ('Lae', 'Папуа — Новая Гвинея'), -- GeoNames 2092740
  ('Madang', 'Папуа — Новая Гвинея'), -- GeoNames 2091996
  ('Mendi', 'Папуа — Новая Гвинея'), -- GeoNames 2090990
  ('Mount Hagen', 'Папуа — Новая Гвинея'), -- GeoNames 2090409
  ('Popondetta', 'Папуа — Новая Гвинея'), -- GeoNames 2088163
  ('Port Moresby', 'Папуа — Новая Гвинея'), -- GeoNames 2088122
  ('Wewak', 'Папуа — Новая Гвинея'), -- GeoNames 2083537
  ('Asunción', 'Парагвай'), -- GeoNames 3439389
  ('Caacupé', 'Парагвай'), -- GeoNames 3439320
  ('Caaguazú', 'Парагвай'), -- GeoNames 3439317
  ('Capiatá', 'Парагвай'), -- GeoNames 3439214
  ('Ciudad del Este', 'Парагвай'), -- GeoNames 3439101
  ('Concepción', 'Парагвай'), -- GeoNames 3438834
  ('Coronel Oviedo', 'Парагвай'), -- GeoNames 3438819
  ('Encarnación', 'Парагвай'), -- GeoNames 3438735
  ('Fernando de la Mora', 'Парагвай'), -- GeoNames 3438115
  ('Itauguá', 'Парагвай'), -- GeoNames 3437918
  ('Lambaré', 'Парагвай'), -- GeoNames 3437863
  ('Limpio', 'Парагвай'), -- GeoNames 3437842
  ('Mariano Roque Alonso', 'Парагвай'), -- GeoNames 3438995
  ('Nemby', 'Парагвай'), -- GeoNames 3437665
  ('Pedro Juan Caballero', 'Парагвай'), -- GeoNames 3437547
  ('Presidente Franco', 'Парагвай'), -- GeoNames 3437444
  ('San Antonio', 'Парагвай'), -- GeoNames 3437127
  ('San Lorenzo', 'Парагвай'), -- GeoNames 3437056
  ('Villa Elisa', 'Парагвай'), -- GeoNames 3436728
  ('Villa Hayes', 'Парагвай'), -- GeoNames 3436725
  ('Arequipa', 'Перу'), -- GeoNames 3947322
  ('Ayacucho', 'Перу'), -- GeoNames 3947019
  ('Cajamarca', 'Перу'), -- GeoNames 3699088
  ('Callao', 'Перу'), -- GeoNames 3946083
  ('Chiclayo', 'Перу'), -- GeoNames 3698350
  ('Chimbote', 'Перу'), -- GeoNames 3698304
  ('Chincha Alta', 'Перу'), -- GeoNames 3943789
  ('Cusco', 'Перу'), -- GeoNames 3941584
  ('Huancayo', 'Перу'), -- GeoNames 3939459
  ('Huánuco', 'Перу'), -- GeoNames 3696417
  ('Ica', 'Перу'), -- GeoNames 3938527
  ('Iquitos', 'Перу'), -- GeoNames 3696183
  ('Juliaca', 'Перу'), -- GeoNames 3937513
  ('Lima', 'Перу'), -- GeoNames 3936456
  ('Piura', 'Перу'), -- GeoNames 3693528
  ('Pucallpa', 'Перу'), -- GeoNames 3693345
  ('Santa Anita - Los Ficus', 'Перу'), -- GeoNames 12157007
  ('Sullana', 'Перу'), -- GeoNames 3691674
  ('Tacna', 'Перу'), -- GeoNames 3928128
  ('Trujillo', 'Перу'), -- GeoNames 3691175
  ('Белосток', 'Польша'), -- GeoNames 776069
  ('Быдгощ', 'Польша'), -- GeoNames 3102014
  ('Варшава', 'Польша'), -- GeoNames 756135
  ('Вроцлав', 'Польша'), -- GeoNames 3081368
  ('Гданьск', 'Польша'), -- GeoNames 3099434
  ('Гдыня', 'Польша'), -- GeoNames 3099424
  ('Гливице', 'Польша'), -- GeoNames 3099230
  ('Жешув', 'Польша'), -- GeoNames 759734
  ('Катовице', 'Польша'), -- GeoNames 3096472
  ('Кельце', 'Польша'), -- GeoNames 769250
  ('Краков', 'Польша'), -- GeoNames 3094802
  ('Лодзь', 'Польша'), -- GeoNames 3093133
  ('Люблин', 'Польша'), -- GeoNames 765876
  ('Мокотув', 'Польша'), -- GeoNames 764484
  ('Познань', 'Польша'), -- GeoNames 3088171
  ('Радом', 'Польша'), -- GeoNames 760778
  ('Сосновец', 'Польша'), -- GeoNames 3085128
  ('Торунь', 'Польша'), -- GeoNames 3083271
  ('Ченстохова', 'Польша'), -- GeoNames 3100946
  ('Щецин', 'Польша'), -- GeoNames 3083829
  ('Авейру', 'Португалия'), -- GeoNames 2742611
  ('Амадора', 'Португалия'), -- GeoNames 2271772
  ('Брага', 'Португалия'), -- GeoNames 2742032
  ('Визеу', 'Португалия'), -- GeoNames 2732265
  ('Вила-Нова-де-Гайя', 'Португалия'), -- GeoNames 2732544
  ('Келуш', 'Португалия'), -- GeoNames 2264268
  ('Коимбра', 'Португалия'), -- GeoNames 2740637
  ('Лейрия', 'Португалия'), -- GeoNames 2267095
  ('Лиссабон', 'Португалия'), -- GeoNames 2267057
  ('Порту', 'Португалия'), -- GeoNames 2735943
  ('Сетубал', 'Португалия'), -- GeoNames 2262963
  ('Фару', 'Португалия'), -- GeoNames 2268339
  ('Фуншал', 'Португалия'), -- GeoNames 2267827
  ('Эвора', 'Португалия'), -- GeoNames 2268406
  ('Algueirão', 'Португалия'), -- GeoNames 2271977
  ('Cacém', 'Португалия'), -- GeoNames 2270503
  ('Felgueiras', 'Португалия'), -- GeoNames 2739693
  ('Loures', 'Португалия'), -- GeoNames 2266977
  ('Odivelas', 'Португалия'), -- GeoNames 2265467
  ('Rio de Mouro', 'Португалия'), -- GeoNames 2263827
  ('Arecibo', 'Пуэрто-Рико'), -- GeoNames 4562635
  ('Barceloneta', 'Пуэрто-Рико'), -- GeoNames 4562768
  ('Bayamón', 'Пуэрто-Рико'), -- GeoNames 4562831
  ('Caguas', 'Пуэрто-Рико'), -- GeoNames 4563008
  ('Candelaria', 'Пуэрто-Рико'), -- GeoNames 4563122
  ('Carolina', 'Пуэрто-Рико'), -- GeoNames 4563243
  ('Cataño', 'Пуэрто-Рико'), -- GeoNames 4563298
  ('Cayey', 'Пуэрто-Рико'), -- GeoNames 4563308
  ('Fajardo', 'Пуэрто-Рико'), -- GeoNames 4564946
  ('Guayama', 'Пуэрто-Рико'), -- GeoNames 4565105
  ('Guaynabo', 'Пуэрто-Рико'), -- GeoNames 4565119
  ('Humacao', 'Пуэрто-Рико'), -- GeoNames 4565564
  ('Levittown', 'Пуэрто-Рико'), -- GeoNames 4566002
  ('Manatí', 'Пуэрто-Рико'), -- GeoNames 4566137
  ('Mayagüez', 'Пуэрто-Рико'), -- GeoNames 4566385
  ('Ponce', 'Пуэрто-Рико'), -- GeoNames 4566880
  ('San Juan', 'Пуэрто-Рико'), -- GeoNames 4568127
  ('Trujillo Alto', 'Пуэрто-Рико'), -- GeoNames 4568451
  ('Vega Baja', 'Пуэрто-Рико'), -- GeoNames 4568533
  ('Yauco', 'Пуэрто-Рико'), -- GeoNames 4568917
  ('Ansan-si', 'Республика Корея'), -- GeoNames 1846918
  ('Anyang-si', 'Республика Корея'), -- GeoNames 1846898
  ('Bucheon-si', 'Республика Корея'), -- GeoNames 1838716
  ('Busan', 'Республика Корея'), -- GeoNames 1838524
  ('Changwon', 'Республика Корея'), -- GeoNames 1846326
  ('Cheonan', 'Республика Корея'), -- GeoNames 1845759
  ('Cheongju-si', 'Республика Корея'), -- GeoNames 1845604
  ('Daegu', 'Республика Корея'), -- GeoNames 1835329
  ('Daejeon', 'Республика Корея'), -- GeoNames 1835235
  ('Goyang-si', 'Республика Корея'), -- GeoNames 1842485
  ('Gwangju', 'Республика Корея'), -- GeoNames 1841811
  ('Hwaseong-si', 'Республика Корея'), -- GeoNames 1843847
  ('Incheon', 'Республика Корея'), -- GeoNames 1843564
  ('Jeonju', 'Республика Корея'), -- GeoNames 1845457
  ('Kimhae', 'Республика Корея'), -- GeoNames 1842943
  ('Pohang', 'Республика Корея'), -- GeoNames 1839071
  ('Seongnam-si', 'Республика Корея'), -- GeoNames 1897000
  ('Seoul', 'Республика Корея'), -- GeoNames 1835848
  ('Suwon', 'Республика Корея'), -- GeoNames 1835553
  ('Ulsan', 'Республика Корея'), -- GeoNames 1833747
  ('La Possession', 'Реюньон'), -- GeoNames 935691
  ('Le Port', 'Реюньон'), -- GeoNames 935616
  ('Le Tampon', 'Реюньон'), -- GeoNames 935582
  ('Saint-André', 'Реюньон'), -- GeoNames 935268
  ('Saint-Benoît', 'Реюньон'), -- GeoNames 935267
  ('Saint-Denis', 'Реюньон'), -- GeoNames 935264
  ('Saint-Joseph', 'Реюньон'), -- GeoNames 935227
  ('Saint-Leu', 'Реюньон'), -- GeoNames 935225
  ('Saint-Louis', 'Реюньон'), -- GeoNames 935223
  ('Saint-Paul', 'Реюньон'), -- GeoNames 935221
  ('Saint-Pierre', 'Реюньон'), -- GeoNames 935214
  ('Sainte-Marie', 'Реюньон'), -- GeoNames 935255
  ('Sainte-Suzanne', 'Реюньон'), -- GeoNames 935248
  ('Волгоград', 'Россия'), -- GeoNames 472757
  ('Воронеж', 'Россия'), -- GeoNames 472045
  ('Екатеринбург', 'Россия'), -- GeoNames 1486209
  ('Ижевск', 'Россия'), -- GeoNames 554840
  ('Казань', 'Россия'), -- GeoNames 551487
  ('Краснодар', 'Россия'), -- GeoNames 542420
  ('Красноярск', 'Россия'), -- GeoNames 1502026
  ('Москва', 'Россия'), -- GeoNames 524901
  ('Нижний Новгород', 'Россия'), -- GeoNames 520555
  ('Новосибирск', 'Россия'), -- GeoNames 1496747
  ('Омск', 'Россия'), -- GeoNames 1496153
  ('Пермь', 'Россия'), -- GeoNames 511196
  ('Ростов-на-Дону', 'Россия'), -- GeoNames 501175
  ('Самара', 'Россия'), -- GeoNames 499099
  ('Санкт-Петербург', 'Россия'), -- GeoNames 498817
  ('Саратов', 'Россия'), -- GeoNames 498677
  ('Тольятти', 'Россия'), -- GeoNames 482283
  ('Тюмень', 'Россия'), -- GeoNames 1488754
  ('Уфа', 'Россия'), -- GeoNames 479561
  ('Челябинск', 'Россия'), -- GeoNames 1508291
  ('Butare', 'Руанда'), -- GeoNames 203112
  ('Byumba', 'Руанда'), -- GeoNames 203104
  ('Cyangugu', 'Руанда'), -- GeoNames 202326
  ('Gisenyi', 'Руанда'), -- GeoNames 202905
  ('Gitarama', 'Руанда'), -- GeoNames 202217
  ('Kagano', 'Руанда'), -- GeoNames 7021400
  ('Karengera', 'Руанда'), -- GeoNames 202865
  ('Kibungo', 'Руанда'), -- GeoNames 202068
  ('Kibuye', 'Руанда'), -- GeoNames 202065
  ('Kigali', 'Руанда'), -- GeoNames 202061
  ('Kirambo', 'Руанда'), -- GeoNames 202769
  ('Macuba', 'Руанда'), -- GeoNames 7021270
  ('Musanze', 'Руанда'), -- GeoNames 201521
  ('Ndera', 'Руанда'), -- GeoNames 202572
  ('Ngororero', 'Руанда'), -- GeoNames 202557
  ('Nyagatare', 'Руанда'), -- GeoNames 201650
  ('Nyanza', 'Руанда'), -- GeoNames 7062967
  ('Nzega', 'Руанда'), -- GeoNames 201865
  ('Rwamagana', 'Руанда'), -- GeoNames 201463
  ('Shyorongi', 'Руанда'), -- GeoNames 202345
  ('Arad', 'Румыния'), -- GeoNames 686254
  ('Bacău', 'Румыния'), -- GeoNames 685948
  ('Baia Mare', 'Румыния'), -- GeoNames 685826
  ('Brăila', 'Румыния'), -- GeoNames 683902
  ('Braşov', 'Румыния'), -- GeoNames 683844
  ('Bucharest', 'Румыния'), -- GeoNames 683506
  ('Buzău', 'Румыния'), -- GeoNames 683123
  ('Cluj-Napoca', 'Румыния'), -- GeoNames 681290
  ('Constanţa', 'Румыния'), -- GeoNames 680963
  ('Craiova', 'Румыния'), -- GeoNames 680332
  ('Galaţi', 'Румыния'), -- GeoNames 677697
  ('Iaşi', 'Румыния'), -- GeoNames 675810
  ('Oradea', 'Румыния'), -- GeoNames 671768
  ('Piatra Neamţ', 'Румыния'), -- GeoNames 670889
  ('Piteşti', 'Румыния'), -- GeoNames 670609
  ('Ploieşti', 'Румыния'), -- GeoNames 670474
  ('Satu Mare', 'Румыния'), -- GeoNames 667873
  ('Sibiu', 'Румыния'), -- GeoNames 667268
  ('Târgu Mureş', 'Румыния'), -- GeoNames 665004
  ('Timişoara', 'Румыния'), -- GeoNames 665087
  ('Ahuachapán', 'Сальвадор'), -- GeoNames 3587426
  ('Antiguo Cuscatlán', 'Сальвадор'), -- GeoNames 3587362
  ('Apopa', 'Сальвадор'), -- GeoNames 3587345
  ('Chalchuapa', 'Сальвадор'), -- GeoNames 3587086
  ('Cojutepeque', 'Сальвадор'), -- GeoNames 3586977
  ('Cuscatancingo', 'Сальвадор'), -- GeoNames 3586833
  ('Delgado', 'Сальвадор'), -- GeoNames 3586814
  ('Ilopango', 'Сальвадор'), -- GeoNames 3585484
  ('Mejicanos', 'Сальвадор'), -- GeoNames 3584399
  ('San Marcos', 'Сальвадор'), -- GeoNames 3583480
  ('San Martín', 'Сальвадор'), -- GeoNames 3583471
  ('San Miguel', 'Сальвадор'), -- GeoNames 3583446
  ('San Salvador', 'Сальвадор'), -- GeoNames 3583361
  ('San Vicente', 'Сальвадор'), -- GeoNames 3583178
  ('Santa Ana', 'Сальвадор'), -- GeoNames 3583334
  ('Santa Tecla', 'Сальвадор'), -- GeoNames 3584257
  ('Sonsonate', 'Сальвадор'), -- GeoNames 3583102
  ('Soyapango', 'Сальвадор'), -- GeoNames 3583096
  ('Usulután', 'Сальвадор'), -- GeoNames 3582883
  ('Zacatecoluca', 'Сальвадор'), -- GeoNames 3582805
  ('Apia', 'Самоа'), -- GeoNames 4035413
  ('San Marino', 'Сан-Марино'), -- GeoNames 3168070
  ('São Tomé', 'Сан-Томе и Принсипи'), -- GeoNames 2410763
  ('Abha', 'Саудовская Аравия'), -- GeoNames 110690
  ('Al Hufūf', 'Саудовская Аравия'), -- GeoNames 109571
  ('Al Jubayl', 'Саудовская Аравия'), -- GeoNames 109435
  ('Al Kharj', 'Саудовская Аравия'), -- GeoNames 109353
  ('Al Mubarraz', 'Саудовская Аравия'), -- GeoNames 109101
  ('Buraydah', 'Саудовская Аравия'), -- GeoNames 107304
  ('Dammam', 'Саудовская Аравия'), -- GeoNames 110336
  ('Ha''il', 'Саудовская Аравия'), -- GeoNames 106281
  ('Hafar Al-Batin', 'Саудовская Аравия'), -- GeoNames 106297
  ('Jeddah', 'Саудовская Аравия'), -- GeoNames 105343
  ('Khamis Mushait', 'Саудовская Аравия'), -- GeoNames 105072
  ('Madinah', 'Саудовская Аравия'), -- GeoNames 109223
  ('Makkah', 'Саудовская Аравия'), -- GeoNames 104515
  ('Najrān', 'Саудовская Аравия'), -- GeoNames 103630
  ('Riyadh', 'Саудовская Аравия'), -- GeoNames 108410
  ('Şabyā', 'Саудовская Аравия'), -- GeoNames 102651
  ('Sulţānah', 'Саудовская Аравия'), -- GeoNames 101760
  ('Ta’if', 'Саудовская Аравия'), -- GeoNames 107968
  ('Tabuk', 'Саудовская Аравия'), -- GeoNames 101628
  ('Yanbu', 'Саудовская Аравия'), -- GeoNames 100425
  ('Bitola', 'Северная Македония'), -- GeoNames 792578
  ('Butel', 'Северная Македония'), -- GeoNames 833260
  ('Čair', 'Северная Македония'), -- GeoNames 833262
  ('Centar Župa', 'Северная Македония'), -- GeoNames 7886881
  ('Gostivar', 'Северная Македония'), -- GeoNames 790295
  ('Kavadarci', 'Северная Македония'), -- GeoNames 789541
  ('Kičevo', 'Северная Македония'), -- GeoNames 789527
  ('Kisela Voda', 'Северная Македония'), -- GeoNames 863675
  ('Kochani', 'Северная Македония'), -- GeoNames 789403
  ('Kumanovo', 'Северная Македония'), -- GeoNames 788886
  ('Lipkovo', 'Северная Македония'), -- GeoNames 788654
  ('Ohrid', 'Северная Македония'), -- GeoNames 787487
  ('Prilep', 'Северная Македония'), -- GeoNames 786735
  ('Shtip', 'Северная Македония'), -- GeoNames 785482
  ('Skopje', 'Северная Македония'), -- GeoNames 785842
  ('Struga', 'Северная Македония'), -- GeoNames 785387
  ('Strumica', 'Северная Македония'), -- GeoNames 785380
  ('Tetovo', 'Северная Македония'), -- GeoNames 785082
  ('Veles', 'Северная Македония'), -- GeoNames 785058
  ('Zelino', 'Северная Македония'), -- GeoNames 783926
  ('Saipan', 'Северные Марианские о-ва'), -- GeoNames 7828758
  ('Victoria', 'Сейшельские о-ва'), -- GeoNames 241131
  ('Gustavia', 'Сен-Бартелеми'), -- GeoNames 3579132
  ('Marigot', 'Сен-Мартен'), -- GeoNames 3578851
  ('Saint-Pierre', 'Сен-Пьер и Микелон'), -- GeoNames 3424934
  ('Dakar', 'Сенегал'), -- GeoNames 2253354
  ('Diourbel', 'Сенегал'), -- GeoNames 2252309
  ('Guédiawaye', 'Сенегал'), -- GeoNames 2595778
  ('Kaolack', 'Сенегал'), -- GeoNames 2250805
  ('Keur Médoune', 'Сенегал'), -- GeoNames 2248385
  ('Kolda', 'Сенегал'), -- GeoNames 2249782
  ('Louga', 'Сенегал'), -- GeoNames 2249222
  ('Mbaké', 'Сенегал'), -- GeoNames 2248698
  ('Mbour', 'Сенегал'), -- GeoNames 2248477
  ('Pikine', 'Сенегал'), -- GeoNames 2246678
  ('Rufisque', 'Сенегал'), -- GeoNames 2246512
  ('Saint-Louis', 'Сенегал'), -- GeoNames 2246452
  ('Tambacounda', 'Сенегал'), -- GeoNames 2244991
  ('Thiès', 'Сенегал'), -- GeoNames 2244802
  ('Thiès Nones', 'Сенегал'), -- GeoNames 2244799
  ('Tiébo', 'Сенегал'), -- GeoNames 2244616
  ('Tivaouane', 'Сенегал'), -- GeoNames 2244386
  ('Touba', 'Сенегал'), -- GeoNames 2244322
  ('Yoff', 'Сенегал'), -- GeoNames 2243973
  ('Ziguinchor', 'Сенегал'), -- GeoNames 2243940
  ('Calliaqua', 'Сент-Винсент и Гренадины'), -- GeoNames 3748746
  ('Kingstown', 'Сент-Винсент и Гренадины'), -- GeoNames 3577887
  ('Basseterre', 'Сент-Китс и Невис'), -- GeoNames 3575551
  ('Castries', 'Сент-Люсия'), -- GeoNames 3576812
  ('Gros Islet', 'Сент-Люсия'), -- GeoNames 3576686
  ('Belgrade', 'Сербия'), -- GeoNames 792680
  ('Čačak', 'Сербия'), -- GeoNames 792078
  ('Kragujevac', 'Сербия'), -- GeoNames 789128
  ('Kraljevo', 'Сербия'), -- GeoNames 789107
  ('Kruševac', 'Сербия'), -- GeoNames 788975
  ('Leskovac', 'Сербия'), -- GeoNames 788709
  ('Niš', 'Сербия'), -- GeoNames 787657
  ('Novi Beograd', 'Сербия'), -- GeoNames 787607
  ('Novi Pazar', 'Сербия'), -- GeoNames 787595
  ('Novi Sad', 'Сербия'), -- GeoNames 3194360
  ('Pančevo', 'Сербия'), -- GeoNames 787237
  ('Šabac', 'Сербия'), -- GeoNames 3191376
  ('Smederevo', 'Сербия'), -- GeoNames 785756
  ('Subotica', 'Сербия'), -- GeoNames 3189595
  ('Užice', 'Сербия'), -- GeoNames 3188434
  ('Valjevo', 'Сербия'), -- GeoNames 3188402
  ('Vranje', 'Сербия'), -- GeoNames 784227
  ('Zaječar', 'Сербия'), -- GeoNames 784024
  ('Zemun', 'Сербия'), -- GeoNames 783920
  ('Zrenjanin', 'Сербия'), -- GeoNames 783814
  ('Ang Mo Kio New Town', 'Сингапур'), -- GeoNames 1884365
  ('Bedok New Town', 'Сингапур'), -- GeoNames 1884382
  ('Bukit Panjang New Town', 'Сингапур'), -- GeoNames 1884367
  ('Bukit Timah', 'Сингапур'), -- GeoNames 1880744
  ('Choa Chu Kang New Town', 'Сингапур'), -- GeoNames 1884737
  ('Jurong East', 'Сингапур'), -- GeoNames 1881952
  ('Jurong Town', 'Сингапур'), -- GeoNames 1881953
  ('Jurong West', 'Сингапур'), -- GeoNames 1881955
  ('Kampong Pasir Ris', 'Сингапур'), -- GeoNames 1880574
  ('Marine Parade', 'Сингапур'), -- GeoNames 1882778
  ('Matilda Estate', 'Сингапур'), -- GeoNames 1880463
  ('Novena', 'Сингапур'), -- GeoNames 7281987
  ('Punggol', 'Сингапур'), -- GeoNames 1880348
  ('Queenstown Estate', 'Сингапур'), -- GeoNames 1884386
  ('Sembawang Estate', 'Сингапур'), -- GeoNames 1880283
  ('Sengkang New Town', 'Сингапур'), -- GeoNames 7289760
  ('Singapore', 'Сингапур'), -- GeoNames 1880252
  ('Ulu Bedok', 'Сингапур'), -- GeoNames 1880159
  ('Woodlands', 'Сингапур'), -- GeoNames 1882316
  ('Yishun New Town', 'Сингапур'), -- GeoNames 1882155
  ('Philipsburg', 'Синт-Мартен'), -- GeoNames 3513392
  ('Al Bāb', 'Сирия'), -- GeoNames 174018
  ('Al Ḩasakah', 'Сирия'), -- GeoNames 173811
  ('Al Qāmishlī', 'Сирия'), -- GeoNames 173377
  ('Al-Tabqa', 'Сирия'), -- GeoNames 172374
  ('al-Yarmūk', 'Сирия'), -- GeoNames 166716
  ('Aleppo', 'Сирия'), -- GeoNames 170063
  ('Ar Raqqah', 'Сирия'), -- GeoNames 172955
  ('As Salamīyah', 'Сирия'), -- GeoNames 164947
  ('Damascus', 'Сирия'), -- GeoNames 170654
  ('Dar‘ā', 'Сирия'), -- GeoNames 170905
  ('Dārayyā', 'Сирия'), -- GeoNames 170892
  ('Deir ez-Zor', 'Сирия'), -- GeoNames 170794
  ('Dūmā', 'Сирия'), -- GeoNames 170592
  ('Ḩamāh', 'Сирия'), -- GeoNames 170017
  ('Homs', 'Сирия'), -- GeoNames 169577
  ('Idlib', 'Сирия'), -- GeoNames 169389
  ('Jaramānā', 'Сирия'), -- GeoNames 169174
  ('Latakia', 'Сирия'), -- GeoNames 173576
  ('Manbij', 'Сирия'), -- GeoNames 167357
  ('Ţarţūs', 'Сирия'), -- GeoNames 163345
  ('Banská Bystrica', 'Словакия'), -- GeoNames 3061186
  ('Bratislava', 'Словакия'), -- GeoNames 3060972
  ('Dúbravka', 'Словакия'), -- GeoNames 3060322
  ('Karlova Ves', 'Словакия'), -- GeoNames 3059564
  ('Komárno', 'Словакия'), -- GeoNames 3059435
  ('Košice', 'Словакия'), -- GeoNames 724443
  ('Martin', 'Словакия'), -- GeoNames 3058780
  ('Michalovce', 'Словакия'), -- GeoNames 724144
  ('Nitra', 'Словакия'), -- GeoNames 3058531
  ('Nové Zámky', 'Словакия'), -- GeoNames 3058472
  ('Petržalka', 'Словакия'), -- GeoNames 3058213
  ('Poprad', 'Словакия'), -- GeoNames 723846
  ('Považská Bystrica', 'Словакия'), -- GeoNames 3058060
  ('Prešov', 'Словакия'), -- GeoNames 723819
  ('Prievidza', 'Словакия'), -- GeoNames 3058000
  ('Spišská Nová Ves', 'Словакия'), -- GeoNames 723526
  ('Trenčín', 'Словакия'), -- GeoNames 3057140
  ('Trnava', 'Словакия'), -- GeoNames 3057124
  ('Žilina', 'Словакия'), -- GeoNames 3056508
  ('Zvolen', 'Словакия'), -- GeoNames 3056459
  ('Celje', 'Словения'), -- GeoNames 3202781
  ('Koper', 'Словения'), -- GeoNames 3197753
  ('Kranj', 'Словения'), -- GeoNames 3197378
  ('Ljubljana', 'Словения'), -- GeoNames 3196359
  ('Maribor', 'Словения'), -- GeoNames 3195506
  ('Novo Mesto', 'Словения'), -- GeoNames 3194351
  ('Ptuj', 'Словения'), -- GeoNames 3192241
  ('Trbovlje', 'Словения'), -- GeoNames 3188915
  ('Velenje', 'Словения'), -- GeoNames 3189075
  ('Austin', 'Соединенные Штаты'), -- GeoNames 4671654
  ('Brooklyn', 'Соединенные Штаты'), -- GeoNames 5110302
  ('Charlotte', 'Соединенные Штаты'), -- GeoNames 4460243
  ('Chicago', 'Соединенные Штаты'), -- GeoNames 4887398
  ('Columbus', 'Соединенные Штаты'), -- GeoNames 4509177
  ('Dallas', 'Соединенные Штаты'), -- GeoNames 4684888
  ('Fort Worth', 'Соединенные Штаты'), -- GeoNames 4691930
  ('Houston', 'Соединенные Штаты'), -- GeoNames 4699066
  ('Indianapolis', 'Соединенные Штаты'), -- GeoNames 4259418
  ('Jacksonville', 'Соединенные Штаты'), -- GeoNames 4160021
  ('Los Angeles', 'Соединенные Штаты'), -- GeoNames 5368361
  ('Manhattan', 'Соединенные Штаты'), -- GeoNames 5125771
  ('New York City', 'Соединенные Штаты'), -- GeoNames 5128581
  ('Philadelphia', 'Соединенные Штаты'), -- GeoNames 4560349
  ('Phoenix', 'Соединенные Штаты'), -- GeoNames 5308655
  ('Queens', 'Соединенные Штаты'), -- GeoNames 5133273
  ('San Antonio', 'Соединенные Штаты'), -- GeoNames 4726206
  ('San Diego', 'Соединенные Штаты'), -- GeoNames 5391811
  ('San Jose', 'Соединенные Штаты'), -- GeoNames 5392171
  ('The Bronx', 'Соединенные Штаты'), -- GeoNames 5110266
  ('Washington', 'Соединенные Штаты'), -- GeoNames 4140963
  ('Honiara', 'Соломоновы о-ва'), -- GeoNames 2108502
  ('Malango', 'Соломоновы о-ва'), -- GeoNames 13527001
  ('Tandai', 'Соломоновы о-ва'), -- GeoNames 13527002
  ('Afgooye', 'Сомали'), -- GeoNames 65785
  ('Baidoa', 'Сомали'), -- GeoNames 64536
  ('Balanbale', 'Сомали'), -- GeoNames 342803
  ('Beled Hawo', 'Сомали'), -- GeoNames 12212406
  ('Berbera', 'Сомали'), -- GeoNames 64435
  ('Borama', 'Сомали'), -- GeoNames 64021
  ('Bosaso', 'Сомали'), -- GeoNames 64013
  ('Burao', 'Сомали'), -- GeoNames 63795
  ('Cabudwaaq', 'Сомали'), -- GeoNames 63400
  ('El Dibir', 'Сомали'), -- GeoNames 60149
  ('Gaalkacyo', 'Сомали'), -- GeoNames 59611
  ('Garoowe', 'Сомали'), -- GeoNames 58933
  ('Gebiley', 'Сомали'), -- GeoNames 58831
  ('Hargeysa', 'Сомали'), -- GeoNames 57289
  ('Kaambooni', 'Сомали'), -- GeoNames 56055
  ('Kismayo', 'Сомали'), -- GeoNames 55671
  ('Laascaanood', 'Сомали'), -- GeoNames 400769
  ('Marka', 'Сомали'), -- GeoNames 54225
  ('Mogadishu', 'Сомали'), -- GeoNames 53654
  ('Ruqi', 'Сомали'), -- GeoNames 52407
  ('Ad-Damazin', 'Судан'), -- GeoNames 380174
  ('Al Manāqil', 'Судан'), -- GeoNames 379149
  ('Al Qadarif', 'Судан'), -- GeoNames 379062
  ('Al-Junaynah', 'Судан'), -- GeoNames 379303
  ('El Daein', 'Судан'), -- GeoNames 380148
  ('El Fasher', 'Судан'), -- GeoNames 379555
  ('El Geneina Fort', 'Судан'), -- GeoNames 379302
  ('El Obeid', 'Судан'), -- GeoNames 379003
  ('Gereida', 'Судан'), -- GeoNames 8504621
  ('Kassala', 'Судан'), -- GeoNames 372753
  ('Khartoum', 'Судан'), -- GeoNames 379252
  ('Khartoum North', 'Судан'), -- GeoNames 379251
  ('Kosti', 'Судан'), -- GeoNames 371760
  ('Nyala', 'Судан'), -- GeoNames 369004
  ('Omdurman', 'Судан'), -- GeoNames 365137
  ('Port Sudan', 'Судан'), -- GeoNames 377039
  ('Rabak', 'Судан'), -- GeoNames 368277
  ('Sennar', 'Судан'), -- GeoNames 367644
  ('Singa', 'Судан'), -- GeoNames 366847
  ('Wad Medani', 'Судан'), -- GeoNames 364103
  ('Lelydorp', 'Суринам'), -- GeoNames 3383714
  ('Paramaribo', 'Суринам'), -- GeoNames 3383330
  ('Bo', 'Сьерра-Леоне'), -- GeoNames 2410048
  ('Bumpe', 'Сьерра-Леоне'), -- GeoNames 2409823
  ('Freetown', 'Сьерра-Леоне'), -- GeoNames 2409306
  ('Kabala', 'Сьерра-Леоне'), -- GeoNames 2408329
  ('Kenema', 'Сьерра-Леоне'), -- GeoNames 2407790
  ('Koidu', 'Сьерра-Леоне'), -- GeoNames 2407656
  ('Lunsar', 'Сьерра-Леоне'), -- GeoNames 2406916
  ('Makeni', 'Сьерра-Леоне'), -- GeoNames 2406407
  ('Mile 91', 'Сьерра-Леоне'), -- GeoNames 12718740
  ('Njala', 'Сьерра-Леоне'), -- GeoNames 2404837
  ('Port Loko', 'Сьерра-Леоне'), -- GeoNames 2404433
  ('Segbwema', 'Сьерра-Леоне'), -- GeoNames 2404041
  ('Waterloo', 'Сьерра-Леоне'), -- GeoNames 2403094
  ('Bokhtar', 'Таджикистан'), -- GeoNames 1220747
  ('Boshkengash', 'Таджикистан'), -- GeoNames 1222107
  ('Buston', 'Таджикистан'), -- GeoNames 1538311
  ('Dalyoni Bolo', 'Таджикистан'), -- GeoNames 1221970
  ('Dushanbe', 'Таджикистан'), -- GeoNames 1221874
  ('Hisor', 'Таджикистан'), -- GeoNames 1221714
  ('Isfara', 'Таджикистан'), -- GeoNames 1514896
  ('Ishqoshim', 'Таджикистан'), -- GeoNames 1221614
  ('Istaravshan', 'Таджикистан'), -- GeoNames 1220253
  ('Khorugh', 'Таджикистан'), -- GeoNames 1221328
  ('Khujand', 'Таджикистан'), -- GeoNames 1514879
  ('Konibodom', 'Таджикистан'), -- GeoNames 1514891
  ('Kŭlob', 'Таджикистан'), -- GeoNames 1221194
  ('Muchun', 'Таджикистан'), -- GeoNames 1220981
  ('Panjakent', 'Таджикистан'), -- GeoNames 1220798
  ('Qayroqqum', 'Таджикистан'), -- GeoNames 1514883
  ('Shahriston', 'Таджикистан'), -- GeoNames 1220571
  ('Tursunzoda', 'Таджикистан'), -- GeoNames 1282601
  ('Vahdat', 'Таджикистан'), -- GeoNames 1220855
  ('Zarhalol', 'Таджикистан'), -- GeoNames 1222175
  ('Ban Khlong Prawet', 'Таиланд'), -- GeoNames 1618177
  ('Bang Khae', 'Таиланд'), -- GeoNames 7026720
  ('Bang Khun Thian', 'Таиланд'), -- GeoNames 1619485
  ('Bangkok', 'Таиланд'), -- GeoNames 1609350
  ('Chatuchak', 'Таиланд'), -- GeoNames 7026785
  ('Chom Thong', 'Таиланд'), -- GeoNames 7026787
  ('Chon Buri', 'Таиланд'), -- GeoNames 1611110
  ('Hat Yai', 'Таиланд'), -- GeoNames 1610780
  ('Khlong Sam Wa', 'Таиланд'), -- GeoNames 13494069
  ('Lampang', 'Таиланд'), -- GeoNames 1152473
  ('Lat Krabang', 'Таиланд'), -- GeoNames 6957690
  ('Mueang Nonthaburi', 'Таиланд'), -- GeoNames 1608133
  ('Nong Chok', 'Таиланд'), -- GeoNames 1608258
  ('Nong Khaem', 'Таиланд'), -- GeoNames 1608236
  ('Pak Kret', 'Таиланд'), -- GeoNames 1608048
  ('Phra Pradaeng', 'Таиланд'), -- GeoNames 1607508
  ('Sai Mai', 'Таиланд'), -- GeoNames 7026886
  ('Samut Prakan', 'Таиланд'), -- GeoNames 1606590
  ('Si Racha', 'Таиланд'), -- GeoNames 1606250
  ('Watthana', 'Таиланд'), -- GeoNames 7027003
  ('Bade', 'Тайвань'), -- GeoNames 1670909
  ('Banqiao', 'Тайвань'), -- GeoNames 1670029
  ('Chang-hua', 'Тайвань'), -- GeoNames 1679136
  ('Changhua', 'Тайвань'), -- GeoNames 1993459
  ('Chiayi City', 'Тайвань'), -- GeoNames 1678836
  ('Danshui', 'Тайвань'), -- GeoNames 1667982
  ('Fengshan', 'Тайвань'), -- GeoNames 1673816
  ('Hsinchu', 'Тайвань'), -- GeoNames 1675151
  ('Kaohsiung', 'Тайвань'), -- GeoNames 1673820
  ('Keelung', 'Тайвань'), -- GeoNames 1678228
  ('Neihu', 'Тайвань'), -- GeoNames 1671467
  ('New Taipei City', 'Тайвань'), -- GeoNames 12908892
  ('Shulin', 'Тайвань'), -- GeoNames 1668875
  ('Taichung', 'Тайвань'), -- GeoNames 1668399
  ('Tainan', 'Тайвань'), -- GeoNames 1668355
  ('Taipei', 'Тайвань'), -- GeoNames 1668341
  ('Taoyuan', 'Тайвань'), -- GeoNames 6696918
  ('Xizhi', 'Тайвань'), -- GeoNames 1675393
  ('Yongkang', 'Тайвань'), -- GeoNames 1665221
  ('Zhubei', 'Тайвань'), -- GeoNames 1677112
  ('Arusha', 'Танзания'), -- GeoNames 161325
  ('Bariadi', 'Танзания'), -- GeoNames 161218
  ('Dar es Salaam', 'Танзания'), -- GeoNames 160263
  ('Dodoma', 'Танзания'), -- GeoNames 160196
  ('Geita', 'Танзания'), -- GeoNames 159908
  ('Kahama', 'Танзания'), -- GeoNames 158597
  ('Kasulu', 'Танзания'), -- GeoNames 158214
  ('Kibaha', 'Танзания'), -- GeoNames 158027
  ('Kigoma', 'Танзания'), -- GeoNames 157738
  ('Mbeya', 'Танзания'), -- GeoNames 154380
  ('Morogoro', 'Танзания'), -- GeoNames 153220
  ('Moshi', 'Танзания'), -- GeoNames 153209
  ('Mwanza', 'Танзания'), -- GeoNames 152224
  ('Singida', 'Танзания'), -- GeoNames 149879
  ('Songea', 'Танзания'), -- GeoNames 877401
  ('Sumbawanga', 'Танзания'), -- GeoNames 149703
  ('Tabora', 'Танзания'), -- GeoNames 149658
  ('Tanga', 'Танзания'), -- GeoNames 149606
  ('Tunduma', 'Танзания'), -- GeoNames 149402
  ('Zanzibar', 'Танзания'), -- GeoNames 148730
  ('Cockburn Town', 'Тёркс и Кайкос'), -- GeoNames 3576994
  ('Providenciales', 'Тёркс и Кайкос'), -- GeoNames 11703857
  ('Aného', 'Того'), -- GeoNames 2367990
  ('Anié', 'Того'), -- GeoNames 2367981
  ('Atakpamé', 'Того'), -- GeoNames 2367886
  ('Badou', 'Того'), -- GeoNames 2367660
  ('Bafilo', 'Того'), -- GeoNames 2367656
  ('Bassar', 'Того'), -- GeoNames 2367568
  ('Dapaong', 'Того'), -- GeoNames 2367164
  ('Kara', 'Того'), -- GeoNames 2366152
  ('Kpalimé', 'Того'), -- GeoNames 2365560
  ('Lomé', 'Того'), -- GeoNames 2365267
  ('Mango', 'Того'), -- GeoNames 2365190
  ('Niamtougou', 'Того'), -- GeoNames 2364812
  ('Notsé', 'Того'), -- GeoNames 2364752
  ('Sinkassé', 'Того'), -- GeoNames 2367226
  ('Sokodé', 'Того'), -- GeoNames 2364104
  ('Sotouboua', 'Того'), -- GeoNames 2364079
  ('Tabligbo', 'Того'), -- GeoNames 2364041
  ('Tchamba', 'Того'), -- GeoNames 2363908
  ('Tsévié', 'Того'), -- GeoNames 2363534
  ('Vogan', 'Того'), -- GeoNames 2363490
  ('Nuku‘alofa', 'Тонга'), -- GeoNames 4032402
  ('Arima', 'Тринидад и Тобаго'), -- GeoNames 3575051
  ('Chaguanas', 'Тринидад и Тобаго'), -- GeoNames 3574810
  ('Diego Martin', 'Тринидад и Тобаго'), -- GeoNames 3574636
  ('Laventille', 'Тринидад и Тобаго'), -- GeoNames 3574309
  ('Marabella', 'Тринидад и Тобаго'), -- GeoNames 3574194
  ('Mon Repos', 'Тринидад и Тобаго'), -- GeoNames 3574116
  ('Paradise', 'Тринидад и Тобаго'), -- GeoNames 3573989
  ('Point Fortin', 'Тринидад и Тобаго'), -- GeoNames 3573899
  ('Port of Spain', 'Тринидад и Тобаго'), -- GeoNames 3573890
  ('Rio Claro', 'Тринидад и Тобаго'), -- GeoNames 3573840
  ('San Fernando', 'Тринидад и Тобаго'), -- GeoNames 3573738
  ('Sangre Grande', 'Тринидад и Тобаго'), -- GeoNames 3573732
  ('Scarborough', 'Тринидад и Тобаго'), -- GeoNames 3573703
  ('Tunapuna', 'Тринидад и Тобаго'), -- GeoNames 3573576
  ('Funafuti', 'Тувалу'), -- GeoNames 2110394
  ('Aryanah', 'Тунис'), -- GeoNames 2473247
  ('Ben Arous', 'Тунис'), -- GeoNames 2472479
  ('Bizerte', 'Тунис'), -- GeoNames 2472706
  ('El Mourouj', 'Тунис'), -- GeoNames 11204413
  ('Gabès', 'Тунис'), -- GeoNames 2468369
  ('Gafsa', 'Тунис'), -- GeoNames 2468353
  ('Hammamet', 'Тунис'), -- GeoNames 2473744
  ('Houmt Souk', 'Тунис'), -- GeoNames 2470384
  ('Kairouan', 'Тунис'), -- GeoNames 2473449
  ('La Marsa', 'Тунис'), -- GeoNames 2473540
  ('Monastir', 'Тунис'), -- GeoNames 2473493
  ('Msaken', 'Тунис'), -- GeoNames 2469140
  ('Rawad', 'Тунис'), -- GeoNames 7870240
  ('Sakiet ed Daier', 'Тунис'), -- GeoNames 2467243
  ('Sakiet ez Zit', 'Тунис'), -- GeoNames 2467242
  ('Sfax', 'Тунис'), -- GeoNames 2467454
  ('Sīdī Ḥusayn', 'Тунис'), -- GeoNames 2473164
  ('Sousse', 'Тунис'), -- GeoNames 2464915
  ('Sukrah', 'Тунис'), -- GeoNames 2464960
  ('Tunis', 'Тунис'), -- GeoNames 2464470
  ('Abadan', 'Туркменистан'), -- GeoNames 162099
  ('Ashgabat', 'Туркменистан'), -- GeoNames 162183
  ('Bäherden', 'Туркменистан'), -- GeoNames 162158
  ('Balkanabat', 'Туркменистан'), -- GeoNames 161616
  ('Bayramaly', 'Туркменистан'), -- GeoNames 1219762
  ('Boldumsaz', 'Туркменистан'), -- GeoNames 601661
  ('Daşoguz', 'Туркменистан'), -- GeoNames 601734
  ('Gökdepe', 'Туркменистан'), -- GeoNames 161950
  ('Gyzylarbat', 'Туркменистан'), -- GeoNames 161931
  ('Kaka', 'Туркменистан'), -- GeoNames 161901
  ('Kerki', 'Туркменистан'), -- GeoNames 1219002
  ('Köneürgenç', 'Туркменистан'), -- GeoNames 601608
  ('Magdanly', 'Туркменистан'), -- GeoNames 1219392
  ('Mary', 'Туркменистан'), -- GeoNames 1218667
  ('Sarahs', 'Туркменистан'), -- GeoNames 1218456
  ('Tejen', 'Туркменистан'), -- GeoNames 1218239
  ('Türkmenabat', 'Туркменистан'), -- GeoNames 1219649
  ('Türkmenbaşy', 'Туркменистан'), -- GeoNames 601594
  ('Yolöten', 'Туркменистан'), -- GeoNames 1218021
  ('Yylanly', 'Туркменистан'), -- GeoNames 601432
  ('Адана', 'Турция'), -- GeoNames 325363
  ('Анкара', 'Турция'), -- GeoNames 323786
  ('Анталия', 'Турция'), -- GeoNames 323777
  ('Багджылар', 'Турция'), -- GeoNames 751324
  ('Бахчелиэвлер', 'Турция'), -- GeoNames 7627067
  ('Бурса', 'Турция'), -- GeoNames 750269
  ('Газиантеп', 'Турция'), -- GeoNames 314830
  ('Диярбакыр', 'Турция'), -- GeoNames 316541
  ('Есенюрт', 'Турция'), -- GeoNames 747323
  ('Измир', 'Турция'), -- GeoNames 311046
  ('Кайсери', 'Турция'), -- GeoNames 308464
  ('Конья', 'Турция'), -- GeoNames 306571
  ('Куеджуекджекмедже', 'Турция'), -- GeoNames 742394
  ('Малатья', 'Турция'), -- GeoNames 304922
  ('Мерсин', 'Турция'), -- GeoNames 304531
  ('Стамбул', 'Турция'), -- GeoNames 745044
  ('Умрание', 'Турция'), -- GeoNames 738377
  ('Чанкая', 'Турция'), -- GeoNames 6955677
  ('Эрзурум', 'Турция'), -- GeoNames 315368
  ('Эскишехир', 'Турция'), -- GeoNames 315202
  ('Bunamwaya', 'Уганда'), -- GeoNames 234179
  ('Gulu', 'Уганда'), -- GeoNames 233346
  ('Hoima', 'Уганда'), -- GeoNames 233312
  ('Ibanda', 'Уганда'), -- GeoNames 233299
  ('Kajansi', 'Уганда'), -- GeoNames 232713
  ('Kampala', 'Уганда'), -- GeoNames 232422
  ('Kasangati', 'Уганда'), -- GeoNames 232110
  ('Kasese', 'Уганда'), -- GeoNames 232066
  ('Katabi', 'Уганда'), -- GeoNames 231954
  ('Kira', 'Уганда'), -- GeoNames 231165
  ('Kyengera', 'Уганда'), -- GeoNames 10858926
  ('Lira', 'Уганда'), -- GeoNames 230166
  ('Lugazi', 'Уганда'), -- GeoNames 229911
  ('Masaka', 'Уганда'), -- GeoNames 229380
  ('Mbale', 'Уганда'), -- GeoNames 229278
  ('Mbarara', 'Уганда'), -- GeoNames 229268
  ('Mubende', 'Уганда'), -- GeoNames 228971
  ('Mukono', 'Уганда'), -- GeoNames 228853
  ('Nansana', 'Уганда'), -- GeoNames 10943053
  ('Njeru', 'Уганда'), -- GeoNames 227812
  ('Andijon', 'Узбекистан'), -- GeoNames 1514588
  ('Angren', 'Узбекистан'), -- GeoNames 1514581
  ('Bukhara', 'Узбекистан'), -- GeoNames 1217662
  ('Chirchiq', 'Узбекистан'), -- GeoNames 1514210
  ('Chust', 'Узбекистан'), -- GeoNames 1514192
  ('Fergana', 'Узбекистан'), -- GeoNames 1514019
  ('Jizzax', 'Узбекистан'), -- GeoNames 1513886
  ('Marg‘ilon', 'Узбекистан'), -- GeoNames 1513243
  ('Namangan', 'Узбекистан'), -- GeoNames 1513157
  ('Navoiy', 'Узбекистан'), -- GeoNames 1513131
  ('Nukus', 'Узбекистан'), -- GeoNames 601294
  ('Olmaliq', 'Узбекистан'), -- GeoNames 1513064
  ('Qarshi', 'Узбекистан'), -- GeoNames 1216311
  ('Qo‘qon', 'Узбекистан'), -- GeoNames 1512979
  ('Samarkand', 'Узбекистан'), -- GeoNames 1216265
  ('Shahrisabz', 'Узбекистан'), -- GeoNames 1216187
  ('Tashkent', 'Узбекистан'), -- GeoNames 1512569
  ('Tirmiz', 'Узбекистан'), -- GeoNames 1215957
  ('Urganch', 'Узбекистан'), -- GeoNames 1512473
  ('Xiva', 'Узбекистан'), -- GeoNames 1513604
  ('Винница', 'Украина'), -- GeoNames 689558
  ('Днепр', 'Украина'), -- GeoNames 709930
  ('Донецк', 'Украина'), -- GeoNames 709717
  ('Житомир', 'Украина'), -- GeoNames 686967
  ('Запорожье', 'Украина'), -- GeoNames 687700
  ('Киев', 'Украина'), -- GeoNames 703448
  ('Кривой Рог', 'Украина'), -- GeoNames 703845
  ('Луганск', 'Украина'), -- GeoNames 702658
  ('Львов', 'Украина'), -- GeoNames 702550
  ('Макеевка', 'Украина'), -- GeoNames 702320
  ('Николаев', 'Украина'), -- GeoNames 700569
  ('Одесса', 'Украина'), -- GeoNames 698740
  ('Полтава', 'Украина'), -- GeoNames 696643
  ('Севастополь', 'Украина'), -- GeoNames 694423
  ('Симферополь', 'Украина'), -- GeoNames 693805
  ('Харьков', 'Украина'), -- GeoNames 706483
  ('Хмельницкий', 'Украина'), -- GeoNames 706369
  ('Черкассы', 'Украина'), -- GeoNames 710791
  ('Чернигов', 'Украина'), -- GeoNames 710735
  ('Черновцы', 'Украина'), -- GeoNames 710719
  ('Mata-Utu', 'Уоллис и Футуна'), -- GeoNames 4034821
  ('Artigas', 'Уругвай'), -- GeoNames 3443758
  ('Barros Blancos', 'Уругвай'), -- GeoNames 10098279
  ('Colonia del Sacramento', 'Уругвай'), -- GeoNames 3443013
  ('Durazno', 'Уругвай'), -- GeoNames 3442727
  ('Florida', 'Уругвай'), -- GeoNames 3442585
  ('Fray Bentos', 'Уругвай'), -- GeoNames 3442568
  ('Las Piedras', 'Уругвай'), -- GeoNames 3442057
  ('Maldonado', 'Уругвай'), -- GeoNames 3441894
  ('Melo', 'Уругвай'), -- GeoNames 3441702
  ('Mercedes', 'Уругвай'), -- GeoNames 3441684
  ('Minas', 'Уругвай'), -- GeoNames 3441665
  ('Montevideo', 'Уругвай'), -- GeoNames 3441575
  ('Paysandú', 'Уругвай'), -- GeoNames 3441243
  ('Rivera', 'Уругвай'), -- GeoNames 3440781
  ('Rocha', 'Уругвай'), -- GeoNames 3440777
  ('Salto', 'Уругвай'), -- GeoNames 3440714
  ('San Carlos', 'Уругвай'), -- GeoNames 3440696
  ('San José de Mayo', 'Уругвай'), -- GeoNames 3440639
  ('Tacuarembó', 'Уругвай'), -- GeoNames 3440034
  ('Treinta y Tres', 'Уругвай'), -- GeoNames 3439781
  ('Tórshavn', 'Фарерские о-ва'), -- GeoNames 2611396
  ('Palikir', 'Федеративные Штаты Микронезии'), -- GeoNames 2081986
  ('Labasa', 'Фиджи'), -- GeoNames 2204582
  ('Lami', 'Фиджи'), -- GeoNames 2204575
  ('Lautoka', 'Фиджи'), -- GeoNames 2204506
  ('Nadi', 'Фиджи'), -- GeoNames 2202064
  ('Nasinu', 'Фиджи'), -- GeoNames 8740209
  ('Sigatoka', 'Фиджи'), -- GeoNames 2198365
  ('Suva', 'Фиджи'), -- GeoNames 2198148
  ('Antipolo', 'Филиппины'), -- GeoNames 1730501
  ('Budta', 'Филиппины'), -- GeoNames 1723510
  ('Cagayan de Oro', 'Филиппины'), -- GeoNames 1721080
  ('Calamba', 'Филиппины'), -- GeoNames 1720681
  ('Caloocan', 'Филиппины'), -- GeoNames 1720151
  ('Cebu City', 'Филиппины'), -- GeoNames 1717512
  ('Davao', 'Филиппины'), -- GeoNames 1715348
  ('General Santos', 'Филиппины'), -- GeoNames 1713022
  ('Lapu-Lapu City', 'Филиппины'), -- GeoNames 1707267
  ('Las Piñas', 'Филиппины'), -- GeoNames 1707174
  ('Makati City', 'Филиппины'), -- GeoNames 1703417
  ('Malingao', 'Филиппины'), -- GeoNames 1978681
  ('Manila', 'Филиппины'), -- GeoNames 1701668
  ('Muntinlupa', 'Филиппины'), -- GeoNames 1699076
  ('Paranaque City', 'Филиппины'), -- GeoNames 1694781
  ('Pasig City', 'Филиппины'), -- GeoNames 7290466
  ('Quezon City', 'Филиппины'), -- GeoNames 1692192
  ('Taguig', 'Филиппины'), -- GeoNames 1684308
  ('Valenzuela', 'Филиппины'), -- GeoNames 1680102
  ('Zamboanga', 'Филиппины'), -- GeoNames 1679432
  ('Espoo', 'Финляндия'), -- GeoNames 660158
  ('Hämeenlinna', 'Финляндия'), -- GeoNames 659180
  ('Helsinki', 'Финляндия'), -- GeoNames 658225
  ('Joensuu', 'Финляндия'), -- GeoNames 655808
  ('Jyväskylä', 'Финляндия'), -- GeoNames 655194
  ('Kouvola', 'Финляндия'), -- GeoNames 650859
  ('Kuopio', 'Финляндия'), -- GeoNames 650224
  ('Lahti', 'Финляндия'), -- GeoNames 649360
  ('Lappeenranta', 'Финляндия'), -- GeoNames 648900
  ('Mikkeli', 'Финляндия'), -- GeoNames 646005
  ('Oulu', 'Финляндия'), -- GeoNames 643492
  ('Pori', 'Финляндия'), -- GeoNames 640999
  ('Porvoo', 'Финляндия'), -- GeoNames 660561
  ('Rovaniemi', 'Финляндия'), -- GeoNames 638936
  ('Salo', 'Финляндия'), -- GeoNames 637948
  ('Seinäjoki', 'Финляндия'), -- GeoNames 637219
  ('Tampere', 'Финляндия'), -- GeoNames 634963
  ('Turku', 'Финляндия'), -- GeoNames 633679
  ('Vaasa', 'Финляндия'), -- GeoNames 632978
  ('Vantaa', 'Финляндия'), -- GeoNames 632453
  ('Stanley', 'Фолклендские о-ва'), -- GeoNames 3426691
  ('Бордо', 'Франция'), -- GeoNames 3031582
  ('Гавр', 'Франция'), -- GeoNames 3003796
  ('Лилль', 'Франция'), -- GeoNames 2998324
  ('Лион', 'Франция'), -- GeoNames 2996944
  ('Марне Ла Валлее', 'Франция'), -- GeoNames 12278193
  ('Марсель', 'Франция'), -- GeoNames 2995469
  ('Менильмонтан', 'Франция'), -- GeoNames 2994540
  ('Монмартр', 'Франция'), -- GeoNames 3029374
  ('Монпелье', 'Франция'), -- GeoNames 2992166
  ('Нант', 'Франция'), -- GeoNames 2990969
  ('Ницца', 'Франция'), -- GeoNames 2990440
  ('Париж', 'Франция'), -- GeoNames 2988507
  ('Париж 13 Гобелен', 'Франция'), -- GeoNames 3015772
  ('Париж 15 Вожирар', 'Франция'), -- GeoNames 2970479
  ('Париж 19 Бют-Шомон', 'Франция'), -- GeoNames 3029372
  ('Реймс', 'Франция'), -- GeoNames 2984114
  ('Ренн', 'Франция'), -- GeoNames 2983990
  ('Сент-Этьен', 'Франция'), -- GeoNames 2980291
  ('Страсбург', 'Франция'), -- GeoNames 2973783
  ('Тулуза', 'Франция'), -- GeoNames 2972315
  ('Cayenne', 'Французская Гвиана'), -- GeoNames 3382160
  ('Kourou', 'Французская Гвиана'), -- GeoNames 3381303
  ('Matoury', 'Французская Гвиана'), -- GeoNames 3380965
  ('Rémire-Montjoly', 'Французская Гвиана'), -- GeoNames 3380892
  ('Saint-Laurent-du-Maroni', 'Французская Гвиана'), -- GeoNames 3380387
  ('Faaa', 'Французская Полинезия'), -- GeoNames 4034561
  ('Papeete', 'Французская Полинезия'), -- GeoNames 4033936
  ('Punaauia', 'Французская Полинезия'), -- GeoNames 4033779
  ('Port-aux-Français', 'Французские Южные территории'), -- GeoNames 1546102
  ('Bjelovar', 'Хорватия'), -- GeoNames 3203982
  ('Dubrovnik', 'Хорватия'), -- GeoNames 3201047
  ('Karlovac', 'Хорватия'), -- GeoNames 3345300
  ('Koprivnica', 'Хорватия'), -- GeoNames 3197728
  ('Osijek', 'Хорватия'), -- GeoNames 3193935
  ('Pula', 'Хорватия'), -- GeoNames 3192224
  ('Rijeka', 'Хорватия'), -- GeoNames 3191648
  ('Sesvete', 'Хорватия'), -- GeoNames 3190966
  ('Šibenik', 'Хорватия'), -- GeoNames 3190941
  ('Sisak', 'Хорватия'), -- GeoNames 3190813
  ('Slavonski Brod', 'Хорватия'), -- GeoNames 3190586
  ('Solin', 'Хорватия'), -- GeoNames 3190359
  ('Split', 'Хорватия'), -- GeoNames 3190261
  ('Varaždin', 'Хорватия'), -- GeoNames 3188383
  ('Velika Gorica', 'Хорватия'), -- GeoNames 3188244
  ('Vinkovci', 'Хорватия'), -- GeoNames 3187719
  ('Vukovar', 'Хорватия'), -- GeoNames 3187047
  ('Zadar', 'Хорватия'), -- GeoNames 3186952
  ('Zagreb', 'Хорватия'), -- GeoNames 3186886
  ('Zaprešić', 'Хорватия'), -- GeoNames 3186781
  ('Alindao', 'Центрально-Африканская Республика'), -- GeoNames 240999
  ('Baboua', 'Центрально-Африканская Республика'), -- GeoNames 2390513
  ('Bambari', 'Центрально-Африканская Республика'), -- GeoNames 240604
  ('Bangassou', 'Центрально-Африканская Республика'), -- GeoNames 240498
  ('Bangui', 'Центрально-Африканская Республика'), -- GeoNames 2389853
  ('Bégoua', 'Центрально-Африканская Республика'), -- GeoNames 2389422
  ('Berbérati', 'Центрально-Африканская Республика'), -- GeoNames 2389086
  ('Bimbo', 'Центрально-Африканская Республика'), -- GeoNames 2388873
  ('Bocaranga', 'Центрально-Африканская Республика'), -- GeoNames 2388625
  ('Bossangoa', 'Центрально-Африканская Республика'), -- GeoNames 2388036
  ('Bouar', 'Центрально-Африканская Республика'), -- GeoNames 2387926
  ('Bria', 'Центрально-Африканская Республика'), -- GeoNames 239899
  ('Carnot', 'Центрально-Африканская Республика'), -- GeoNames 2387495
  ('Ippy', 'Центрально-Африканская Республика'), -- GeoNames 238566
  ('Kaga-Bandoro', 'Центрально-Африканская Республика'), -- GeoNames 2386012
  ('Kouango', 'Центрально-Африканская Республика'), -- GeoNames 2385535
  ('Ndélé', 'Центрально-Африканская Республика'), -- GeoNames 237379
  ('Nola', 'Центрально-Африканская Республика'), -- GeoNames 2383827
  ('Paoua', 'Центрально-Африканская Республика'), -- GeoNames 2383523
  ('Sibut', 'Центрально-Африканская Республика'), -- GeoNames 2383119
  ('Abéché', 'Чад'), -- GeoNames 245785
  ('Am Timan', 'Чад'), -- GeoNames 245338
  ('Bébédja', 'Чад'), -- GeoNames 2435854
  ('Bitkine', 'Чад'), -- GeoNames 2435124
  ('Bol', 'Чад'), -- GeoNames 2434979
  ('Bongor', 'Чад'), -- GeoNames 2434910
  ('Déressia', 'Чад'), -- GeoNames 2434011
  ('Doba', 'Чад'), -- GeoNames 2433437
  ('Faya-Largeau', 'Чад'), -- GeoNames 2432678
  ('Goz Beida', 'Чад'), -- GeoNames 243787
  ('Iriba', 'Чад'), -- GeoNames 243590
  ('Kelo', 'Чад'), -- GeoNames 2430506
  ('Koumra', 'Чад'), -- GeoNames 2429605
  ('Mao', 'Чад'), -- GeoNames 2428394
  ('Massakory', 'Чад'), -- GeoNames 2428228
  ('Mongo', 'Чад'), -- GeoNames 2427637
  ('Moundou', 'Чад'), -- GeoNames 2427455
  ('N''Djamena', 'Чад'), -- GeoNames 2427123
  ('Pala', 'Чад'), -- GeoNames 2426240
  ('Sarh', 'Чад'), -- GeoNames 2425791
  ('Bar', 'Черногория'), -- GeoNames 3204509
  ('Bijelo Polje', 'Черногория'), -- GeoNames 3204176
  ('Budva', 'Черногория'), -- GeoNames 3203106
  ('Cetinje', 'Черногория'), -- GeoNames 3202641
  ('Herceg Novi', 'Черногория'), -- GeoNames 3199394
  ('Nikšić', 'Черногория'), -- GeoNames 3194494
  ('Pljevlja', 'Черногория'), -- GeoNames 3193161
  ('Podgorica', 'Черногория'), -- GeoNames 3193044
  ('Брно', 'Чехия'), -- GeoNames 3078610
  ('Гавиржов', 'Чехия'), -- GeoNames 3075921
  ('Градец Кралове', 'Чехия'), -- GeoNames 3074967
  ('Жижков', 'Чехия'), -- GeoNames 3061412
  ('Злин', 'Чехия'), -- GeoNames 3061370
  ('Кладно', 'Чехия'), -- GeoNames 3073699
  ('Либерец', 'Чехия'), -- GeoNames 3071961
  ('Мост', 'Чехия'), -- GeoNames 3070291
  ('Оломоуц', 'Чехия'), -- GeoNames 3069011
  ('Опава', 'Чехия'), -- GeoNames 3068927
  ('Острава', 'Чехия'), -- GeoNames 3068799
  ('Пардубице', 'Чехия'), -- GeoNames 3068582
  ('Пльзень', 'Чехия'), -- GeoNames 3068160
  ('Прага', 'Чехия'), -- GeoNames 3067696
  ('Теплице', 'Чехия'), -- GeoNames 3064288
  ('Усти-над-Лабем', 'Чехия'), -- GeoNames 3063548
  ('Фридек-Мистек', 'Чехия'), -- GeoNames 3076127
  ('Ческе-Будеёвице', 'Чехия'), -- GeoNames 3077916
  ('Brno střed', 'Чехия'), -- GeoNames 6694367
  ('Stodůlky', 'Чехия'), -- GeoNames 3065112
  ('Antofagasta', 'Чили'), -- GeoNames 3899539
  ('Arica', 'Чили'), -- GeoNames 3899361
  ('Calama', 'Чили'), -- GeoNames 3897347
  ('Concepción', 'Чили'), -- GeoNames 3893894
  ('Coquimbo', 'Чили'), -- GeoNames 3893629
  ('Iquique', 'Чили'), -- GeoNames 3887127
  ('La Pintana', 'Чили'), -- GeoNames 7281017
  ('La Serena', 'Чили'), -- GeoNames 3884373
  ('Maipú', 'Чили'), -- GeoNames 3880980
  ('Peñalolén', 'Чили'), -- GeoNames 3876682
  ('Puente Alto', 'Чили'), -- GeoNames 3875024
  ('Puerto Montt', 'Чили'), -- GeoNames 3874960
  ('Quilicura', 'Чили'), -- GeoNames 3874212
  ('Rancagua', 'Чили'), -- GeoNames 3873775
  ('San Bernardo', 'Чили'), -- GeoNames 3872348
  ('Santiago', 'Чили'), -- GeoNames 3871336
  ('Talca', 'Чили'), -- GeoNames 3870294
  ('Temuco', 'Чили'), -- GeoNames 3870011
  ('Valparaíso', 'Чили'), -- GeoNames 3868626
  ('Viña del Mar', 'Чили'), -- GeoNames 3868121
  ('Basel', 'Швейцария'), -- GeoNames 2661604
  ('Bellinzona', 'Швейцария'), -- GeoNames 2661567
  ('Bern', 'Швейцария'), -- GeoNames 2661552
  ('Biel/Bienne', 'Швейцария'), -- GeoNames 2661513
  ('Chur', 'Швейцария'), -- GeoNames 2661169
  ('Fribourg', 'Швейцария'), -- GeoNames 2660718
  ('Geneva', 'Швейцария'), -- GeoNames 2660646
  ('Köniz', 'Швейцария'), -- GeoNames 2660119
  ('La Chaux-de-Fonds', 'Швейцария'), -- GeoNames 2660076
  ('Lausanne', 'Швейцария'), -- GeoNames 2659994
  ('Lugano', 'Швейцария'), -- GeoNames 2659836
  ('Luzern', 'Швейцария'), -- GeoNames 2659811
  ('Rapperswil', 'Швейцария'), -- GeoNames 2659099
  ('Sankt Gallen', 'Швейцария'), -- GeoNames 2658822
  ('Schaffhausen', 'Швейцария'), -- GeoNames 2658761
  ('Sitten', 'Швейцария'), -- GeoNames 2658576
  ('Thun', 'Швейцария'), -- GeoNames 2658377
  ('Uster', 'Швейцария'), -- GeoNames 2658216
  ('Winterthur', 'Швейцария'), -- GeoNames 2657970
  ('Zürich', 'Швейцария'), -- GeoNames 2657896
  ('Borås', 'Швеция'), -- GeoNames 2720501
  ('Gävle', 'Швеция'), -- GeoNames 2712414
  ('Gothenburg', 'Швеция'), -- GeoNames 2711537
  ('Haninge', 'Швеция'), -- GeoNames 2707953
  ('Helsingborg', 'Швеция'), -- GeoNames 2706767
  ('Huddinge', 'Швеция'), -- GeoNames 2704620
  ('Jönköping', 'Швеция'), -- GeoNames 2702979
  ('Linköping', 'Швеция'), -- GeoNames 2694762
  ('Luleå', 'Швеция'), -- GeoNames 604490
  ('Lund', 'Швеция'), -- GeoNames 2693678
  ('Malmö', 'Швеция'), -- GeoNames 2692969
  ('Norrköping', 'Швеция'), -- GeoNames 2688368
  ('Örebro', 'Швеция'), -- GeoNames 2686657
  ('Södertälje', 'Швеция'), -- GeoNames 2676176
  ('Sollentuna', 'Швеция'), -- GeoNames 2675408
  ('Stockholm', 'Швеция'), -- GeoNames 2673730
  ('Umeå', 'Швеция'), -- GeoNames 602150
  ('Uppsala', 'Швеция'), -- GeoNames 2666199
  ('Västerås', 'Швеция'), -- GeoNames 2664454
  ('Växjö', 'Швеция'), -- GeoNames 2663536
  ('Longyearbyen', 'Шпицберген и Ян-Майен'), -- GeoNames 2729907
  ('Ambalantota', 'Шри-Ланка'), -- GeoNames 1251568
  ('Battaramulla South', 'Шри-Ланка'), -- GeoNames 1250164
  ('Batticaloa', 'Шри-Ланка'), -- GeoNames 1250161
  ('Colombo', 'Шри-Ланка'), -- GeoNames 1248991
  ('Dambulla', 'Шри-Ланка'), -- GeoNames 1248749
  ('Dehiwala-Mount Lavinia', 'Шри-Ланка'), -- GeoNames 1234569
  ('Galle', 'Шри-Ланка'), -- GeoNames 1246294
  ('Jaffna', 'Шри-Ланка'), -- GeoNames 1242833
  ('Kalmunai', 'Шри-Ланка'), -- GeoNames 1242110
  ('Kandy', 'Шри-Ланка'), -- GeoNames 1241622
  ('Katunayaka', 'Шри-Ланка'), -- GeoNames 1240935
  ('Maharagama', 'Шри-Ланка'), -- GeoNames 1236854
  ('Matara', 'Шри-Ланка'), -- GeoNames 1235846
  ('Moratuwa', 'Шри-Ланка'), -- GeoNames 1234633
  ('Negombo', 'Шри-Ланка'), -- GeoNames 1233369
  ('Pita Kotte', 'Шри-Ланка'), -- GeoNames 1230089
  ('Point Pedro', 'Шри-Ланка'), -- GeoNames 1229989
  ('Sri Jayewardenepura Kotte', 'Шри-Ланка'), -- GeoNames 1238992
  ('Trincomalee', 'Шри-Ланка'), -- GeoNames 1226260
  ('Valvedditturai', 'Шри-Ланка'), -- GeoNames 1225142
  ('Ambato', 'Эквадор'), -- GeoNames 3660689
  ('Babahoyo', 'Эквадор'), -- GeoNames 3660418
  ('Cuenca', 'Эквадор'), -- GeoNames 3658666
  ('Daule', 'Эквадор'), -- GeoNames 3658501
  ('Eloy Alfaro', 'Эквадор'), -- GeoNames 3658192
  ('Esmeraldas', 'Эквадор'), -- GeoNames 3657990
  ('Guayaquil', 'Эквадор'), -- GeoNames 3657509
  ('Ibarra', 'Эквадор'), -- GeoNames 3655673
  ('La Libertad', 'Эквадор'), -- GeoNames 3655131
  ('Latacunga', 'Эквадор'), -- GeoNames 3654870
  ('Loja', 'Эквадор'), -- GeoNames 3654667
  ('Machala', 'Эквадор'), -- GeoNames 3654533
  ('Manta', 'Эквадор'), -- GeoNames 3654410
  ('Milagro', 'Эквадор'), -- GeoNames 3654215
  ('Portoviejo', 'Эквадор'), -- GeoNames 3652941
  ('Quevedo', 'Эквадор'), -- GeoNames 3652567
  ('Quito', 'Эквадор'), -- GeoNames 3652462
  ('Riobamba', 'Эквадор'), -- GeoNames 3652350
  ('Santo Domingo de los Colorados', 'Эквадор'), -- GeoNames 3651297
  ('Tulcán', 'Эквадор'), -- GeoNames 3650472
  ('Aconibe', 'Экваториальная Гвинея'), -- GeoNames 2310547
  ('Añisoc', 'Экваториальная Гвинея'), -- GeoNames 2310309
  ('Bata', 'Экваториальная Гвинея'), -- GeoNames 2310046
  ('Ciudad de la Paz', 'Экваториальная Гвинея'), -- GeoNames 12226438
  ('Ebebiyin', 'Экваториальная Гвинея'), -- GeoNames 2309332
  ('Malabo', 'Экваториальная Гвинея'), -- GeoNames 2309527
  ('Af’abet', 'Эритрея'), -- GeoNames 344783
  ('Asmara', 'Эритрея'), -- GeoNames 343300
  ('Assab', 'Эритрея'), -- GeoNames 343386
  ('Barentu', 'Эритрея'), -- GeoNames 342711
  ('Himora', 'Эритрея'), -- GeoNames 334717
  ('Keren', 'Эритрея'), -- GeoNames 333287
  ('Massawa', 'Эритрея'), -- GeoNames 330546
  ('Mendefera', 'Эритрея'), -- GeoNames 344901
  ('Manzini', 'Эсватини'), -- GeoNames 934995
  ('Mbabane', 'Эсватини'), -- GeoNames 934985
  ('Вильянди', 'Эстония'), -- GeoNames 587577
  ('Кохтла-Ярве', 'Эстония'), -- GeoNames 591260
  ('Маарду', 'Эстония'), -- GeoNames 590447
  ('Нарва', 'Эстония'), -- GeoNames 590031
  ('Пярну', 'Эстония'), -- GeoNames 589580
  ('Таллин', 'Эстония'), -- GeoNames 588409
  ('Тарту', 'Эстония'), -- GeoNames 588335
  ('Addis Ababa', 'Эфиопия'), -- GeoNames 344979
  ('Ārabī', 'Эфиопия'), -- GeoNames 343749
  ('Arba Minch', 'Эфиопия'), -- GeoNames 343663
  ('Awasa', 'Эфиопия'), -- GeoNames 343137
  ('Bahir Dar', 'Эфиопия'), -- GeoNames 342884
  ('Bishoftu', 'Эфиопия'), -- GeoNames 339666
  ('Dessie', 'Эфиопия'), -- GeoNames 339219
  ('Dīla', 'Эфиопия'), -- GeoNames 338998
  ('Dire Dawa', 'Эфиопия'), -- GeoNames 338832
  ('Gonder', 'Эфиопия'), -- GeoNames 336014
  ('Harar', 'Эфиопия'), -- GeoNames 335035
  ('Hosa’ina', 'Эфиопия'), -- GeoNames 334609
  ('Jijiga', 'Эфиопия'), -- GeoNames 333795
  ('Jimma', 'Эфиопия'), -- GeoNames 333772
  ('Mek''ele', 'Эфиопия'), -- GeoNames 331180
  ('Nazrēt', 'Эфиопия'), -- GeoNames 330186
  ('Nek’emtē', 'Эфиопия'), -- GeoNames 330118
  ('Shashamane', 'Эфиопия'), -- GeoNames 328689
  ('Sodo', 'Эфиопия'), -- GeoNames 7910079
  ('Warder', 'Эфиопия'), -- GeoNames 326282
  ('Grytviken', 'Южная Георгия и Южные Сандвичевы о-ва'), -- GeoNames 3426466
  ('Benoni', 'Южно-Африканская Республика'), -- GeoNames 1020098
  ('Bloemfontein', 'Южно-Африканская Республика'), -- GeoNames 1018725
  ('Boksburg', 'Южно-Африканская Республика'), -- GeoNames 1017780
  ('Cape Town', 'Южно-Африканская Республика'), -- GeoNames 3369157
  ('Durban', 'Южно-Африканская Республика'), -- GeoNames 1007311
  ('East London', 'Южно-Африканская Республика'), -- GeoNames 1006984
  ('Emalahleni', 'Южно-Африканская Республика'), -- GeoNames 939270
  ('Evaton', 'Южно-Африканская Республика'), -- GeoNames 1004866
  ('Gqeberha', 'Южно-Африканская Республика'), -- GeoNames 964420
  ('Johannesburg', 'Южно-Африканская Республика'), -- GeoNames 993800
  ('Krugersdorp', 'Южно-Африканская Республика'), -- GeoNames 986822
  ('Newcastle', 'Южно-Африканская Республика'), -- GeoNames 971421
  ('Pietermaritzburg', 'Южно-Африканская Республика'), -- GeoNames 965301
  ('Pretoria', 'Южно-Африканская Республика'), -- GeoNames 964137
  ('Rustenburg', 'Южно-Африканская Республика'), -- GeoNames 958724
  ('Soshanguve', 'Южно-Африканская Республика'), -- GeoNames 954013
  ('Soweto', 'Южно-Африканская Республика'), -- GeoNames 953781
  ('Thembisa', 'Южно-Африканская Республика'), -- GeoNames 949880
  ('Vereeniging', 'Южно-Африканская Республика'), -- GeoNames 944385
  ('Welkom', 'Южно-Африканская Республика'), -- GeoNames 940909
  ('Aweil', 'Южный Судан'), -- GeoNames 364367
  ('Bor', 'Южный Судан'), -- GeoNames 377241
  ('Gogrial', 'Южный Судан'), -- GeoNames 374739
  ('Juba', 'Южный Судан'), -- GeoNames 373303
  ('Kafia Kingi', 'Южный Судан'), -- GeoNames 373130
  ('Kuacjok', 'Южный Судан'), -- GeoNames 371712
  ('Leer', 'Южный Судан'), -- GeoNames 371466
  ('Malakal', 'Южный Судан'), -- GeoNames 370737
  ('Pajok', 'Южный Судан'), -- GeoNames 375495
  ('Rumbek', 'Южный Судан'), -- GeoNames 367927
  ('Tonj', 'Южный Судан'), -- GeoNames 365763
  ('Torit', 'Южный Судан'), -- GeoNames 365742
  ('Wau', 'Южный Судан'), -- GeoNames 363885
  ('Winejok', 'Южный Судан'), -- GeoNames 363807
  ('Yambio', 'Южный Судан'), -- GeoNames 363656
  ('Yei', 'Южный Судан'), -- GeoNames 363619
  ('Barrett Town', 'Ямайка'), -- GeoNames 10400280
  ('Half Way Tree', 'Ямайка'), -- GeoNames 3490165
  ('Kingston', 'Ямайка'), -- GeoNames 3489854
  ('Linstead', 'Ямайка'), -- GeoNames 3489760
  ('Mandeville', 'Ямайка'), -- GeoNames 3489577
  ('May Pen', 'Ямайка'), -- GeoNames 3489523
  ('Montego Bay', 'Ямайка'), -- GeoNames 3489460
  ('Ocho Rios', 'Ямайка'), -- GeoNames 3489239
  ('Old Harbour', 'Ямайка'), -- GeoNames 3489227
  ('Portmore', 'Ямайка'), -- GeoNames 3488981
  ('Savanna-la-Mar', 'Ямайка'), -- GeoNames 3488613
  ('Spanish Town', 'Ямайка'), -- GeoNames 3488465
  ('Aihara', 'Япония'), -- GeoNames 1865689
  ('Chiba', 'Япония'), -- GeoNames 2113015
  ('Fukuoka', 'Япония'), -- GeoNames 1863967
  ('Hamamatsu', 'Япония'), -- GeoNames 1863289
  ('Hiroshima', 'Япония'), -- GeoNames 1862415
  ('Kawasaki', 'Япония'), -- GeoNames 1859642
  ('Kitakyushu', 'Япония'), -- GeoNames 1859307
  ('Kobe', 'Япония'), -- GeoNames 1859171
  ('Kumamoto', 'Япония'), -- GeoNames 1858421
  ('Kyoto', 'Япония'), -- GeoNames 1857910
  ('Nagoya', 'Япония'), -- GeoNames 1856057
  ('Niigata', 'Япония'), -- GeoNames 1855431
  ('Osaka', 'Япония'), -- GeoNames 1853909
  ('Ōta', 'Япония'), -- GeoNames 8469289
  ('Saitama', 'Япония'), -- GeoNames 6940394
  ('Sakai', 'Япония'), -- GeoNames 1853195
  ('Sapporo', 'Япония'), -- GeoNames 2128295
  ('Sendai', 'Япония'), -- GeoNames 2111149
  ('Tokyo', 'Япония'), -- GeoNames 1850147
  ('Yokohama', 'Япония') -- GeoNames 1848354
)
INSERT INTO destinations (title, region)
SELECT source.title, source.region FROM source
WHERE NOT EXISTS (
  SELECT 1 FROM destinations existing
  WHERE lower(existing.title) = lower(source.title)
    AND lower(coalesce(existing.region, '')) = lower(source.region)
);
COMMIT;
