int pluralIndex(String language, int count) => switch (language) {
  'ay' ||
  'bo' ||
  'cgg' ||
  'dz' ||
  'id' ||
  'ja' ||
  'jbo' ||
  'ka' ||
  'kk' ||
  'km' ||
  'ko' ||
  'ky' ||
  'lo' ||
  'ms' ||
  'my' ||
  'sah' ||
  'su' ||
  'th' ||
  'tt' ||
  'ug' ||
  'vi' ||
  'wo' ||
  'zh' => 0,
  'fa' => 1,
  'ach' ||
  'ak' ||
  'am' ||
  'arn' ||
  'br' ||
  'fil' ||
  'fr' ||
  'gun' ||
  'ln' ||
  'mfe' ||
  'mg' ||
  'mi' ||
  'oc' ||
  'tg' ||
  'ti' ||
  'tr' ||
  'uz' ||
  'wa' => count > 1 ? 1 : 0,
  'jv' => count == 0 ? 0 : 1,
  'is' => count % 10 == 1 && count % 100 != 11 ? 0 : 1,
  'mk' => count % 10 == 1 ? 0 : 1,
  'cs' || 'sk' => switch (count) {
    1 => 0,
    >= 2 && <= 4 => 1,
    _ => 2,
  },
  'csb' || 'pl' => count == 1 ? 0 : (_endsInTwoToFour(count) ? 1 : 2),
  'be' || 'bs' || 'hr' || 'ru' || 'sr' || 'uk' =>
    count % 10 == 1 && count % 100 != 11
        ? 0
        : (_endsInTwoToFour(count) ? 1 : 2),
  'lt' =>
    count % 10 == 1 && count % 100 != 11
        ? 0
        : (count % 10 >= 2 && !_isTeen(count) ? 1 : 2),
  'lv' => count % 10 == 1 && count % 100 != 11 ? 0 : (count != 0 ? 1 : 2),
  'mnk' => switch (count) {
    0 => 0,
    1 => 1,
    _ => 2,
  },
  'ro' => switch (count) {
    1 => 0,
    0 => 1,
    _ => count % 100 > 0 && count % 100 < 20 ? 1 : 2,
  },
  'cy' => switch (count) {
    1 => 0,
    2 => 1,
    8 || 11 => 3,
    _ => 2,
  },
  'kw' => switch (count) {
    1 => 0,
    2 => 1,
    3 => 2,
    _ => 3,
  },
  'gd' => switch (count) {
    1 || 11 => 0,
    2 || 12 => 1,
    > 2 && < 20 => 2,
    _ => 3,
  },
  'sl' => switch (count % 100) {
    1 => 1,
    2 => 2,
    3 || 4 => 3,
    _ => 0,
  },
  'mt' => switch (count) {
    1 => 0,
    0 => 1,
    _ => switch (count % 100) {
      > 1 && < 11 => 1,
      > 10 && < 20 => 2,
      _ => 3,
    },
  },
  'ga' => switch (count) {
    1 => 0,
    2 => 1,
    < 7 => 2,
    < 11 => 3,
    _ => 4,
  },
  'ar' => switch (count) {
    0 => 0,
    1 => 1,
    2 => 2,
    _ => switch (count % 100) {
      >= 3 && <= 10 => 3,
      >= 11 => 4,
      _ => 5,
    },
  },
  _ => count == 1 ? 0 : 1,
};

bool _endsInTwoToFour(int count) =>
    count % 10 >= 2 && count % 10 <= 4 && !_isTeen(count);

bool _isTeen(int count) => count % 100 >= 10 && count % 100 < 20;
