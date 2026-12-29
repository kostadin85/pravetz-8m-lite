# Лицензи и автори

Copyright (c) 2026 kostadin85

| Какво | Лиценз |
|---|---|
| Схема, платка, Gerber, списък за поръчка, документация (1_schema, 2_platka, 3_kicad, 4_gerber, 7_porachka) | CERN-OHL-P v2, файл LICENSE |
| Собствен код: diag.s, diag.cfg, make_eprom.py, mkrom.sh, скриптовете и тестовата обвивка в 6_simulacia | MIT, файл LICENSE-MIT |

## Чужда работа в проекта
- **Логика на компютъра:** по Apple II+ KiCad capture на BitPreserve, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Изменена е: особености на 8М, SRAM с банки, един слот, ATX захранване. Заимстваните части остават под CC BY 4.0.
- **3D модели на елементите** (docs/board.glb, 2_platka/*3d*): от библиотеките на KiCad, [CC BY-SA 4.0 с изключение за проекти](https://www.kicad.org/libraries/license/).
- **Модел на 6502** (6_simulacia/sim/cpu.v, ALU.v): (C) Arlet Ottens. Свободен за ползване, ако се запази бележката във файла. MIT лицензът не го обхваща.
- **Особености на 8М:** по материали на Свилен Хинев, https://biblio.sandacite.com/items/79/pravets-8m. Самите файлове не са включени.
- **Форми на буквите** (U59_chargen_2764.bin, sim/char.hex): шрифт X11 misc-fixed 6x9, обществено достояние.

## Какво не е включено
Оригиналният ROM и знаковият генератор на Правец 8М не са част от проекта и лицензите не дават права върху тях.
