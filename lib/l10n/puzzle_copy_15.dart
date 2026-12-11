// GENERATED HUMAN-CRAFTED 15-LANGUAGE PUZZLE COPY REGISTRY
// Covers all 38 templates (33 core + 5 Collector's Folios) and 9 primitive fallbacks.
import '../engine/sense_engine.dart';

class PuzzleCopy15 {
  static String resolvePrompt(
    PuzzleItem puzzle,
    String localeCode, {
    String? templateId,
  }) {
    if (localeCode == 'en' || localeCode == 'id') {
      return puzzle.prompt.resolve(localeCode);
    }
    final arch = _archetypeFor(puzzle, templateId);
    return _copy[arch]?[localeCode]?.$1 ?? puzzle.prompt.resolve(localeCode);
  }

  static String resolveHint(
    PuzzleItem puzzle,
    String localeCode, {
    String? templateId,
  }) {
    if (localeCode == 'en' || localeCode == 'id') {
      return puzzle.hint.resolve(localeCode);
    }
    final arch = _archetypeFor(puzzle, templateId);
    return _copy[arch]?[localeCode]?.$2 ?? puzzle.hint.resolve(localeCode);
  }

  static String resolveExplanation(
    PuzzleItem puzzle,
    String localeCode, {
    String? templateId,
  }) {
    if (localeCode == 'en' || localeCode == 'id') {
      return puzzle.explanation.resolve(localeCode);
    }
    final arch = _archetypeFor(puzzle, templateId);
    return _copy[arch]?[localeCode]?.$3 ??
        puzzle.explanation.resolve(localeCode);
  }

  static String _archetypeFor(PuzzleItem puzzle, String? templateId) {
    if (templateId != null) {
      final mapped = _templateMap[templateId];
      if (mapped != null) return mapped;
    }
    if (puzzle.interaction == InteractionType.sequentialPair) {
      return switch (puzzle.primitive) {
        VisualPrimitive.geometry => 'geo_pair',
        VisualPrimitive.color => 'col_pair',
        VisualPrimitive.symbols => 'sym_pair',
        _ => 'num_pair',
      };
    }
    return switch (puzzle.primitive) {
      VisualPrimitive.geometry => 'geo_seq',
      VisualPrimitive.letters => 'let_seq',
      VisualPrimitive.numbers => 'num_seq',
      VisualPrimitive.color => 'col_raven',
      VisualPrimitive.typography => 'typ_mirror',
      VisualPrimitive.symbols => 'sym_seq',
      VisualPrimitive.graphs => 'grp_gear',
      VisualPrimitive.scales => 'scl_lever',
      VisualPrimitive.rhythm => 'rhy_seq',
    };
  }

  static const Map<String, String> _templateMap = {
    'tpl_geo_multi_attr': 'geo_seq',
    'tpl_geo_side_prog': 'geo_seq',
    'tpl_geo_dual_step': 'geo_seq',
    'tpl_geo_pair_mirror': 'geo_pair',
    'tpl_folio_geo_raven_3x3': 'geo_raven',
    'tpl_let_poly_cipher': 'let_seq',
    'tpl_let_skip_grow': 'let_seq',
    'tpl_let_mirror_pair': 'let_mirror',
    'tpl_folio_caesar_wheel': 'let_caesar',
    'tpl_num_poly_seq': 'num_seq',
    'tpl_num_alt_interleave': 'num_seq',
    'tpl_num_fib_shift': 'num_seq',
    'tpl_num_matrix_3x3': 'num_matrix',
    'tpl_folio_magic_square': 'num_magic',
    'tpl_num_pair_sum': 'num_pair',
    'tpl_col_pattern_rule': 'col_raven',
    'tpl_col_matrix_diag': 'col_raven',
    'tpl_col_matrix_mirror': 'col_mirror',
    'tpl_col_pair_match': 'col_pair',
    'tpl_typ_glyph_law': 'typ_mirror',
    'tpl_typ_mirror_y_odd': 'typ_mirror',
    'tpl_typ_rot_90_odd': 'typ_mirror',
    'tpl_typ_double_tap_odd': 'typ_mirror',
    'tpl_folio_double_mirror': 'typ_double_mirror',
    'tpl_sym_astro_cycle': 'sym_seq',
    'tpl_sym_orbit_step': 'sym_seq',
    'tpl_sym_constellation_sum': 'sym_seq',
    'tpl_sym_pair_twin': 'sym_pair',
    'tpl_grp_gear_chain': 'grp_gear',
    'tpl_grp_gear_parity': 'grp_gear',
    'tpl_grp_gear_odd_count': 'grp_gear',
    'tpl_scl_balance_ratio': 'scl_lever',
    'tpl_scl_double_pan': 'scl_lever',
    'tpl_scl_pair_sum': 'num_pair',
    'tpl_folio_paradox_lever': 'scl_lever',
    'tpl_rhy_cadence_pair': 'rhy_seq',
    'tpl_rhy_mirror_beat': 'rhy_seq',
    'tpl_rhy_double_accent': 'rhy_seq',
  };

