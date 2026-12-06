// The 72 microseasons of the old Japanese calendar, about five days each, in
// Russian and English, without characters or quotes. The day's page and the
// archive show the season the day falls in.
import '../l10n/strings.dart';
import 'day.dart';

/// Month, first day, Russian, English.
const List<(int, int, String, String)> microseasons = [
  (1, 1, 'Под снегом прорастает пшеница', 'Wheat sprouts under the snow'),
  (1, 5, 'Набирает силу петрушка', 'Parsley flourishes'),
  (1, 10, 'Оттаивают родники', 'Springs thaw'),
  (1, 15, 'Кричат фазаны', 'Pheasants begin to call'),
  (1, 20, 'Пробиваются белокопытники', 'Butterburs bud'),
  (1, 25, 'Толстеет лёд на ручьях', 'Ice thickens on the streams'),
  (1, 30, 'Куры начинают нестись', 'Hens begin to lay'),
  (2, 4, 'Восточный ветер растапливает лёд', 'East wind melts the ice'),
  (2, 9, 'Запевают камышовки', 'Bush warblers begin to sing'),
  (2, 14, 'Рыба выходит из-подо льда', 'Fish rise from under the ice'),
  (2, 19, 'Дождь увлажняет землю', 'Rain moistens the soil'),
  (2, 24, 'Стелется туман', 'Mist begins to linger'),
  (3, 1, 'Прорастают травы и почки', 'Grass sprouts, trees bud'),
  (3, 5, 'Просыпаются насекомые', 'Hibernating insects surface'),
  (3, 10, 'Зацветают персики', 'First peach blossoms'),
  (3, 15, 'Гусеницы становятся бабочками', 'Caterpillars become butterflies'),
  (3, 20, 'Воробьи вьют гнёзда', 'Sparrows start to nest'),
  (3, 25, 'Зацветает сакура', 'First cherry blossoms'),
  (3, 30, 'Вдали гремит гром', 'Distant thunder'),
  (4, 4, 'Возвращаются ласточки', 'Swallows return'),
  (4, 9, 'Гуси улетают на север', 'Wild geese fly north'),
  (4, 14, 'Появляются радуги', 'First rainbows'),
  (4, 20, 'Прорастает тростник', 'First reeds sprout'),
  (4, 25, 'Последний иней, растёт рассада риса', 'Last frost, rice seedlings grow'),
  (4, 30, 'Цветут пионы', 'Peonies bloom'),
  (5, 5, 'Запевают лягушки', 'Frogs start singing'),
  (5, 10, 'Выползают черви', 'Worms surface'),
  (5, 15, 'Пробиваются ростки бамбука', 'Bamboo shoots sprout'),
  (5, 21, 'Шелкопряды едят листья шелковицы', 'Silkworms feast on mulberry leaves'),
  (5, 26, 'Цветёт сафлор', 'Safflowers bloom'),
  (5, 31, 'Созревает пшеница', 'Wheat ripens'),
  (6, 6, 'Вылупляются богомолы', 'Praying mantises hatch'),
  (6, 11, 'Над травой светлячки', 'Fireflies rise from the grass'),
  (6, 16, 'Желтеют сливы', 'Plums turn yellow'),
  (6, 21, 'Увядает черноголовка', 'Self-heal withers'),
  (6, 27, 'Цветут ирисы', 'Irises bloom'),
  (7, 2, 'Прорастает пинеллия', 'Crow-dipper sprouts'),
  (7, 7, 'Дуют тёплые ветры', 'Warm winds blow'),
  (7, 12, 'Распускается лотос', 'First lotus blossoms'),
  (7, 17, 'Ястребы учатся летать', 'Hawks learn to fly'),
  (7, 23, 'Павловния завязывает семена', 'Paulownia sets its seeds'),
  (7, 28, 'Влажна земля, душен воздух', 'Earth is damp, air is humid'),
  (8, 2, 'Идут сильные дожди', 'Great rains sometimes fall'),
  (8, 7, 'Дуют прохладные ветры', 'Cool winds blow'),
  (8, 12, 'Поют вечерние цикады', 'Evening cicadas sing'),
  (8, 17, 'Опускается густой туман', 'Thick fog descends'),
  (8, 23, 'Раскрываются коробочки хлопка', 'Cotton bolls open'),
  (8, 28, 'Спадает жара', 'Heat starts to die down'),
  (9, 2, 'Созревает рис', 'Rice ripens'),
  (9, 8, 'Белеет роса на траве', 'Dew glistens white on grass'),
  (9, 13, 'Поют трясогузки', 'Wagtails sing'),
  (9, 18, 'Улетают ласточки', 'Swallows leave'),
  (9, 23, 'Смолкает гром', 'Thunder ceases'),
  (9, 28, 'Насекомые прячутся в землю', 'Insects hole up underground'),
  (10, 3, 'С полей спускают воду', 'Farmers drain the fields'),
  (10, 8, 'Возвращаются дикие гуси', 'Wild geese return'),
  (10, 13, 'Цветут хризантемы', 'Chrysanthemums bloom'),
  (10, 18, 'У порога стрекочут сверчки', 'Crickets chirp by the door'),
  (10, 23, 'Выпадает первый иней', 'First frost'),
  (10, 28, 'Моросят дожди', 'Light rains fall'),
  (11, 2, 'Желтеют клёны и плющ', 'Maples and ivy turn yellow'),
  (11, 7, 'Расцветают камелии', 'Camellias bloom'),
  (11, 12, 'Земля начинает мёрзнуть', 'The land begins to freeze'),
  (11, 17, 'Расцветают нарциссы', 'Daffodils bloom'),
  (11, 22, 'Радуги прячутся', 'Rainbows hide'),
  (11, 27, 'Северный ветер срывает листья', 'North wind strips the leaves'),
  (12, 2, 'Желтеют мандарины', 'Mandarins turn yellow'),
  (12, 7, 'Холодает, приходит зима', 'Cold sets in, winter begins'),
  (12, 12, 'Медведи уходят в берлоги', 'Bears hide in their dens'),
  (12, 17, 'Лосось идёт на нерест', 'Salmon swim upstream'),
  (12, 22, 'Прорастает черноголовка', 'Self-heal sprouts'),
  (12, 27, 'Олени сбрасывают рога', 'Deer shed their antlers'),
];

/// The season [d] falls in. Before 1 January's first season ends, the year's last one.
String seasonOf(Day d, Lang lang) {
  var s = microseasons.last;
  for (final x in microseasons) {
    if (d.month > x.$1 || (d.month == x.$1 && d.day >= x.$2)) s = x;
  }
  return lang == Lang.en ? s.$4 : s.$3;
}
