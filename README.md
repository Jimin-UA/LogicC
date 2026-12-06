================================================================================

+------------------------------------------------------------------------------+

|  LOGICC SYSTEM SPECIFICATION & REFERENCE MANUAL  //  REV 1.0 [NATIVE JIT]     |

|  TERMINAL LINK: 2400 BAUD  |  HOST: SBCL (ARM64/X86_64)  |  MEM: 16384 KB    |

+------------------------------------------------------------------------------+

================================================================================



  [ LANGUAGE INDEX / МОВНИЙ ІНДЕКС / МОЎНЫ ІНДЭКС ]

  ----------------------------------------------------------------------------

  :: SECTION I   ..................................................... ENGLISH

  :: SECTION II  .................................................. УКРАЇНСЬКА

  :: SECTION III .................................... БЕЛАРУСКАЯ (ТАРАШКЕВІЦА)

  ----------------------------------------------------------------------------





================================================================================

+------------------------------------------------------------------------------+

|  SECTION I : ENGLISH                                                         |

+------------------------------------------------------------------------------+

================================================================================



[ 1. OVERVIEW AND PHILOSOPHY ]

--------------------------------------------------------------------------------

LogicC is a low-level, command-oriented programming language implemented in

Steel Bank Common Lisp (SBCL). It combines a clean, line-based CLI syntax with

direct, transparent control over a flat memory space and native machine-code

execution.



Execution Engine:

By default, LogicC compiles parsed instructions directly into native CPU

machine code in memory via SBCL's built-in compiler (JIT mode), isolating

numeric variables into hardware registers (`fixnum`) and lowering control flow

into direct jump tables (`tagbody`/`go`). A step-by-step bytecode/AST

interpreter remains available via the `--interp` flag for debugging.



CLI Usage:

  logic <filename.lc> [--interp]





[ 2. SYNTAX, PUNCTUATION, AND INDENTATION ]

--------------------------------------------------------------------------------

Instruction Formula:

  [variable =] <action> [target/operand] [-attribute[:value] ...] <.|,>



Mandatory Line Termination:

  . (Period)  - Terminates atomic commands, variable assignments, and

                conditional `check` headers.

  : (Colon)   - Opens labels (`name:`), entry points (`entry:`), subroutine

                headers (`fn Name:`), and `else:` branches.

  //          - Single-line comment; everything after `//` is ignored.



Indentation Rules:

  Indentation defines block scope for `check` and `else:` structures as well as

  subroutine bodies (`fn`). One Tab character equals 4 spaces.





[ 3. MEMORY ARCHITECTURE & DATA MODEL ]

--------------------------------------------------------------------------------

- Address Space : Contiguous 16,777,216-byte (16 MB) linear RAM array.

- Reserved Zone : Addresses 0..1023 are reserved for low-level system use.

- Dynamic Heap  : Bump-pointer allocator starts at address 1024 (`heap-ptr`).

- Endianness    : All multi-byte integers read from or written to RAM use

                  32-bit (4-byte) little-endian byte ordering.

- Arithmetic    : Signed/unsigned integer arithmetic only (no floats).

                  Division (`/`) or modulo (`%`) by zero safely returns 0.





[ 4. COMMAND AND ATTRIBUTE REFERENCE ]

--------------------------------------------------------------------------------

entry:

  Defines the main execution entry point of the program.



exit [-code:N].

  Halts program execution and returns status code N (default: 0).

  Example: exit -code:0.



out <target> [-raw] [-spec] [-target:stream] [-mode:M].

  Prints a string literal or variable value to standard output.

  -raw    : Suppresses trailing newline.

  -spec   : Parses escape sequences (\n, \r, \t, \e for ANSI ESC 0x1B).

  -target : Output stream identifier (e.g., console).

  Example : out "\e[2J\e[H" -spec -raw.



read / var = read -source:<src> [-offset:N] [-bytes:N] [-else_error:lbl].

  Reads input from console, loads a binary file into RAM, or reads a 32-bit

  little-endian integer from a RAM address.

  -source     : `console`, `"file.bin"`, or base RAM address/variable.

  -offset     : Byte displacement added to the base RAM address.

  -else_error : Target label to jump to if a file cannot be opened.

  Examples:

    choice = read -source:console.

    val = read -source:buf -offset:4.

    read buf -source:"data.bin" -else_error:io_fail.