  static const Map<String, Map<String, (String, String, String)>> _copy = {
    'geo_seq': {
      'zh': (
        '观察图形与金色刻点的规律，选出下一枚图板。',
        '留意边数变化与金色刻点每次旋转的角度。',
        '图形的边数与金色刻点旋转遵循恒定规律，因此得出此答案。',
      ),
      'es': (
        'Observa la secuencia de formas y puntos dorados; elige la siguiente.',
        'Fíjate en cómo cambian los lados y el ángulo del punto dorado en cada paso.',
        'La forma y el ángulo del punto dorado avanzan a ritmo constante.',
      ),
      'hi': (
        'आकृतियों और सुनहरे बिंदु का क्रम देखें, और अगली आकृति चुनें।',
        'प्रत्येक चरण में भुजाओं और सुनहरे बिंदु के कोण में बदलाव देखें।',
        'आकृति और सुनहरे बिंदु का घूर्णन एक स्थिर नियम का पालन करता है।',
      ),
      'ar': (
        'تأمّل تسلسل الأشكال والنقطة الذهبية، واختر الشكل التالي.',
        'راقب تغيّر عدد الأضلاع وزاوية دوران النقطة الذهبية في كل خطوة.',
        'يتقدّم الشكل وزاوية النقطة الذهبية وفق قاعدة ثابتة.',
      ),
      'pt': (
        'Observe a sequência de formas e pontos dourados; escolha a próxima.',
        'Repare em como mudam os lados e o ângulo do ponto dourado a cada passo.',
        'A forma e o ângulo do ponto dourado seguem um ritmo constante.',
      ),
      'fr': (
        'Observez la suite de formes et de points dorés, puis choisissez la suivante.',
        'Suivez l\'évolution des côtés et l\'angle du point doré à chaque étape.',
        'La forme et l\'orientation du point doré progressent selon une loi constante.',
      ),
      'ja': (
        '図形と金色の印の法則を読み解き、次に来る図形を選んでください。',
        '辺の数と金色の印の回転角度が毎回どう変わるかに注目しましょう。',
        '図形の変化と金色の印の回転は一定の法則に従っています。',
      ),
      'ko': (
        '도형과 황금 점의 규칙을 살펴보고 다음에 올 도형을 고르세요.',
        '단계마다 변의 수와 황금 점의 회전 각도가 어떻게 변하는지 보세요.',
        '도형과 황금 점의 회전이 일정한 법칙으로 이어집니다.',
      ),
      'de': (
        'Erkenne das Gesetz der Formen und Goldpunkte und wähle die nächste Tafel.',
        'Achte auf die Anzahl der Seiten und die Drehung des Goldpunkts pro Schritt.',
        'Form und Drehwinkel des Goldpunkts folgen einer festen Regel.',
      ),
      'it': (
        'Osserva la legge delle forme e dei punti dorati, poi scegli la figura successiva.',
        'Nota come cambiano i lati e l\'angolo del punto dorato a ogni passo.',
        'La forma e la rotazione del punto dorato seguono una regola costante.',
      ),
      'ru': (
        'Проследите закон фигур и золотых меток и выберите следующую.',
        'Обратите внимание на изменение сторон и угла золотой метки на каждом шаге.',
        'Форма и поворот золотой метки следуют строгому постоянному закону.',
      ),
      'tr': (
        'Şekillerin ve altın noktaların kuralını çözüp sıradakini seç.',
        'Her adımda kenar sayısının ve altın nokta açısının nasıl değiştiğine bak.',
        'Şekil ve altın nokta dönüşü sabit bir kuralı izler.',
      ),
      'vi': (
        'Quan sát quy luật hình khối và chấm vàng để chọn mảnh tiếp theo.',
        'Chú ý số cạnh và góc xoay của chấm vàng thay đổi ra sao ở mỗi bước.',
        'Hình dạng và góc xoay chấm vàng tuân theo một quy luật cố định.',
      ),
    },
    'geo_pair': {
      'zh': (
        '选出两枚具有相同几何形状的图板。',
        '忽略金色刻点的方向，专注比较两枚图形本身的轮廓。',
        '这两枚图板拥有完全相同的几何结构。',
      ),
      'es': (
        'Toca las dos figuras que comparten la misma forma geométrica.',
        'Ignora la posición del punto dorado y compara solo el contorno.',
        'Ambas figuras comparten exactamente la misma geometría.',
      ),
      'hi': (
        'समान ज्यामितीय आकार वाली दो आकृतियाँ चुनें।',
        'सुनहरे बिंदु की दिशा छोड़ें और केवल मुख्य आकृति की तुलना करें।',
        'दोनों आकृतियों की ज्यामितीय संरचना एक जैसी है।',
      ),
      'ar': (
        'اختر الشكلين اللذين يتشاركان الهندسة نفسها.',
        'تجاهل موضع النقطة الذهبية وقارن بين الشكلين نفسيهما.',
        'هذان الشكلان يتطابقان في البنية الهندسية ذاتها.',
      ),
      'pt': (
        'Toque nas duas figuras que compartilham a mesma forma geométrica.',
        'Ignore a posição do ponto dourado e compare apenas o contorno.',
        'As duas figuras possuem exatamente a mesma geometria.',
      ),
      'fr': (
        'Sélectionnez les deux figures qui partagent la même géométrie.',
        'Ignorez la position du point doré et comparez uniquement la forme.',
        'Ces deux figures partagent exactement la même structure géométrique.',
      ),
      'ja': (
        '同じ幾何学形状を持つ2枚の図板を選んでください。',
        '金色の印の向きは無視して、図形そのものの形を比べましょう。',
        'この2枚は向きが異なっても同じ幾何学構造を持っています。',
      ),
      'ko': (
        '같은 기하학적 형태를 지닌 두 조각을 선택하세요.',
        '황금 점의 위치는 무시하고 도형 자체의 모양만 비교하세요.',
        '두 조각은 방향만 다를 뿐 같은 기하 구조를 지닙니다.',
      ),
      'de': (
        'Wähle die beiden Tafeln mit derselben geometrischen Form.',
        'Ignoriere die Position des Goldpunkts und vergleiche nur die Grundform.',
        'Beide Tafeln teilen exakt dieselbe geometrische Struktur.',
      ),
      'it': (
        'Seleziona le due tessere che condividono la stessa forma geometrica.',
        'Ignora la posizione del punto dorato e confronta solo la figura.',
        'Entrambe le tessere condividono la medesima struttura geometrica.',
      ),
      'ru': (
        'Выберите две плитки с одинаковой геометрической формой.',
        'Не обращайте внимания на золотую метку — сравните сами фигуры.',
        'Обе плитки имеют совершенно одинаковую геометрическую форму.',
      ),
      'tr': (
        'Aynı geometrik şekli paylaşan iki karoyu seç.',
        'Altın noktanın yönünü değil, yalnızca şeklin kendisini karşılaştır.',
        'Bu iki karo aynı geometrik yapıya sahiptir.',
      ),
      'vi': (
        'Chọn hai mảnh có cùng hình dạng hình học.',
        'Bỏ qua vị trí chấm vàng, chỉ so sánh đường nét của hình khối.',
        'Cả hai mảnh đều có cùng cấu trúc hình học.',
      ),
    },
    'geo_raven': {
      'zh': (
        '每行共享一种几何形状，每列共享一个刻点角度，补全 3×3 矩阵。',
        '将第三行的几何形状与第三列的金色刻点角度组合起来。',
        '第三行决定形状，第三列决定金色刻点角度。',
      ),
      'es': (
        'Cada fila comparte una forma y cada columna un ángulo; completa la matriz 3×3.',
        'Combina la forma de la última fila con el ángulo de la última columna.',
        'La última fila define la forma y la última columna el ángulo dorado.',
      ),
      'hi': (
        'हर पंक्ति में एक आकृति और हर स्तंभ में एक कोण समान है; 3×3 मैट्रिक्स पूरा करें।',
        'अंतिम पंक्ति की आकृति को अंतिम स्तंभ के कोण से मिलाएँ।',
        'अंतिम पंक्ति आकृति और अंतिम स्तंभ सुनहरे बिंदु का कोण तय करता है।',
      ),
      'ar': (
        'كل صف يشارك شكلاً وكل عمود يشارك زاوية؛ أكمل مصفوفة 3×3.',
        'ادمج شكل الصف الأخير مع زاوية النقطة الذهبية في العمود الأخير.',
        'الصف الأخير يحدد الشكل والعمود الأخير يحدد الزاوية.',
      ),
      'pt': (
        'Cada linha partilha uma forma e cada coluna um ângulo; complete a matriz 3×3.',
        'Combine a forma da última linha com o ângulo da última coluna.',
        'A última linha define a forma e a última coluna o ângulo dourado.',
      ),
      'fr': (
        'Chaque ligne partage une forme et chaque colonne un angle ; complétez la matrice 3×3.',
        'Associez la forme de la dernière ligne à l\'angle de la dernière colonne.',
        'La dernière ligne fixe la forme et la dernière colonne l\'angle du point doré.',
      ),
      'ja': (
        '各行は同じ図形、各列は同じ印の角度を共有します。3×3の行列を完成させてください。',
        '最下行の図形と最右列の角度を組み合わせましょう。',
        '最下行が図形を、最右列が金色の印の角度を定めています。',
      ),
      'ko': (
        '각 행은 같은 도형을, 각 열은 같은 각도를 공유합니다. 3×3 행렬을 완성하세요.',
        '마지막 행의 도형과 마지막 열의 각도를 결합하세요.',
        '마지막 행이 도형을, 마지막 열이 황금 점 각도를 결정합니다.',
      ),
      'de': (
        'Jede Zeile teilt eine Form, jede Spalte einen Winkel; vervollständige die 3×3-Matrix.',
        'Kombiniere die Form der letzten Zeile mit dem Winkel der letzten Spalte.',
        'Die letzte Zeile bestimmt die Form, die letzte Spalte den Goldpunkt-Winkel.',
      ),
      'it': (
        'Ogni riga condivide una forma e ogni colonna un angolo; completa la matrice 3×3.',
        'Unisci la forma dell\'ultima riga con l\'angolo dell\'ultima colonna.',
        'L\'ultima riga determina la forma e l\'ultima colonna l\'angolo dorato.',
      ),
      'ru': (
        'В каждой строке одна фигура, в каждом столбце один угол; дополните матрицу 3×3.',
        'Соедините фигуру последней строки с углом последнего столбца.',
        'Последняя строка задаёт фигуру, а последний столбец — угол метки.',
      ),
      'tr': (
        'Her satır bir şekli, her sütun bir açıyı paylaşır; 3×3 matrisi tamamla.',
        'Son satırın şeklini son sütunun altın nokta açısıyla birleştir.',
        'Son satır şekli, son sütun ise altın nokta açısını belirler.',
      ),
      'vi': (
        'Mỗi hàng chung một hình khối, mỗi cột chung một góc chấm vàng; hoàn thiện ma trận 3×3.',
        'Kết hợp hình ở hàng cuối với góc chấm vàng ở cột cuối.',
        'Hàng cuối quy định hình khối và cột cuối quy định góc chấm vàng.',
      ),
    },
    'let_seq': {
      'zh': ('找出字母序列中的递进规律，选出缺失的字母。', '计算相邻字母在字母表中的间隔步数。', '按相同字母步长推演即可得出该字母。'),
      'es': (
        'Descubre la ley que rige la secuencia de letras y elige la que falta.',
        'Cuenta cuántos pasos avanza cada letra en el alfabeto.',
        'Aplicar el mismo salto alfabético conduce a esta letra.',
      ),
      'hi': (
        'अक्षरों के क्रम का नियम पहचानें और लुप्त अक्षर चुनें।',
        'वर्णमाला में प्रत्येक अक्षर के बीच के अंतर को गिनें।',
        'समान अक्षर अंतर लागू करने पर यही उत्तर मिलता है।',
      ),
      'ar': (
        'اكتشف القانون الذي يحكم تسلسل الحروف واختر الحرف المفقود.',
        'احسب عدد الخطوات بين كل حرف والذي يليه في الأبجدية.',
        'تطبيق القفزة الأبجدية نفسها يقود إلى هذا الحرف.',
      ),
      'pt': (
        'Descubra a regra da sequência de letras e escolha a letra em falta.',
        'Conte quantas posições cada letra avança no alfabeto.',
        'Aplicando o mesmo salto alfabético chega-se a esta letra.',
      ),
      'fr': (
        'Déduisez la loi de cette suite de lettres et choisissez la lettre manquante.',
        'Comptez le nombre de pas entre chaque lettre dans l\'alphabet.',
        'En appliquant le même écart alphabétique, on obtient cette lettre.',
      ),
      'ja': (
        '文字の並びに隠された規則を見つけ、欠けている文字を選んでください。',
        'アルファベット順で隣り合う文字の進み方を数えてみましょう。',
        '同じ間隔で文字を進めるとこの答えになります。',
      ),
      'ko': (
        '알파벳 수열의 규칙을 찾아 빈칸에 들어갈 글자를 고르세요.',
        '알파벳 순서에서 각 글자 사이의 간격을 세어 보세요.',
        '같은 알파벳 간격을 적용하면 이 글자가 됩니다.',
      ),
      'de': (
        'Entdecke das Gesetz der Buchstabenfolge und wähle den fehlenden Buchstaben.',
        'Zähle die Schritte zwischen den Buchstaben im Alphabet.',
        'Derselbe Buchstabenschritt führt eindeutig zu diesem Ergebnis.',
      ),
      'it': (
        'Scopri la legge della sequenza di lettere e scegli la lettera mancante.',
        'Conta di quanti passi avanza ogni lettera nell\'alfabeto.',
        'Applicando lo stesso passo alfabetico si ottiene questa lettera.',
      ),
      'ru': (
        'Найдите закономерность в ряду букв и выберите недостающую.',
        'Посчитайте шаг между соседними буквами в алфавите.',
        'Тот же алфавитный шаг приводит к этой букве.',
      ),
      'tr': (
        'Harf dizisindeki kuralı çöz ve eksik harfi seç.',
        'Alfabede ardışık harfler arasındaki adım sayısını say.',
        'Aynı alfabetik adımı uygulamak bu harfe götürür.',
      ),
      'vi': (
        'Tìm quy luật của dãy chữ cái và chọn chữ còn thiếu.',
        'Đếm khoảng cách bước nhảy giữa các chữ cái trong bảng chữ cái.',
        'Áp dụng đúng bước nhảy chữ cái đó sẽ ra đáp án này.',
      ),
    },
    'let_mirror': {
      'zh': (
        '每个字母都与字母表另一端的镜像字母成对，补全最后一对。',
        '将前一个字母从 A–Z 两端对称映射即可找到答案。',
        '该字母与字母表对称端精确成镜。',
      ),
      'es': (
        'Cada letra se empareja con su reflejo desde el extremo opuesto del alfabeto.',
        'Refleja la letra anterior desde el otro extremo de A–Z.',
        'Esta letra es el espejo exacto en el eje A–Z.',
      ),
      'hi': (
        'प्रत्येक अक्षर वर्णमाला के विपरीत सिरे के अपने दर्पण अक्षर से जुड़ता है।',
        'पिछले अक्षर को A–Z के विपरीत छोर से प्रतिबिंबित करें।',
        'यह अक्षर A–Z अक्ष पर सटीक दर्पण युग्म बनाता है।',
      ),
      'ar': (
        'يقترن كل حرف بمرآته من الطرف المقابل للأبجدية؛ أكمل الزوج الأخير.',
        'اعكس الحرف السابق من الطرف المقابل في الأبجدية A–Z.',
        'هذا الحرف هو الانعكاس الدقيق على محور A–Z.',
      ),
      'pt': (
        'Cada letra forma par com o seu espelho no extremo oposto do alfabeto.',
        'Espelhe a letra anterior a partir do outro extremo de A–Z.',
        'Esta letra é o espelho exato no eixo A–Z.',
      ),
      'fr': (
        'Chaque lettre s\'apparie avec son miroir à l\'extrémité opposée de l\'alphabet.',
        'Reflétez la lettre précédente depuis l\'autre bout de A–Z.',
        'Cette lettre forme le miroir exact sur l\'axe A–Z.',
      ),
      'ja': (
        '各文字はアルファベットの反対側の鏡文字と対になります。最後の対を完成させてください。',
        '直前の文字をA–Zの反対側から数えて鏡合わせにしましょう。',
        'A–Zの対称軸で正確に鏡映しとなる文字です。',
      ),
      'ko': (
        '각 글자는 알파벳 반대편 끝의 거울 글자와 짝을 이룹니다. 마지막 짝을 완성하세요.',
        '앞 글자를 A–Z 반대쪽 끝에서 대칭시켜 보세요.',
        'A–Z 대칭축에서 정확히 마주 보는 거울 글자입니다.',
      ),
      'de': (
        'Jeder Buchstabe paart sich mit seinem Spiegelbild vom anderen Ende des Alphabets.',
        'Spiegle den vorherigen Buchstaben über die A–Z-Achse.',
        'Dieser Buchstabe ist das exakte Spiegelbild auf der A–Z-Achse.',
      ),
      'it': (
        'Ogni lettera si abbina al suo specchio dall\'estremo opposto dell\'alfabeto.',
        'Rifletti la lettera precedente dall\'estremo opposto di A–Z.',
        'Questa lettera è il riflesso esatto sull\'asse A–Z.',
      ),
      'ru': (
        'Каждая буква образует пару со своим зеркалом с другого конца алфавита.',
        'Отразите предыдущую букву с противоположного конца A–Z.',
        'Эта буква — точное зеркальное отражение по оси A–Z.',
      ),
      'tr': (
        'Her harf, alfabenin karşı ucundaki aynasıyla eşleşir; son çifti tamamla.',
        'Önceki harfi A–Z ekseninin karşı ucundan yansıt.',
        'Bu harf A–Z eksenindeki tam ayna karşılığıdır.',
      ),
      'vi': (
        'Mỗi chữ cái ghép cặp với ảnh gương của nó ở đầu kia bảng chữ cái.',
        'Phản chiếu chữ cái đứng trước từ đầu đối diện của dãy A–Z.',
        'Chữ cái này là cặp gương chính xác qua trục A–Z.',
      ),
    },
    'let_caesar': {
      'zh': (
        '从第一组字母推导出佛罗伦萨移位密码，并加密目标字母。',
        '先看第一组向后移动了几位，再对目标字母施加相同移位。',
        '应用相同的凯撒移位即可得到正确的密文字母。',
      ),
      'es': (
        'Deduce el desplazamiento del cifrado florentino en el primer par y codifica la letra final.',
        'Cuenta cuántos lugares avanza el primer par y aplica el mismo desplazamiento.',
        'El mismo desplazamiento César transforma la letra objetivo en esta respuesta.',
      ),
      'hi': (
        'पहले युग्म से फ्लोरेंटाइन सिफर का अंतर पहचानें और अंतिम अक्षर को कूटबद्ध करें।',
        'पहले युग्म में अक्षर कितने स्थान आगे बढ़ा, वही अंतर अगले अक्षर पर लगाएँ।',
        'समान सीज़र शिफ्ट लागू करने पर सही कूट अक्षर प्राप्त होता है।',
      ),
      'ar': (
        'استنتج مقدار إزاحة الشيفرة الفلورنسية من الزوج الأول ثم شفّر الحرف الأخير.',
        'احسب عدد الخطوات في الزوج الأول وطبّق الإزاحة نفسها.',
        'تطبيق إزاحة قيصر نفسها يحوّل الحرف إلى هذه النتيجة.',
      ),
      'pt': (
        'Deduza o deslocamento da cifra florentina no primeiro par e codifique a letra final.',
        'Veja quantas posições o primeiro par avançou e aplique o mesmo salto.',
        'Aplicar a mesma cifra de César revela a letra correta.',
      ),
      'fr': (
        'Déduisez le décalage du chiffre florentin sur la première paire, puis codez la lettre finale.',
        'Comptez le décalage de la première paire et appliquez-le à la lettre cible.',
        'Le même décalage de César produit exactement cette lettre.',
      ),
      'ja': (
        '最初の組からフィレンツェ暗号のずらし幅を読み解き、最後の文字を暗号化してください。',
        '最初の2文字が何文字分進んでいるかを数え、同じ幅だけ進めましょう。',
        '同じシーザー暗号のシフトを適用するとこの文字になります。',
      ),
      'ko': (
        '첫 번째 쌍에서 피렌체 암호의 이동 폭을 찾아 마지막 글자를 암호화하세요.',
        '첫 쌍이 몇 칸 이동했는지 세고 같은 폭만큼 이동시키세요.',
        '동일한 카이사르 암호 이동을 적용한 정확한 결과입니다.',
      ),
      'de': (
        'Leite die Verschiebung der Florentiner Chiffre aus dem ersten Paar ab und kodiere den Zielbuchstaben.',
        'Zähle die Verschiebung des ersten Paares und wende sie erneut an.',
        'Dieselbe Caesar-Verschiebung ergibt genau diesen Buchstaben.',
      ),
      'it': (
        'Deduci lo slittamento del cifrario fiorentino dalla prima coppia e cifra la lettera finale.',
        'Conta di quanti passi avanza la prima coppia e applica lo stesso scarto.',
        'Lo stesso cifrario di Cesare trasforma la lettera in questa risposta.',
      ),
      'ru': (
        'Определите сдвиг флорентийского шифра по первой паре и зашифруйте последнюю букву.',
        'Посчитайте сдвиг в первой паре и примените его к целевой букве.',
        'Тот же сдвиг Цезаря даёт именно эту букву.',
      ),
      'tr': (
        'İlk çiftten Floransa şifresinin kaydırma miktarını bul ve son harfi şifrele.',
        'İlk çiftin kaç adım ilerlediğini sayıp aynı kaydırmayı uygula.',
        'Aynı Sezar kaydırması hedef harfi bu sonuca dönüştürür.',
      ),
      'vi': (
        'Suy ra độ dịch mật mã Firenze từ cặp đầu tiên rồi mã hóa chữ cái cuối.',
        'Đếm số bước dịch ở cặp mẫu và áp dụng đúng bước dịch ấy.',
        'Áp dụng cùng phép dịch Caesar sẽ cho ra chữ cái này.',
      ),
    },
    'num_seq': {
      'zh': ('找出数列中的运算规律，补全缺失的数字。', '观察相邻数字之间的差值或倍增变化。', '延续该数值规律即可精确得出此数。'),
      'es': (
        'Descubre la ley numérica de la secuencia y elige el número que falta.',
        'Observa las diferencias entre números consecutivos.',
        'Seguir la misma progresión numérica conduce a este valor.',
      ),
      'hi': (
        'संख्या श्रृंखला का नियम पहचानें और लुप्त संख्या चुनें।',
        'लगातार संख्याओं के बीच के अंतर या पैटर्न पर ध्यान दें।',
        'इसी संख्यात्मक क्रम को आगे बढ़ाने पर सही उत्तर मिलता है।',
      ),
      'ar': (
        'اكتشف القانون العددي في المتتالية واختر الرقم المفقود.',
        'راقب الفروق بين الأرقام المتتالية لاكتشاف النمط.',
        'استمرار التقدم العددي نفسه يقود إلى هذه القيمة.',
      ),
      'pt': (
        'Descubra a regra numérica da sequência e escolha o número em falta.',
        'Observe as diferenças entre os números consecutivos.',
        'Seguir a mesma progressão conduz a este valor exato.',
      ),
      'fr': (
        'Déduisez la loi numérique de cette suite et choisissez le nombre manquant.',
        'Observez les écarts entre les nombres consécutifs.',
        'La poursuite de cette progression mène exactement à ce nombre.',
      ),
      'ja': (
        '数列に潜む法則を読み解き、欠けている数字を選んでください。',
        '隣り合う数字の差や増え方の変化に注目しましょう。',
        '同じ数の規則を続けるとこの値になります。',
      ),
      'ko': (
        '수열의 규칙을 찾아 빈칸에 들어갈 숫자를 고르세요.',
        '이웃한 숫자들의 차이나 증가 패턴을 살펴보세요.',
        '같은 수열 규칙을 이어가면 이 값이 됩니다.',
      ),
      'de': (
        'Erkenne das Zahlengesetz der Folge und wähle die fehlende Zahl.',
        'Betrachte die Abstände zwischen aufeinanderfolgenden Zahlen.',
        'Das Fortführen derselben Zahlenregel liefert diesen Wert.',
      ),
      'it': (
        'Individua la legge numerica della sequenza e scegli il numero mancante.',
        'Osserva le differenze tra i numeri consecutivi.',
        'Proseguendo con la stessa progressione si ottiene questo numero.',
      ),
      'ru': (
        'Найдите числовую закономерность и выберите недостающее число.',
        'Посмотрите на разности между соседними числами.',
        'Продолжение этой прогрессии даёт именно это число.',
      ),
      'tr': (
        'Sayı dizisindeki kuralı çöz ve eksik sayıyı seç.',
        'Ardışık sayılar arasındaki farklara dikkat et.',
        'Aynı sayısal kuralı sürdürmek bu değere ulaştırır.',
      ),
      'vi': (
        'Tìm quy luật của dãy số và chọn con số còn thiếu.',
        'Quan sát hiệu số hoặc bước tăng giữa các số liền kề.',
        'Tiếp tục đúng quy luật số học đó sẽ ra kết quả này.',
      ),
    },
    'num_matrix': {
      'zh': (
        '观察 3×3 数字矩阵的行与列规律，补全缺失的数字。',
        '分别比较每行横向与每列纵向的固定增量。',
        '结合行与列的恒定步长即可推出该数字。',
      ),
      'es': (
        'Observa cómo avanzan las filas y columnas de la matriz 3×3 y elige el número que falta.',
        'Compara el paso constante de izquierda a derecha y de arriba abajo.',
        'Tanto la fila como la columna convergen en este valor exacto.',
      ),
      'hi': (
        '3×3 संख्या मैट्रिक्स की पंक्तियों और स्तंभों का नियम देखें और लुप्त संख्या चुनें।',
        'प्रत्येक पंक्ति और स्तंभ में स्थिर वृद्धि की जाँच करें।',
        'पंक्ति और स्तंभ दोनों का नियम इसी संख्या पर मिलता है।',
      ),
      'ar': (
        'راقب نمط الصفوف والأعمدة في مصفوفة 3×3 واختر الرقم المفقود.',
        'قارن الزيادة الثابتة عبر الصفوف وعبر الأعمدة.',
        'تلتقي قاعدة الصف والعمود معاً عند هذه القيمة.',
      ),
      'pt': (
        'Observe como avançam linhas e colunas na matriz 3×3 e complete o número em falta.',
        'Compare o passo constante em cada linha e em cada coluna.',
        'Tanto a linha quanto a coluna convergem para este valor.',
      ),
      'fr': (
        'Observez la progression des lignes et colonnes de la matrice 3×3 et trouvez le nombre manquant.',
        'Comparez l\'écart constant de chaque ligne et de chaque colonne.',
        'La règle de la ligne et celle de la colonne convergent vers ce nombre.',
      ),
      'ja': (
        '3×3の数値行列における行と列の法則を見つけ、空欄の数字を選んでください。',
        '横の増え方と縦の増え方が一定であることに注目しましょう。',
        '行と列の法則が交わる唯一の値がこの数字です。',
      ),
      'ko': (
        '3×3 숫자 행렬의 행과 열 규칙을 찾아 빈칸의 숫자를 고르세요.',
        '가로 방향과 세로 방향의 일정한 증가 폭을 확인하세요.',
        '행과 열의 규칙이 모두 일치하는 정확한 값입니다.',
      ),
      'de': (
        'Erkenne die Zeilen- und Spaltenregel der 3×3-Matrix und ergänze die fehlende Zahl.',
        'Vergleiche den festen Schritt in jeder Zeile und jeder Spalte.',
        'Zeilen- und Spaltenregel treffen sich exakt bei diesem Wert.',
      ),
      'it': (
        'Osserva come progrediscono righe e colonne nella matrice 3×3 e trova il numero mancante.',
        'Confronta il passo costante lungo le righe e lungo le colonne.',
        'La legge di riga e quella di colonna convergono su questo numero.',
      ),
      'ru': (
        'Проследите закон строк и столбцов матрицы 3×3 и выберите недостающее число.',
        'Сравните постоянный шаг по строкам и по столбцам.',
        'Законы строки и столбца сходятся на этом числе.',
      ),
      'tr': (
        '3×3 sayı matrisindeki satır ve sütun kuralını çözüp eksik sayıyı seç.',
        'Her satır ve sütundaki sabit artış miktarını karşılaştır.',
        'Hem satır hem sütun kuralı bu sayıda birleşir.',
      ),
      'vi': (
        'Quan sát quy luật hàng và cột trong ma trận số 3×3 rồi điền số còn thiếu.',
        'So sánh bước tăng đều theo từng hàng ngang và cột dọc.',
        'Quy luật cả hàng lẫn cột cùng hội tụ tại con số này.',
      ),
    },
    'num_magic': {
      'zh': (
        '幻方：3×3 矩阵的每一行、每一列与两条对角线之和完全相等。',
        '先用完整的一行算出幻和，再减去同线的另外两数。',
        '此数字使所有行、列与对角线保持相同的幻和。',
      ),
      'es': (
        'Cuadrado Mágico: cada fila, columna y diagonal suma exactamente lo mismo.',
        'Calcula la suma mágica en una línea completa y resta los otros dos números.',
        'Este valor restaura la constante mágica en toda la matriz.',
      ),
      'hi': (
        'जादुई वर्ग: हर पंक्ति, स्तंभ और विकर्ण का योग बिल्कुल समान है।',
        'किसी पूर्ण पंक्ति का कुल योग निकालें और अन्य दो संख्याएँ घटाएँ।',
        'यह संख्या सभी पंक्तियों, स्तंभों और विकर्णों का समान योग पूरा करती है।',
      ),
      'ar': (
        'المربع السحري: مجموع كل صف وعمود وقطر متساوٍ تماماً.',
        'احسب المجموع السحري من صف مكتمل ثم اطرح الرقمين الآخرين.',
        'هذا الرقم يعيد التوازن السحري لكل صف وعمود وقطر.',
      ),
      'pt': (
        'Quadrado Mágico: cada linha, coluna e diagonal tem exatamente a mesma soma.',
        'Calcule a soma mágica numa linha completa e subtraia os outros dois números.',
        'Este número completa a constante mágica em todas as direções.',
      ),
      'fr': (
        'Carré Magique : chaque ligne, colonne et diagonale possède exactement la même somme.',
        'Calculez la somme magique d\'une ligne complète, puis soustrayez les deux autres nombres.',
        'Ce nombre rétablit la constante magique sur toute la grille.',
      ),
      'ja': (
        '魔方陣：すべての行・列・対角線の合計が等しくなります。空欄の数字を選んでください。',
        '数字が揃っている列から合計値を求め、残りの2数を引きましょう。',
        'この数字を入れると縦・横・斜めの和がすべて一致します。',
      ),
      'ko': (
        '마방진: 모든 행, 열, 대각선의 합이 똑같습니다. 빈칸의 숫자를 고르세요.',
        '완성된 한 줄의 합을 구한 뒤 나머지 두 숫자를 빼세요.',
        '이 숫자가 모든 행, 열, 대각선의 마방진 합을 완성합니다.',
      ),
      'de': (
        'Magisches Quadrat: Jede Zeile, Spalte und Diagonale hat exakt dieselbe Summe.',
        'Bestimme die magische Summe aus einer vollständigen Linie und ziehe die anderen zwei Zahlen ab.',
        'Diese Zahl vollendet die magische Konstante in allen Richtungen.',
      ),
      'it': (
        'Quadrato Magico: ogni riga, colonna e diagonale ha esattamente la stessa somma.',
        'Calcola la somma magica da una linea completa e sottrai gli altri due numeri.',
        'Questo numero ripristina la costante magica su tutta la griglia.',
      ),
      'ru': (
        'Магический квадрат: сумма каждой строки, столбца и диагонали одинакова.',
        'Найдите магическую сумму по полной линии и вычтите два других числа.',
        'Это число восстанавливает единую магическую сумму во всех линиях.',
      ),
      'tr': (
        'Sihirli Kare: her satır, sütun ve köşegenin toplamı birebir aynıdır.',
        'Tam bir satırdan sihirli toplamı bul ve diğer iki sayıyı çıkar.',
        'Bu sayı tüm satır, sütun ve köşegenlerde aynı toplamı sağlar.',
      ),
      'vi': (
        'Ma Phương 3×3: tổng mỗi hàng, mỗi cột và hai đường chéo đều bằng nhau.',
        'Tính tổng ma phương từ một hàng đủ 3 số rồi trừ đi hai số còn lại.',
        'Con số này khôi phục hằng số ma phương trên mọi hàng, cột và đường chéo.',
      ),
    },
    'num_pair': {
      'zh': ('选出相加等于右侧目标数值的两枚数字板。', '寻找两张之和恰好等于等号右侧结果的图板。', '这两枚数字相加正好满足等式。'),
      'es': (
        'Toca las dos fichas cuya suma iguala el número objetivo.',
        'Busca dos números que juntos alcancen el resultado a la derecha.',
        'La suma de estas dos fichas completa exactamente la ecuación.',
      ),
      'hi': (
        'उन दो संख्याओं को चुनें जिनका योग लक्ष्य संख्या के बराबर है।',
        'ऐसी दो संख्याएँ खोजें जिन्हें जोड़ने पर दाईं ओर का मान मिले।',
        'इन दोनों संख्याओं का योग समीकरण को पूरा करता है।',
      ),
      'ar': (
        'اختر البطاقتين اللتين يساوي مجموعهما العدد الهدف.',
        'ابحث عن رقمين يحقق مجموعهما الناتج على اليمين.',
        'مجموع هذين الرقمين يحقق المعادلة بدقة.',
      ),
      'pt': (
        'Toque nas duas peças cuja soma iguala o número alvo.',
        'Procure dois números que somados resultem no valor à direita.',
        'A soma dessas duas peças completa a equação com exatidão.',
      ),
      'fr': (
        'Sélectionnez les deux nombres dont la somme égale la valeur cible.',
        'Cherchez deux nombres qui additionnés donnent le résultat à droite.',
        'La somme de ces deux pièces complète exactement l\'équation.',
      ),
      'ja': (
        '合計が目標の数になる2枚の数字板を選んでください。',
        '足し合わせて右側の数に一致する組み合わせを探しましょう。',
        'この2つの数字の和が等式を正確に満たします。',
      ),
      'ko': (
        '더해서 목표 숫자가 되는 두 숫자 조각을 선택하세요.',
        '두 수를 더해 오른쪽 결과와 같아지는 짝을 찾으세요.',
        '두 숫자의 합이 등식을 정확히 만족합니다.',
      ),
      'de': (
        'Wähle die beiden Zahlen, deren Summe den Zielwert ergibt.',
        'Suche zwei Zahlen, die zusammen genau das Ergebnis rechts ergeben.',
        'Die Summe dieser beiden Tafeln erfüllt die Gleichung exakt.',
      ),
      'it': (
        'Seleziona le due tessere la cui somma eguaglia il numero obiettivo.',
        'Cerca due numeri che sommati diano il risultato a destra.',
        'La somma di queste due tessere completa l\'equazione.',
      ),
      'ru': (
        'Выберите две плитки, сумма которых равна целевому числу.',
        'Найдите два числа, дающих в сумме результат справа.',
        'Сумма этих двух чисел точно удовлетворяет равенству.',
      ),
      'tr': (
        'Toplamı hedef sayıya eşit olan iki karoyu seç.',
        'Toplamları sağdaki sonucu veren iki sayıyı bul.',
        'Bu iki sayının toplamı eşitliği tam olarak sağlar.',
      ),
      'vi': (
        'Chọn hai ô số có tổng đúng bằng con số mục tiêu.',
        'Tìm hai số cộng lại khớp với kết quả ở bên phải dấu bằng.',
        'Tổng của hai ô số này hoàn thiện chính xác phép tính.',
      ),
    },
    'col_raven': {
      'zh': (
        '每行共享同一种颜料，每列共享同一种刻纹，补全矩阵。',
        '将最后一行的颜料与最后一列的刻纹组合起来。',
        '最后一行决定颜料，最后一列决定刻纹图案。',
      ),
      'es': (
        'Cada fila comparte un pigmento y cada columna un grabado; completa la matriz.',
        'Combina el pigmento de la última fila con el grabado de la última columna.',
        'La última fila fija el pigmento y la última columna el patrón de grabado.',
      ),
      'hi': (
        'हर पंक्ति में एक रंग और हर स्तंभ में एक नक्काशी समान है; मैट्रिक्स पूरा करें।',
        'अंतिम पंक्ति के रंग को अंतिम स्तंभ की नक्काशी से मिलाएँ।',
        'अंतिम पंक्ति रंग और अंतिम स्तंभ नक्काशी का पैटर्न तय करता है।',
      ),
      'ar': (
        'كل صف يشارك صبغة وكل عمود يشارك نقشاً؛ أكمل المصفوفة.',
        'ادمج لون الصف الأخير مع نقش العمود الأخير.',
        'الصف الأخير يحدد اللون والعمود الأخير يحدد النقش.',
      ),
      'pt': (
        'Cada linha partilha um pigmento e cada coluna uma gravura; complete a matriz.',
        'Combine o pigmento da última linha com a gravura da última coluna.',
        'A última linha define o pigmento e a última coluna o padrão de gravura.',
      ),
      'fr': (
        'Chaque ligne partage un pigment et chaque colonne une gravure ; complétez la matrice.',
        'Associez le pigment de la dernière ligne à la gravure de la dernière colonne.',
        'La dernière ligne fixe le pigment et la dernière colonne le motif gravé.',
      ),
      'ja': (
        '各行は同じ顔料、各列は同じ彫り模様を共有します。行列を完成させてください。',
        '最下行の顔料と最右列の彫り模様を組み合わせましょう。',
        '最下行が顔料を、最右列が彫り模様を定めています。',
      ),
      'ko': (
        '각 행은 같은 안료를, 각 열은 같은 각인 무늬를 공유합니다. 행렬을 완성하세요.',
        '마지막 행의 색과 마지막 열의 각인 무늬를 결합하세요.',
        '마지막 행이 안료를, 마지막 열이 각인 패턴을 결정합니다.',
      ),
      'de': (
        'Jede Zeile teilt ein Pigment, jede Spalte eine Gravur; vervollständige die Matrix.',
        'Kombiniere das Pigment der letzten Zeile mit der Gravur der letzten Spalte.',
        'Die letzte Zeile bestimmt das Pigment, die letzte Spalte die Gravur.',
      ),
      'it': (
        'Ogni riga condivide un pigmento e ogni colonna un\'incisione; completa la matrice.',
        'Unisci il pigmento dell\'ultima riga con l\'incisione dell\'ultima colonna.',
        'L\'ultima riga determina il pigmento e l\'ultima colonna l\'incisione.',
      ),
      'ru': (
        'В каждой строке один пигмент, в каждом столбце одна гравировка; дополните матрицу.',
        'Соедините пигмент последней строки с узором последнего столбца.',
        'Последняя строка задаёт цвет, а последний столбец — гравировку.',
      ),
      'tr': (
        'Her satır bir pigmenti, her sütun bir oymayı paylaşır; matrisi tamamla.',
        'Son satırın rengini son sütunun oyma deseniyle birleştir.',
        'Son satır pigmenti, son sütun oyma desenini belirler.',
      ),
      'vi': (
        'Mỗi hàng chung một sắc màu, mỗi cột chung một hoa văn khắc; hoàn thiện ma trận.',
        'Ghép sắc màu của hàng cuối với hoa văn khắc của cột cuối.',
        'Hàng cuối quyết định màu sắc và cột cuối quyết định hoa văn khắc.',
      ),
    },
    'col_mirror': {
      'zh': (
        '以中轴为镜完成对称倒影（X · Y | Y · ?）。',
        '将左侧两块图板跨过竖直中轴镜像翻转。',
        '跨过中轴镜像 X · Y 得到 Y · X。',
      ),
      'es': (
        'Completa el reflejo especular a través del eje central (X · Y | Y · ?).',
        'Refleja el par izquierdo al otro lado de la línea central.',
        'Reflejar X · Y a través del eje produce Y · X.',
      ),
      'hi': (
        'मध्य अक्ष के पार दर्पण प्रतिबिंब पूरा करें (X · Y | Y · ?)।',
        'बाईं जोड़ी को मध्य रेखा के पार प्रतिबिंबित करें।',
        'X · Y को मध्य अक्ष पर प्रतिबिंबित करने से Y · X प्राप्त होता है।',
      ),
      'ar': (
        'أكمل الانعكاس المرآتي عبر المحور الأوسط (X · Y | Y · ?).',
        'اعكس الزوج الأيسر عبر الخط العمودي الأوسط.',
        'انعكاس X · Y عبر المحور يعطي Y · X.',
      ),
      'pt': (
        'Complete o reflexo espelhado através do eixo central (X · Y | Y · ?).',
        'Espelhe o par esquerdo através da linha vertical central.',
        'Espelhar X · Y através do eixo produz Y · X.',
      ),
      'fr': (
        'Complétez la réflexion miroir par rapport à l\'axe central (X · Y | Y · ?).',
        'Reflétez la paire de gauche de l\'autre côté de l\'axe vertical.',
        'Le miroir de X · Y donne exactement Y · X.',
      ),
      'ja': (
        '中央の軸を挟んで左右対称の鏡映しを完成させてください（X · Y | Y · ?）。',
        '左の2枚を中央の縦線で折り返すように映しましょう。',
        'X · Y を中央軸で鏡映しにすると Y · X になります。',
      ),
      'ko': (
        '가운데 축을 기준으로 거울 대칭을 완성하세요 (X · Y | Y · ?).',
        '왼쪽 두 조각을 가운데 세로선 너머로 그대로 반사하세요.',
        'X · Y를 축에 반사하면 Y · X가 됩니다.',
      ),
      'de': (
        'Vervollständige die Spiegelung an der Mittelachse (X · Y | Y · ?).',
        'Spiegle das linke Paar über die senkrechte Mittelachse.',
        'Die Spiegelung von X · Y an der Achse ergibt Y · X.',
      ),
      'it': (
        'Completa il riflesso speculare rispetto all\'asse centrale (X · Y | Y · ?).',
        'Rifletti la coppia sinistra oltre la linea verticale centrale.',
        'Specchiare X · Y rispetto all\'asse produce Y · X.',
      ),
      'ru': (
        'Дополните зеркальное отражение относительно центральной оси (X · Y | Y · ?).',
        'Отразите левую пару через вертикальную ось в центре.',
        'Зеркальное отражение X · Y даёт Y · X.',
      ),
      'tr': (
        'Orta eksen boyunca ayna yansımasını tamamla (X · Y | Y · ?).',
        'Soldaki çifti dikey orta eksenden karşıya yansıt.',
        'X · Y dizisini eksenden yansıtmak Y · X verir.',
      ),
      'vi': (
        'Hoàn thiện phép phản chiếu gương qua trục giữa (X · Y | Y · ?).',
        'Phản chiếu cặp bên trái qua đường trục dọc ở chính giữa.',
        'Phản chiếu X · Y qua trục giữa sẽ tạo thành Y · X.',
      ),
    },
    'col_pair': {
      'zh': (
        '选出两枚拥有相同刻纹图案的颜料板。',
        '忽略颜色差异，专注找出刻纹线条完全一致的两枚图板。',
        '这两枚图板具有完全相同的刻纹图案。',
      ),
      'es': (
        'Toca las dos placas que comparten exactamente el mismo patrón de grabado.',
        'Ignora el color y compara únicamente las líneas grabadas.',
        'Ambas placas comparten el mismo patrón de grabado.',
      ),
      'hi': (
        'एक ही नक्काशी पैटर्न वाली दो पट्टियाँ चुनें।',
        'रंग को छोड़ें और केवल उकेरी गई रेखाओं की तुलना करें।',
        'दोनों पट्टियों पर नक्काशी का पैटर्न एक समान है।',
      ),
      'ar': (
        'اختر اللوحين اللذين يتشاركان نمط النقش نفسه.',
        'تجاهل اختلاف اللون وقارن خطوط النقش فقط.',
        'يتطابق اللوحان في نمط النقش ذاته.',
      ),
      'pt': (
        'Toque nas duas placas que partilham exatamente a mesma gravura.',
        'Ignore a cor e compare apenas os traços gravados.',
        'As duas placas possuem o mesmo padrão de gravura.',
      ),
      'fr': (
        'Sélectionnez les deux plaques qui partagent exactement la même gravure.',
        'Ignorez la couleur et comparez uniquement le motif gravé.',
        'Ces deux plaques partagent le même motif de gravure.',
      ),
      'ja': (
        '同じ彫り模様を持つ2枚の板を選んでください。',
        '色の違いは無視して、彫られた線の模様だけを比べましょう。',
        'この2枚は全く同じ彫り模様を持っています。',
      ),
      'ko': (
        '같은 각인 무늬를 지닌 두 조각을 선택하세요.',
        '색상은 무시하고 새겨진 선의 무늬만 비교하세요.',
        '두 조각의 각인 패턴이 정확히 일치합니다.',
      ),
      'de': (
        'Wähle die beiden Platten mit exakt demselben Gravurmuster.',
        'Ignoriere die Farbe und vergleiche nur die gravierten Linien.',
        'Beide Platten tragen dasselbe Gravurmuster.',
      ),
      'it': (
        'Seleziona le due lastre che condividono esattamente la stessa incisione.',
        'Ignora il colore e confronta soltanto il motivo inciso.',
        'Entrambe le lastre condividono la stessa incisione.',
      ),
      'ru': (
        'Выберите две плитки с одинаковым узором гравировки.',
        'Не обращайте внимания на цвет — сравните только линии гравировки.',
        'Обе плитки имеют одинаковый узор гравировки.',
      ),
      'tr': (
        'Aynı oyma desenini paylaşan iki levhayı seç.',
        'Rengi değil yalnızca oyulmuş çizgi desenini karşılaştır.',
        'Bu iki levha aynı oyma desenine sahiptir.',
      ),
      'vi': (
        'Chọn hai tấm có cùng hoa văn khắc.',
        'Bỏ qua màu sắc, chỉ so sánh các đường nét hoa văn được khắc.',
        'Cả hai tấm đều có cùng một hoa văn khắc.',
      ),
    },
    'typ_mirror': {
      'zh': (
        '将上方示例中的手稿镜像法则应用到下方字符上。',
        '观察上方字符是如何沿虚线轴翻转的，再对下方字符施加相同变换。',
        '按相同的手稿镜像法则翻转即可得到此字符。',
      ),
      'es': (
        'Aplica a la letra inferior la misma transformación manuscrita mostrada arriba.',
        'Observa cómo se refleja o gira la letra superior y repite la misma ley abajo.',
        'Aplicar la misma transformación manuscrita completa la pareja.',
      ),
      'hi': (
        'ऊपर दिखाए गए हस्तलिपि रूपांतरण को नीचे के अक्षर पर लागू करें।',
        'देखें कि ऊपर का अक्षर किस प्रकार प्रतिबिंबित या घुमाया गया है, वही नियम नीचे लगाएँ।',
        'समान हस्तलिपि नियम लागू करने पर सही अभिविन्यास मिलता है।',
      ),
      'ar': (
        'طبّق التحويل الخطّي الظاهر في الأعلى على الحرف السفلي.',
        'راقب كيف انعكس الحرف العلوي عبر المحور ثم طبّق القانون نفسه أدناه.',
        'تطبيق قانون المخطوطة نفسه يكمل الزوج بدقة.',
      ),
      'pt': (
        'Aplique ao glifo inferior a mesma transformação manuscrita mostrada acima.',
        'Observe como o glifo superior é espelhado ou girado e repita a lei abaixo.',
        'Aplicar a mesma transformação completa o par.',
      ),
      'fr': (
        'Appliquez au glyphe inférieur la même transformation manuscrite que ci-dessus.',
        'Observez la symétrie ou rotation du haut et appliquez exactement la même loi.',
        'Cette orientation suit fidèlement la loi du manuscrit.',
      ),
      'ja': (
        '上段に示された手稿の変換法則を、下段の文字にも適用してください。',
        '上段の文字がどの軸で鏡映し（または回転）されているかを見極めましょう。',
        '同じ手稿の変換法則を適用した正しい向きです。',
      ),
      'ko': (
        '위쪽에 제시된 필사본 변환 법칙을 아래 글자에도 적용하세요.',
        '위 글자가 어느 축으로 반사(또는 회전)되었는지 확인해 그대로 적용하세요.',
        '같은 필사본 변환 법칙을 적용한 정확한 방향입니다.',
      ),
      'de': (
        'Wende dieselbe Manuskript-Transformation von oben auf das untere Zeichen an.',
        'Prüfe, wie das obere Zeichen gespiegelt oder gedreht wurde, und wiederhole es unten.',
        'Diese Ausrichtung folgt exakt dem oberen Manuskriptgesetz.',
      ),
      'it': (
        'Applica al glifo inferiore la stessa trasformazione manoscritta mostrata sopra.',
        'Osserva come il glifo superiore viene riflesso o ruotato e ripeti la legge in basso.',
        'Applicare la stessa legge del manoscritto completa la coppia.',
      ),
      'ru': (
        'Примените к нижнему знаку то же рукописное преобразование, что показано сверху.',
        'Посмотрите, как отразился или повернулся верхний знак, и повторите это ниже.',
        'Это положение точно следует закону рукописи.',
      ),
      'tr': (
        'Yukarıda gösterilen elyazması dönüşümünü alttaki harfe uygula.',
        'Üstteki harfin hangi eksende yansıtıldığını veya döndürüldüğünü incele.',
        'Aynı elyazması kuralını uygulamak çifti tamamlar.',
      ),
      'vi': (
        'Áp dụng cùng phép biến đổi bản thảo ở hàng trên cho ký tự bên dưới.',
        'Quan sát cách ký tự trên được lật gương hay xoay rồi áp dụng y hệt bên dưới.',
        'Hướng ký tự này tuân theo đúng quy luật bản thảo.',
      ),
    },
    'typ_double_mirror': {
      'zh': (
        '对下方字符同时施加水平与垂直双重镜像翻转。',
        '先左右翻转，再上下翻转，相当于完整的双向倒映。',
        '沿双轴连续镜像即可得到此最终形态。',
      ),
      'es': (
        'Refleja el glifo inferior horizontal y verticalmente (doble espejo).',
        'Voltea la letra de izquierda a derecha y luego de arriba abajo.',
        'Reflejar en ambos ejes invierte el glifo por completo.',
      ),
      'hi': (
        'नीचे के अक्षर को क्षैतिज और ऊर्ध्वाधर दोनों अक्षों पर प्रतिबिंबित करें।',
        'पहले बाएँ-दाएँ पलटें, फिर ऊपर-नीचे पलटें।',
        'दोनों अक्षों पर प्रतिबिंबन अक्षर को पूर्णतः उलट देता है।',
      ),
      'ar': (
        'اعكس الحرف السفلي أفقياً وعمودياً معاً (انعكاس ثنائي المحور).',
        'اقلب الحرف يميناً ويساراً ثم اقلبه أعلى وأسفل.',
        'الانعكاس عبر المحورين يقلب الحرف بالكامل.',
      ),
      'pt': (
        'Espelhe o glifo inferior horizontal e verticalmente (reflexão dupla).',
        'Inverta a letra da esquerda para a direita e depois de cima para baixo.',
        'Refletir nos dois eixos inverte completamente o glifo.',
      ),
      'fr': (
        'Reflétez le glyphe inférieur horizontalement ET verticalement (double miroir).',
        'Retournez la lettre de gauche à droite, puis de haut en bas.',
        'La double réflexion sur les deux axes inverse entièrement le glyphe.',
      ),
      'ja': (
        '下段の文字を左右・上下の両軸で二重に鏡映しにしてください。',
        'まず左右反転し、さらに上下反転した形を探しましょう。',
        '2つの軸で鏡映しにすると完全に180度反転した形になります。',
      ),
      'ko': (
        '아래 글자를 가로축과 세로축 모두에 대해 이중 반사하세요.',
        '좌우로 뒤집은 뒤 다시 상하로 뒤집은 모양을 찾으세요.',
        '두 축에 모두 반사하면 완전히 뒤집힌 형태가 됩니다.',
      ),
      'de': (
        'Spiegle das untere Zeichen waagerecht UND senkrecht (Doppelspiegelung).',
        'Spiegle das Zeichen zuerst links-rechts und danach oben-unten.',
        'Die Spiegelung an beiden Achsen kehrt das Zeichen vollständig um.',
      ),
      'it': (
        'Rifletti il glifo inferiore sia orizzontalmente sia verticalmente (doppio specchio).',
        'Ribalta la lettera da sinistra a destra e poi dall\'alto in basso.',
        'La riflessione sui due assi capovolge integralmente il glifo.',
      ),
      'ru': (
        'Отразите нижний знак одновременно по горизонтали и вертикали (двойное зеркало).',
        'Сначала отразите слева направо, затем сверху вниз.',
        'Отражение по обеим осям полностью переворачивает знак.',
      ),
      'tr': (
        'Alttaki harfi hem yatay hem dikey eksende yansıt (çift ayna).',
        'Harfi önce sağ-sol, ardından yukarı-aşağı çevir.',
        'Her iki eksende yansıtmak harfi tamamen tersine çevirir.',
      ),
      'vi': (
        'Lật gương ký tự bên dưới theo cả hai trục ngang và dọc (gương kép).',
        'Lật trái-phải trước, sau đó lật trên-dưới thêm một lần nữa.',
        'Phản chiếu qua cả hai trục sẽ đảo ngược hoàn toàn ký tự.',
      ),
    },
    'sym_seq': {
      'zh': (
        '观察星象徽章的光芒数量规律，选出缺失的徽章。',
        '数一数每枚徽章发射出的金色光芒数量变化。',
        '按恒定的光芒增减规律即可得出此徽章。',
      ),
      'es': (
        'Observa cómo cambian los rayos de cada emblema celeste y elige el siguiente.',
        'Cuenta los rayos dorados de cada símbolo paso a paso.',
        'La progresión constante de rayos determina este emblema.',
      ),
      'hi': (
        'प्रत्येक खगोलीय चिह्न की किरणों का क्रम देखें और अगला चिह्न चुनें।',
        'हर चिह्न में सुनहरी किरणों की संख्या गिनें।',
        'किरणों की स्थिर वृद्धि या क्रम इसी चिह्न को दर्शाता है।',
      ),
      'ar': (
        'راقب تغيّر أشعة كل رمز فلكي واختر الرمز التالي.',
        'عدّ الأشعة الذهبية في كل رمز لاكتشاف الزيادة المنتظمة.',
        'التدرّج المنتظم للأشعة يحدد هذا الرمز بدقة.',
      ),
      'pt': (
        'Observe como variam os raios de cada emblema celeste e escolha o próximo.',
        'Conte os raios dourados em cada símbolo passo a passo.',
        'A progressão regular dos raios define este emblema.',
      ),
      'fr': (
        'Observez l\'évolution des rayons de chaque emblème céleste et choisissez le suivant.',
        'Comptez les rayons dorés de chaque symbole étape par étape.',
        'La progression régulière des rayons désigne cet emblème.',
      ),
      'ja': (
        '天体紋章の光の筋の法則を見つけ、次に来る紋章を選んでください。',
        '各紋章から伸びる金色の光線の本数を順に数えましょう。',
        '光線の増減が一定の規則に従うため、この紋章が正解です。',
      ),
      'ko': (
        '천체 문양의 빛줄기 규칙을 찾아 다음에 올 문양을 고르세요.',
        '각 문양의 황금 빛줄기 개수를 차례대로 세어 보세요.',
        '빛줄기 수가 일정한 규칙으로 변하므로 이 문양이 정답입니다.',
      ),
      'de': (
        'Erkenne das Gesetz der Strahlen an jedem Himmelszeichen und wähle das nächste.',
        'Zähle die goldenen Strahlen jedes Symbols Schritt für Schritt.',
        'Die gleichmäßige Veränderung der Strahlen führt zu diesem Zeichen.',
      ),
      'it': (
        'Osserva come cambiano i raggi di ogni emblema celeste e scegli il successivo.',
        'Conta i raggi dorati di ciascun simbolo passo dopo passo.',
        'La progressione costante dei raggi indica questo emblema.',
      ),
      'ru': (
        'Проследите изменение лучей небесных символов и выберите следующий.',
        'Посчитайте золотые лучи на каждом символе по порядку.',
        'Равномерное изменение числа лучей указывает на этот символ.',
      ),
      'tr': (
        'Göksel simgelerin ışın sayısındaki kuralı bul ve sıradakini seç.',
        'Her simgedeki altın ışınların sayısını sırayla say.',
        'Işınların düzenli artışı bu simgeyi belirler.',
      ),
      'vi': (
        'Quan sát quy luật số tia sáng của các biểu tượng thiên văn và chọn biểu tượng tiếp theo.',
        'Đếm số tia vàng trên từng biểu tượng theo thứ tự.',
        'Quy luật tăng giảm đều của các tia sáng dẫn tới biểu tượng này.',
      ),
    },
    'sym_pair': {
      'zh': (
        '选出光芒数量完全相同的两枚星象徽章。',
        '逐一数清各选项的金色光芒数，找出完全一致的一对。',
        '这两枚星象徽章拥有相同的光芒数量。',
      ),
      'es': (
        'Toca los dos emblemas que tienen exactamente el mismo número de rayos.',
        'Cuenta los rayos de cada opción para hallar la pareja idéntica.',
        'Ambos emblemas comparten el mismo número de rayos.',
      ),
      'hi': (
        'समान किरणों की संख्या वाले दो चिह्न चुनें।',
        'प्रत्येक विकल्प की किरणें गिनें और मेल खाती जोड़ी चुनें।',
        'इन दोनों चिह्नों में किरणों की संख्या समान है।',
      ),
      'ar': (
        'اختر الرمزين اللذين يحملان العدد نفسه من الأشعة.',
        'عدّ الأشعة في كل خيار للعثور على الزوج المتطابق.',
        'يتساوى هذان الرمزان في عدد الأشعة.',
      ),
      'pt': (
        'Toque nos dois emblemas com exatamente o mesmo número de raios.',
        'Conte os raios de cada opção para encontrar o par idêntico.',
        'Ambos os emblemas têm o mesmo número de raios.',
      ),
      'fr': (
        'Sélectionnez les deux emblèmes comptant exactement le même nombre de rayons.',
        'Comptez les rayons de chaque carte pour trouver la paire identique.',
        'Ces deux emblèmes possèdent le même nombre de rayons.',
      ),
      'ja': (
        '光の筋の本数が同じ2枚の紋章を選んでください。',
        '4つの紋章それぞれの光線を数え、本数が一致する対を見つけましょう。',
        'この2枚は同じ本数の光線を持っています。',
      ),
      'ko': (
        '빛줄기 수가 같은 두 문양을 선택하세요.',
        '각 보기의 빛줄기 개수를 세어 같은 짝을 찾으세요.',
        '두 문양의 빛줄기 개수가 정확히 같습니다.',
      ),
      'de': (
        'Wähle die beiden Symbole mit exakt derselben Anzahl an Strahlen.',
        'Zähle die Strahlen jeder Karte, um das passende Paar zu finden.',
        'Beide Symbole besitzen dieselbe Strahlenzahl.',
      ),
      'it': (
        'Seleziona i due emblemi con esattamente lo stesso numero di raggi.',
        'Conta i raggi di ogni opzione per trovare la coppia identica.',
        'Entrambi gli emblemi hanno lo stesso numero di raggi.',
      ),
      'ru': (
        'Выберите два символа с одинаковым числом лучей.',
        'Посчитайте лучи на каждом варианте, чтобы найти пару.',
        'У обоих символов одинаковое количество лучей.',
      ),
      'tr': (
        'Tam olarak aynı sayıda ışına sahip iki simgeyi seç.',
        'Eşleşen çifti bulmak için her seçenekteki ışınları say.',
        'Bu iki simge aynı ışın sayısına sahiptir.',
      ),
      'vi': (
        'Chọn hai biểu tượng có số tia sáng hoàn toàn giống nhau.',
        'Đếm số tia sáng ở mỗi ô để tìm ra cặp trùng khớp.',
        'Cả hai biểu tượng này đều có cùng số tia sáng.',
      ),
    },
    'grp_gear': {
      'zh': (
        '追踪齿轮啮合与皮带传动，判断“?”齿轮的旋转方向。',
        '直接啮合与交叉皮带会反转方向，平行皮带则保持同向。',
        '顺着每段啮合与皮带传递方向，即可唯一确定目标齿轮的转向。',
      ),
      'es': (
        'Sigue los engranajes y correas para deducir hacia dónde gira el engranaje «?».',
        'Los dientes engranados y las correas cruzadas invierten el giro; las correas paralelas lo mantienen.',
        'Siguiendo cada unión desde el engranaje motor se obtiene este sentido de giro.',
      ),
      'hi': (
        'गियर और बेल्ट की शृंखला का अनुसरण करें और «?» गियर की घूमने की दिशा बताएँ।',
        'सीधे जुड़े गियर और क्रॉस बेल्ट दिशा उलटते हैं; समानांतर बेल्ट दिशा समान रखती है।',
        'हर जुड़ाव का क्रमशः पालन करने पर लक्ष्य गियर की यही दिशा मिलती है।',
      ),
      'ar': (
        'تتبّع التروس والسيور لتحديد اتجاه دوران الترس «؟».',
        'التعشيق المباشر والسير المتقاطع يعكسان الاتجاه، بينما السير المتوازي يحافظ عليه.',
        'بتتبع كل وصلة من الترس القائد يتحدد اتجاه الدوران بدقة.',
      ),
      'pt': (
        'Acompanhe as engrenagens e correias para deduzir para onde gira a engrenagem «?».',
        'Dentes engrenados e correias cruzadas invertem o sentido; correias paralelas mantêm-no.',
        'Seguindo cada ligação a partir da engrenagem motora chega-se a este sentido.',
      ),
      'fr': (
        'Suivez les engrenages et courroies pour déterminer le sens de rotation de « ? ».',
        'Un engrènement direct ou une courroie croisée inverse le sens ; une courroie droite le conserve.',
        'En suivant chaque liaison depuis la roue motrice, on obtient ce sens exact.',
      ),
      'ja': (
        '歯車のかみ合いとベルトをたどり、「？」の歯車の回転方向を推理してください。',
        '直接かみ合う歯車と交差ベルトは逆回転、平行ベルトは同じ向きに回ります。',
        '駆動歯車から順につながりをたどるとこの回転方向になります。',
      ),
      'ko': (
        '톱니바퀴의 맞물림과 벨트를 따라가 \'?\' 톱니의 회전 방향을 추리하세요.',
        '직접 맞물림과 교차 벨트는 방향을 반대로 바꾸고, 평행 벨트는 같은 방향을 유지합니다.',
        '구동 톱니부터 차례대로 추적하면 이 회전 방향이 됩니다.',
      ),
      'de': (
        'Verfolge Zahnräder und Riemen, um die Drehrichtung von „?“ zu bestimmen.',
        'Direkter Eingriff und gekreuzte Riemen kehren die Richtung um; offene Riemen halten sie bei.',
        'Von Zahnrad zu Zahnrad verfolgt ergibt sich eindeutig diese Drehrichtung.',
      ),
      'it': (
        'Segui gli ingranaggi e le cinghie per dedurre il senso di rotazione di «?».',
        'Ingranaggi a contatto e cinghie incrociate invertono il moto; cinghie parallele lo mantengono.',
        'Seguendo ogni collegamento dall\'ingranaggio motore si ottiene questo verso.',
      ),
      'ru': (
        'Проследите шестерни и ремни, чтобы определить направление вращения «?».',
        'Прямое зацепление и перекрестный ремень меняют направление; прямой ремень сохраняет его.',
        'Последовательный переход по всем связям точно задаёт это направление.',
      ),
      'tr': (
        'Dişlileri ve kayışları takip ederek «?» dişlisinin dönüş yönünü bul.',
        'Doğrudan temas ve çapraz kayış yönü tersine çevirir; düz kayış yönü korur.',
        'Tahrik dişlisinden başlayarak her bağlantıyı izlemek bu yönü verir.',
      ),
      'vi': (
        'Lần theo các bánh răng và dây curoa để suy ra chiều quay của bánh răng «?».',
        'Bánh răng ăn khớp trực tiếp và dây bắt chéo làm đảo chiều; dây song song giữ nguyên chiều.',
        'Lần theo từng khớp nối từ bánh dẫn động sẽ xác định chính xác chiều quay này.',
      ),
    },
    'scl_lever': {
      'zh': (
        '运用阿基米德杠杆定律（质量 × 力臂）使天平保持平衡。',
        '左右两端的“总重量 × 刻度距离”必须完全相等。',
        '填入该砝码后，左右力矩恰好达到完美平衡。',
      ),
      'es': (
        'Equilibra la palanca de Arquímedes usando la ley (peso × distancia al fulcro).',
        'El producto de peso por distancia debe ser idéntico en ambos brazos.',
        'Este contrapeso iguala exactamente el torque de ambos brazos.',
      ),
      'hi': (
        'आर्किमिडीज उत्तोलक नियम (भार × दूरी) से तराजू को संतुलित करें।',
        'दोनों भुजाओं पर कुल भार × दूरी का गुणनफल समान होना चाहिए।',
        'यह भार रखने से दोनों ओर का आघूर्ण पूर्णतः संतुलित हो जाता है।',
      ),
      'ar': (
        'وازن رافعة أرخميدس وفق قانون العزم (الوزن × المسافة عن نقطة الارتكاز).',
        'يجب أن يتساوى حاصل ضرب الوزن في المسافة على الذراعين.',
        'هذا الثقل يحقق توازناً دقيقاً بين الذراعين.',
      ),
      'pt': (
        'Equilibre a alavanca de Arquimedes usando a lei (peso × distância ao fulcro).',
        'O produto do peso pela distância deve ser igual nos dois braços.',
        'Este contrapeso iguala exatamente o torque dos dois lados.',
      ),
      'fr': (
        'Équilibrez le levier d\'Archimède selon la loi (poids × distance au pivot).',
        'Le produit poids × distance doit être rigoureusement égal de chaque côté.',
        'Ce contrepoids rétablit l\'équilibre exact des moments.',
      ),
      'ja': (
        'アルキメデスのてこの原理（重さ × 支点からの距離）で天秤を釣り合わせてください。',
        '左右それぞれの「重さの合計 × 目盛り距離」が等しくなるように計算しましょう。',
        'この分銅を載せると左右のモーメントが完全に釣り合います。',
      ),
      'ko': (
        '아르키메데스 지렛대 원리(무게 × 거리)로 저울의 균형을 맞추세요.',
        '양쪽 팔의 \'총 무게 × 눈금 거리\'가 서로 같아야 합니다.',
        '이 추를 올리면 양쪽 회전력이 정확히 균형을 이룹니다.',
      ),
      'de': (
        'Bringe den Hebel des Archimedes ins Gleichgewicht (Gewicht × Hebelarm).',
        'Das Produkt aus Gewicht und Abstand muss auf beiden Seiten gleich sein.',
        'Dieses Gewicht stellt das exakte Drehmoment-Gleichgewicht her.',
      ),
      'it': (
        'Bilancia la leva di Archimede secondo la legge (peso × distanza dal fulcro).',
        'Il prodotto tra peso e distanza deve coincidere sui due bracci.',
        'Questo peso ristabilisce l\'equilibrio perfetto dei momenti.',
      ),
      'ru': (
        'Уравновесьте рычаг Архимеда по закону (масса × плечо).',
        'Произведение массы на расстояние должно быть одинаковым с обеих сторон.',
        'Этот груз точно уравнивает моменты сил на обоих плечах.',
      ),
      'tr': (
        'Arşimet kaldıraç yasasıyla (ağırlık × kol mesafesi) teraziyi dengele.',
        'İki koldaki toplam ağırlık × mesafe çarpımı eşit olmalıdır.',
        'Bu ağırlık her iki koldaki momenti tam olarak dengeler.',
      ),
      'vi': (
        'Cân bằng đòn bẩy Archimedes theo định luật (khối lượng × cánh tay đòn).',
        'Tích của tổng khối lượng và khoảng cách ở hai bên phải bằng nhau.',
        'Quả cân này giúp mô-men hai bên đạt trạng thái cân bằng tuyệt đối.',
      ),
    },
    'rhy_seq': {
      'zh': (
        '读取乐谱、音轮或管风琴节拍中的韵律，补全缺失的节拍。',
        '观察节拍强弱的对称或交替循环规律。',
        '此节拍恰好恢复整段韵律的和谐。',
      ),
      'es': (
        'Deduce la cadencia visual del ritmo y elige el pulso que falta.',
        'Observa si los pulsos alternan o se reflejan simétricamente.',
        'Este pulso restaura la simetría rítmica exacta.',
      ),
      'hi': (
        'ताल के दृश्य पैटर्न को पहचानें और लुप्त बीट चुनें।',
        'देखें कि ताल की ऊँचाई बारी-बारी से बदलती है या सममित है।',
        'यह ताल लय की सटीक समरूपता पूरी करती है।',
      ),
      'ar': (
        'تأمّل الإيقاع البصري للنبضات واختر النبضة المفقودة.',
        'راقب ما إذا كانت النبضات تتناوب أم تنعكس بتناظر حول المحور.',
        'هذه النبضة تعيد التناغم الإيقاعي الكامل.',
      ),
      'pt': (
        'Deduza a cadência visual do ritmo e escolha a batida em falta.',
        'Observe se os tempos alternam ou se espelham simetricamente.',
        'Esta batida restaura a simetria rítmica exata.',
      ),
      'fr': (
        'Déduisez la cadence visuelle du rythme et choisissez le temps manquant.',
        'Observez si les temps alternent ou se reflètent symétriquement.',
        'Ce temps rétablit exactement l\'harmonie rythmique.',
      ),
      'ja': (
        '音符や星盤リズムに隠れた拍の規則を読み解き、欠けた拍を選んでください。',
        '拍の並びが左右対称か交互に繰り返しているかに注目しましょう。',
        'この拍を入れることでリズムの調和が完成します。',
      ),
      'ko': (
        '시각적 리듬의 박자 규칙을 파악해 빈칸의 박자를 고르세요.',
        '박자가 좌우 대칭인지 번갈아 반복되는지 살펴보세요.',
        '이 박자가 리듬의 완벽한 균형을 완성합니다.',
      ),
      'de': (
        'Erkenne die visuelle Rhythmusregel und wähle den fehlenden Takt.',
        'Prüfe, ob die Schläge wechseln oder symmetrisch gespiegelt sind.',
        'Dieser Schlag stellt die exakte rhythmische Symmetrie wieder her.',
      ),
      'it': (
        'Deduci la cadenza visiva del ritmo e scegli la battuta mancante.',
        'Osserva se le battute si alternano o si riflettono simmetricamente.',
        'Questa battuta ristabilisce l\'esatta armonia ritmica.',
      ),
      'ru': (
        'Проследите зрительный ритм и выберите недостающую долю.',
        'Посмотрите, чередуются ли удары или отражаются симметрично.',
        'Эта доля восстанавливает точную ритмическую гармонию.',
      ),
      'tr': (
        'Görsel ritim düzenini çöz ve eksik vuruşu seç.',
        'Vuruşların dönüşümlü mü yoksa eksene göre simetrik mi olduğunu incele.',
        'Bu vuruş ritmik simetriyi tam olarak tamamlar.',
      ),
      'vi': (
        'Suy ra quy luật tiết tấu trực quan và chọn nhịp còn thiếu.',
        'Quan sát xem các nhịp đang xen kẽ hay đối xứng gương qua trục.',
        'Nhịp này khôi phục trọn vẹn sự hài hòa của tiết tấu.',
      ),
    },
  };
}