alloc / ptr = alloc -size:N [-heap] [-else_error:lbl].

  Reserves N bytes on the dynamic heap and returns the starting address.

  -size       : Allocation size in bytes.

  -else_error : Fallback label if allocation exceeds the 16 MB RAM ceiling.

  Example     : ptr = alloc -size:1024 -heap -else_error:mem_err.



free <ptr> [-heap].

  Syntactic marker for releasing heap handles (bump allocator no-op).

  Example: free ptr -heap.



fill <addr> -value:B -bytes:N.

  Fills N consecutive bytes starting at `addr` with byte value B (supports hex).

  Example: fill ptr -value:0x00 -bytes:1024.



write <val> -target:<addr> [-offset:N] [-type:T] [-else_error:lbl].

  Writes a 32-bit integer into RAM in little-endian order at `addr + offset`.

  -else_error : Fallback label if address is outside 0..16,777,215.

  Example     : write 42 -target:ptr -offset:4 -type:i32.



wait -ms:N.

  Suspends execution for N milliseconds.

  Example: wait -ms:16.



jump <label>.

  Unconditional jump to `label:`.

  Example: jump main_loop.



check <cond> [-jump:label]. / else:

  Evaluates binary predicates (`==`, `!=`, `>`, `<`, `>=`, `<=`) or truthiness

  (`> 0`). Note: `check` always ends with a period (`.`), while `else:` ends

  with a colon (`:`).

  Examples:

    check hp <= 0 -jump:won.



    check A == 10.

        out "A is 10".

    else:

        out "A is not 10".



fn <Name> [-in:param ...] [-out:param] [-macro]: / call / return.

  Defines and invokes subroutines. Input parameters are bound via `-in`.

  Examples:

    fn PrintVal -in:x:

        out x.

        return.



    entry:

        call PrintVal -in:100.

        exit -code:0.



repeat <FnName> [-count:N] [-while:<cond>].

  Repeatedly invokes `FnName` either N times or while `<cond>` holds true.

  Examples:

    repeat Step -count:10.

    repeat Step -while:x < 5.



include "<file.lc>"

  Textually embeds an external `.lc` source file during pre-processing.





[ 5. OPERATOR PRECEDENCE ]

--------------------------------------------------------------------------------

  Level 1 (Highest) : *  /  %

  Level 2           : +  -

  Level 3           : <<  >>

  Level 4 (Lowest)  : &  ^  |





[ 6. PRACTICAL EXAMPLE ]

--------------------------------------------------------------------------------

fn DisplayResult -in:res:

    out "Read value: " -raw.

    out res.

    return.



entry:

    MemBlock = alloc -size:1024 -heap -else_error:label_mem_err.

    fill MemBlock -value:0x00 -bytes:1024.

    write 42 -target:MemBlock -offset:0 -type:i32.

    write 100 -target:MemBlock -offset:4 -type:i32.

    Val = read -source:MemBlock -offset:4.

    call DisplayResult -in:Val.

    free MemBlock -heap.

    exit -code:0.



label_mem_err:

    out "Memory allocation error!".

    exit -code:1.





================================================================================

+------------------------------------------------------------------------------+

|  SECTION II : УКРАЇНСЬКА                                                     |

+------------------------------------------------------------------------------+

================================================================================



[ 1. ОГЛЯД ТА ФІЛОСОФІЯ ]

--------------------------------------------------------------------------------

LogicC — низькорівнева командно-орієнтована мова програмування, реалізована на

Steel Bank Common Lisp (SBCL). Вона поєднує лаконічний синтаксис у стилі CLI-

команд із прямим контролем над лінійною пам'яттю та нативною швидкістю роботи.



Рушій виконання:

За замовчуванням LogicC компілює інструкції безпосередньо в машинний код CPU у

пам'яті через вбудований компілятор SBCL (JIT-режим): числові змінні розміщуються

в апаратних регістрах (`fixnum`), а переходи — у прямих таблицях `tagbody`/`go`.

Для покрокового налагодження доступний інтерпретатор через прапорець `--interp`.



Запуск із терміналу:

  logic <файл.lc> [--interp]





[ 2. СИНТАКСИС, ПУНКТУАЦІЯ ТА ВІДСТУПИ ]

--------------------------------------------------------------------------------

Формула інструкції:

  [змінна =] <дія> [ціль/операнд] [-атрибут[:значення] ...] <.|,>



Обов'язкові розділові знаки в кінці рядка:

  . (Крапка)    - Завершує атомарні команди, присвоєння змінних та заголовок

                  умови `check`.

  : (Двокрапка) - Відкриває мітки (`label:`), точку входу (`entry:`),

                  оголошення функцій (`fn Name:`) та гілку `else:`.

  //            - Однорядковий коментар; усе після `//` ігнорується парсером.



Правила відступів:

  Відступи визначають область видимості блоків `check` / `else:` та тіла функцій

  `fn`. Один символ табуляції (`Tab`) дорівнює 4 пробілам.





[ 3. АРХІТЕКТУРА ПАМ'ЯТІ ТА ОБЧИСЛЕННЯ ]

--------------------------------------------------------------------------------

- Адресний простір : Суцільний масив RAM розміром 16 777 216 байтів (16 МБ).

- Зарезервовано    : Адреси 0..1023 зарезервовані для системних потреб.

- Динамічна купа   : Лінійний вказівник купи (`heap-ptr`) стартує з адреси 1024.

- Порядок байтів   : Усі багатобайтові цілі числа записуються та читаються у

                     32-бітному форматі little-endian (4 байти).

- Арифметика       : Лише цілочисельна (числа з плаваючою комою відсутні).

                     Ділення (`/`) або остача (`%`) на нуль повертають 0.





[ 4. ДОВІДНИК КОМАНД ТА АТРИБУТІВ ]

--------------------------------------------------------------------------------

entry:

  Визначає головну точку входу програми.



exit [-code:N].

  Зупиняє виконання та повертає код завершення N (за замовчуванням 0).

  Приклад: exit -code:0.



out <ціль> [-raw] [-spec] [-target:потік] [-mode:M].

  Виводить рядковий літерал або значення змінної у потік виводу.

  -raw    : Прибирає автоматичний перехід на новий рядок.

  -spec   : Вмикає обробку escape-послідовностей (\n, \r, \t, \e для ANSI ESC).

  -target : Потік виводу (наприклад, console).

  Приклад : out "\e[2J\e[H" -spec -raw.



read / var = read -source:<джерело> [-offset:N] [-bytes:N] [-else_error:мітка].

  Зчитує дані з консолі, завантажує бінарний файл у RAM або читає 32-бітне

  ціле число з вказаної адреси пам'яті.

  -source     : `console`, `"файл.bin"` або базова адреса/змінна в RAM.

  -offset     : Зміщення в байтах відносно базової адреси.

  -else_error : Мітка переходу у разі помилки відкриття файлу.

  Приклади:

    choice = read -source:console.

    val = read -source:buf -offset:4.

    read buf -source:"data.bin" -else_error:io_fail.



alloc / ptr = alloc -size:N [-heap] [-else_error:мітка].

  Резервує N байтів на купі та повертає початкову адресу блоку.

  -size       : Розмір виділення в байтах.

  -else_error : Мітка переходу при перевищенні ліміту 16 МБ RAM.

  Приклад     : ptr = alloc -size:1024 -heap -else_error:mem_err.



free <ptr> [-heap].

  Синтаксичний маркер звільнення пам'яті (заглушка для лінійного алокатора).

  Приклад: free ptr -heap.



fill <адреса> -value:B -bytes:N.

  Заповнює N байтів пам'яті починаючи з `адреса` байтом B (підтримує hex).

  Приклад: fill ptr -value:0x00 -bytes:1024.



write <значення> -target:<адреса> [-offset:N] [-type:T] [-else_error:мітка].

  Записує 32-бітне ціле число в RAM у форматі little-endian за адресою

  `адреса + offset`.

  -else_error : Мітка переходу при виході за межі 0..16 777 215.

  Приклад     : write 42 -target:ptr -offset:4 -type:i32.



wait -ms:N.

  Призупиняє виконання програми на N мілісекунд.

  Приклад: wait -ms:16.



jump <мітка>.

  Безумовний перехід на вказану мітку `мітка:`.

  Приклад: jump main_loop.



check <умова> [-jump:мітка]. / else:

  Перевіряє бінарні умови (`==`, `!=`, `>`, `<`, `>=`, `<=`) або істинність

  (`> 0`). Важливо: `check` завжди закінчується крапкою (`.`), а `else:` —

  двокрапкою (`:`).

  Приклади:

    check hp <= 0 -jump:won.



    check A == 10.

        out "A дорівнює 10".

    else:

        out "A не дорівнює 10".



fn <Ім'я> [-in:парам ...] [-out:парам] [-macro]: / call / return.

  Оголошує та викликає підпрограми. Аргументи передаються через `-in`.

  Приклади:

    fn PrintVal -in:x:

        out x.

        return.



    entry:

        call PrintVal -in:100.

        exit -code:0.



repeat <Ім'яФункції> [-count:N] [-while:<умова>].

  Циклічно викликає підпрограму N разів або доки виконується `<умова>`.

  Приклади:

    repeat Step -count:10.

    repeat Step -while:x < 5.



include "<файл.lc>"

  Текстово вставляє зовнішній `.lc`-файл на етапі препроцесингу.





[ 5. ПРІОРИТЕТ ОПЕРАТОРІВ ]

--------------------------------------------------------------------------------

  Рівень 1 (Найвищий)  : *  /  %

  Рівень 2             : +  -

  Рівень 3             : <<  >>

  Рівень 4 (Найнижчий) : &  ^  |





================================================================================

+------------------------------------------------------------------------------+

|  SECTION III : БЕЛАРУСКАЯ (ТАРАШКЕВІЦА)                                      |

+------------------------------------------------------------------------------+

================================================================================



[ 1. АГЛЯД І ФІЛЯЗОФІЯ ]

--------------------------------------------------------------------------------

LogicC — нізкаўзроўневая камандна-арыентаваная мова праграмаваньня, рэалізаваная

на Steel Bank Common Lisp (SBCL). Яна спалучае ляканічны сынтаксыс у стылі CLI-

камандаў з простым кантролем над лінейнай памяцьцю і натыўнай хуткасьцю працы.



Рухавік выкананьня:

Па змоўчваньні LogicC кампілюе інструкцыі непасрэдна ў машынны код CPU у памяці

праз убудаваны кампілятар SBCL (JIT-рэжым): лікавыя зьменныя разьмяшчаюцца ў

апаратных рэгістрах (`fixnum`), а пераходы — у простых табліцах `tagbody`/`go`.

Для пакрокавага адладжваньня дасяжны інтэрпрэтатар праз сьцяг `--interp`.



Запуск з тэрміналу:

  logic <файл.lc> [--interp]





[ 2. СЫНТАКСЫС, ПУНКТУАЦЫЯ І ВОДСТУПЫ ]

--------------------------------------------------------------------------------

Формула інструкцыі:

  [зьменная =] <дзеяньне> [мэта/апэранд] [-атрыбут[:значэньне] ...] <.|,>



Абавязковыя знакі прыпынку ў канцы радку:

  . (Кропка)    - Завяршае атамарныя каманды, прысваеньні зьменных і загаловак

                  умовы `check`.

  : (Двукроп'е) - Адкрывае меткі (`label:`), пункт уваходу (`entry:`),

                  абвяшчэньне функцыяў (`fn Name:`) і галіну `else:`.

  //            - Аднарадковы камэнтар; усё пасьля `//` ігнаруецца парсэрам.



Правілы водступаў:

  Водступы вызначаюць абсяг бачнасьці блёкаў `check` / `else:` і цела функцыяў

  `fn`. Адзін сымбаль табуляцыі (`Tab`) роўны 4 прагалам.





[ 3. АРХІТЭКТУРА ПАМЯЦІ І АБЛІЧЭНЬНІ ]

--------------------------------------------------------------------------------

- Адрасная прастора : Суцэльны масіў RAM памерам 16 777 216 байтаў (16 МБ).

- Зарэзэрвавана     : Адрасы 0..1023 зарэзэрваваныя для сыстэмных патрэбаў.

- Дынамічная куча   : Лінейны паказьнік кучы (`heap-ptr`) стартуе з адрасу 1024.

- Парадак байтаў    : Усе шматбайтавыя цэлыя лікі запісваюцца і чытаюцца ў

                      32-бітным фармаце little-endian (4 байты).

- Арытмэтыка        : Толькі цэлалікавая (лікі з плаваючай коскай адсутнічаюць).

                      Дзяленьне (`/`) або астача (`%`) на нуль вяртаюць 0.





[ 4. ДАВЕДНІК КАМАНДАЎ І АТРЫБУТАЎ ]

--------------------------------------------------------------------------------

entry:

  Вызначае галоўны пункт уваходу праграмы.



exit [-code:N].

  Спыняе выкананьне і вяртае код завяршэньня N (па змоўчваньні 0).

  Прыклад: exit -code:0.



out <мэта> [-raw] [-spec] [-target:паток] [-mode:M].

  Выводзіць радковы літарал або значэньне зьменнай у паток вываду.

  -raw    : Прыбірае аўтаматычны пераход на новы радок.

  -spec   : Уключае апрацоўку escape-пасьлядоўнасьцяў (\n, \r, \t, \e для ANSI).

  -target : Паток вываду (напрыклад, console).

  Прыклад : out "\e[2J\e[H" -spec -raw.



read / var = read -source:<крыніца> [-offset:N] [-bytes:N] [-else_error:метка].

  Счытвае зьвесткі з кансолі, загружае бінарны файл у RAM або чытае 32-бітны

  цэлы лік з пазначанага адрасу памяці.

  -source     : `console`, `"файл.bin"` або базавы адрас/зьменная ў RAM.

  -offset     : Зрух у байтах адносна базавага адрасу.

  -else_error : Метка пераходу ў выпадку памылкі адкрыцьця файлу.

  Прыклады:

    choice = read -source:console.

    val = read -source:buf -offset:4.

    read buf -source:"data.bin" -else_error:io_fail.



alloc / ptr = alloc -size:N [-heap] [-else_error:метка].

  Рэзэрвуе N байтаў на кучы і вяртае пачатковы адрас блёку.

  -size       : Памер выдзяленьня ў байтах.

  -else_error : Метка пераходу пры перавышэньні ліміту 16 МБ RAM.

  Прыклад     : ptr = alloc -size:1024 -heap -else_error:mem_err.



free <ptr> [-heap].

  Сынтаксычны маркер вызваленьня памяці (заглушка для лінейнага алякатара).

  Прыклад: free ptr -heap.



fill <адрас> -value:B -bytes:N.

  Запаўняе N байтаў памяці пачынаючы з `адрас` байтам B (падтрымлівае hex).

  Прыклад: fill ptr -value:0x00 -bytes:1024.



write <значэньне> -target:<адрас> [-offset:N] [-type:T] [-else_error:метка].

  Запісвае 32-бітны цэлы лік у RAM у фармаце little-endian па адрасе

  `адрас + offset`.

  -else_error : Метка пераходу пры выхадзе за межы 0..16 777 215.

  Прыклад     : write 42 -target:ptr -offset:4 -type:i32.



wait -ms:N.

  Прыпыняе выкананьне праграмы на N мілісэкундаў.

  Прыклад: wait -ms:16.



jump <метка>.

  Безумоўны пераход на пазначаную метку `метка:`.

  Прыклад: jump main_loop.



check <умова> [-jump:метка]. / else:

  Правярае бінарныя ўмовы (`==`, `!=`, `>`, `<`, `>=`, `<=`) або праўдзівасьць

  (`> 0`). Важна: `check` заўсёды заканчваецца кропкай (`.`), а `else:` —

  двукроп'ем (`:`).

  Прыклады:

    check hp <= 0 -jump:won.



    check A == 10.

        out "A роўна 10".

    else:

        out "A ня роўна 10".



fn <Імя> [-in:парам ...] [-out:парам] [-macro]: / call / return.

  Абвяшчае і выклікае падпраграмы. Аргумэнты перадаюцца праз `-in`.

  Прыклады:

    fn PrintVal -in:x:

        out x.

        return.



    entry:

        call PrintVal -in:100.

        exit -code:0.



repeat <ІмяФункцыі> [-count:N] [-while:<умова>].

  Цыклічна выклікае падпраграму N разоў або пакуль выконваецца `<умова>`.

  Прыклады:

    repeat Step -count:10.

    repeat Step -while:x < 5.



include "<файл.lc>"

  Тэкстава ўстаўляе вонкавы `.lc`-файл на этапе прэпрацэсінгу.





[ 5. ПРЫЯРЫТЭТ АПЭРАТАРАЎ ]

--------------------------------------------------------------------------------

  Узровень 1 (Найвышэйшы) : *  /  %

  Узровень 2              : +  -

  Узровень 3              : <<  >>

  Узровень 4 (Найніжчы)   : &  ^  |





================================================================================

+------------------------------------------------------------------------------+

|  EOF // PERSONAL EXPERIMENTAL PROJECT (SBCL / LANGUAGE DESIGN)               |

|  STATUS: NO CARRIER  |  CONTRIBUTIONS & FEATURE REQUESTS: CLOSED             |

+------------------------------------------------------------------------------+

================================================================================