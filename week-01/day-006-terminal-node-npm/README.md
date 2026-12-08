# Блок 1 · Тема 6: Термінал, Node.js і npm

## Крок 1
```
mac@Macs-MacBook-Pro polonyna % node -v
v20.19.2
```
Тут ми питаємо яка версія node у мене встанволена, в результаті ми знаємо що у мене встанволена версія 20.19.2.
```
mac@Macs-MacBook-Pro polonyna % npm -v
10.8.2
```
Тут ми питаємо яка версія менеджера пакетів встановлена у мене - це версія 10.8.2
```
mac@Macs-MacBook-Pro polonyna % echo $SHELL
/bin/zsh
```
Тут ми отримуємо шлях до мого SHELL - це шлях за замовчуванням на mac os
```
mac@Macs-MacBook-Pro polonyna % which node
/Users/mac/.nvm/versions/node/v20.19.2/bin/node
```
Команда which вказує нам який саме файл буде запущено, коли команда виконається. Вона показує нам шлях до файлу.
```
mac@Macs-MacBook-Pro polonyna % which npm 
/Users/mac/.nvm/versions/node/v20.19.2/bin/npm
```
Отримуємо схожий резуьлтат, файл знаходиться за тим самим шляхом /Users/mac/.nvm/versions/node/v20.19.2/bin/ що i node і це логічно, бо кли ми встановлюємо node то у нас автоматично встановлюється і npm.
```
mac@Macs-MacBook-Pro polonyna % which http-server
http-server not found
```
Ми отримуємо помилку not found і це правильно, тому що я ще не встановлював цього пакету і він у мене відсутній
```
mac@Macs-MacBook-Pro polonyna % which prettier
prettier not found
```
Тут отримуємо ту саму помилку, бо prettier у нас не встанволений ні локально в каталозі ні глобально

## Крок 2
package.json:
 1. `format": "prettier --write site/**/*.css` - тут у нас prettier виконається не для всіх файлів css, а лише для файлу main.css і пропустить tour.css. 
    Це відбувається через те, що  ** в npm скрипті і в zsh обробляється по різному, в zsh - це означало б будь яка глибина вкладеності, а в npm це вказуєь на точну глибину і в нашому випадку це site/css/main.css.
 2. `"check": "prettier --check site/ ; echo Перевірку завершено"` - тут prettier перевірє чи залишились у нас не відформатовані файли, але echo перкриває відповідь своїм кодом 0. В результаті в теріманлі розробник ще може побачити список файлів,які залищились не відформатованимми,
    а для CI яка дивиться на код завершення команди це буде 0 і буде успіх, який при поточному налаштуванні скриптів є хибним бо скрипт format форматує не всі скрипти, а пропускає деякі. Як це виправити, замість ; можна потставити && і тоді коли перша команда дасть код 1, що є помилкою то до виконання другої команди скрипт не дійде, або взагалі прибрати echo бо prettier сам повідомляє результат команди.
 3. Скрипт використовує http-server, але він не оголошений в залежностях.
 4. prettier має бути в devDep бо йому не потрібно виконуватисьв  прод, це зайвий розмір бандлу.
 5. prettier в залежностях має * - що означає будь яка версія, навіть мажорна, а мажорні версії це сильні зміни функціоналу, що може зламати щось неочіувано.
 6. `"build": "mkdir dist && cp -r site/ dist/"` - тут буде по різному працювати на mac та linux. Слеш в кінці site по різному сприймається. В Mac це означає скопіюй вміст папки, а в linux скопіюй папку. З цим можуть виникунти проблеми на етапі деплою. тому пілся site/. - треба ставити крапку.
 7. prettier обходить не всі файли, а лише деякі css.
.nvmrc:
 1. Версі ноди вкзаана 18, а в package.json вона вказана як "node": ">=22". Це поки не спричинить помикли, але буде кидатись warning. Тому в цьому файлі краще вказати версію ноди 22 і додати в package.json engine-strict=true;
.npmrc:
 1. `//npm.polonyna.example/:_authToken=npm_FAKE-TOKEN-FOR-LESSON-0000` - токен записаний у файлі відкритим текстом і ми пушнемо його в наш репозиторій. Потрібно виправити це і брати токен зі змінних оточення.
.gitignore:
 1. package-lock.json - цей файл обовязково має пушитись в github бо саме він гарантує всім однакові версії залежностей. npm ci без лок файлу взагалі завершується помилкою.
 2. Варто сюди додати dist каталог який у нас генерується білдом, бо він буде лище засмічувати код і породжувати конфлікти.
SETUP.md:
 1. Описує встановлення лише http-server, prettier пропущений. Окрім того встановлюється глобальна залежність яка не фіксується ніде, і при кожній устіноці буде отримана найактуальніша версія, що може потягнути за собою проблеми.
 2. sudo не потрібен бо потім при звичайному виклику npm install отримаємо помилку доступу бо в npm кеші будуть збережені налаштування для root.
 3. lock файл краще не видаляти, бо коли ми видалимо його, то при настпуному install у нас будуть збиратись всі найновіші версії, що може спричинити проблеми.
 4. Невідповідність версій в nvmrc, package.json та файлі setup. Потрібно вибрати одну версію (я писав про це вище).
scripts/ci.sh:
 1. Тут пропускаються помилки і код буде виводити лише останній echo і це буде 0, тому сі завжди буде успішним, навіть коли якийсь скрипт впав з помилкою. Щоб виправити потрібно додатина початку set -e або обєднати всі команди за допомогою &&.
 2. На ci не має викликатись npm install, а тільки npm ci, він відтворює залежності повністю з lock файлу і перед тим видлаляє node_modules. npm install же може тихо оновити залежності, які будуть вже іншими від тих, які ти тестував локально і деплой може не виконатись чи клієнти бачитимуть помилки.

## Крок 3
### npm install
Вивід:
```
mac@Macs-MacBook-Pro polonyna % npm install; echo "код: $?"
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'polonyna-landing@1.0.0',
npm warn EBADENGINE   required: { node: '>=22' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'echo@0.1.9',
npm warn EBADENGINE   required: { node: '0.2.6' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }

up to date, audited 4 packages in 695ms

1 package is looking for funding
  run `npm fund` for details

found 0 vulnerabilities
код: 0
```
Код: 0
### npm start
Вивід:
```
mac@Macs-MacBook-Pro polonyna % npm start;echo "код: $?"

> polonyna-landing@1.0.0 start
> http-server site -p 8080

sh: http-server: command not found
код: 127

```
Код: 127
### npm run check
Вивід:
```
mac@Macs-MacBook-Pro polonyna % npm run check;echo "код: $?"


> polonyna-landing@1.0.0 check
> prettier --check site ; echo Перевірку завершено

Checking formatting...
[warn] site/css/main.css
[warn] site/css/pages/tour.css
[warn] site/index.html
[warn] Code style issues found in 3 files. Run Prettier with --write to fix.
Перевірку завершено
код: 0

```
Код: 0
### npm run format
Вивід:
```
mac@Macs-MacBook-Pro polonyna % npm run format; echo "код: $?"

> polonyna-landing@1.0.0 format
> prettier --write site/**/*.css

site/css/main.css 27ms
код: 0

```
Код: 0
### cat site/css/pages/tour.css
Вивід:
```
mac@Macs-MacBook-Pro polonyna % cat site/css/pages/tour.css;echo "код: $?"

.tour{color:#555;font-size:18px}код: 0

```
Код: 0  
### npm run build
Вивід:
```
mac@Macs-MacBook-Pro polonyna % npm run build; echo "код: $?"


> polonyna-landing@1.0.0 prebuild
> rm -rf dist


> polonyna-landing@1.0.0 build
> mkdir dist && cp -r site dist/

код: 0
```
Код: 0
### sh scripts/ci.sh
Вивід:
```
mac@Macs-MacBook-Pro polonyna % sh scripts/ci.sh;  echo "код: $?"

== 1. Залежності ==
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'polonyna-landing@1.0.0',
npm warn EBADENGINE   required: { node: '>=22' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'echo@0.1.9',
npm warn EBADENGINE   required: { node: '0.2.6' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }

up to date, audited 4 packages in 657ms

1 package is looking for funding
  run `npm fund` for details

found 0 vulnerabilities
== 2. Перевірка форматування ==

> polonyna-landing@1.0.0 check
> prettier --check site ; echo Перевірку завершено

Checking formatting...
[warn] site/css/pages/tour.css
[warn] site/index.html
[warn] Code style issues found in 2 files. Run Prettier with --write to fix.
Перевірку завершено
== 3. Збірка ==

> polonyna-landing@1.0.0 prebuild
> rm -rf dist


> polonyna-landing@1.0.0 build
> mkdir dist && cp -r site dist/

== 4. Деплой ==
Вміст dist/ завантажено на хостинг (імітація)
код: 0


```
Код: 0

## Крок 4. Таблиця рев'ю
| № | Файл і рядок               | Що відбувається                                                                                                                                                | Доказ                                                                                                         | Хто й коли постраждає                                           | Як виправити                                                                                                                       |
|---|----------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------|
 | 1 | .npmrc другий рядок        | Токен вставляється напрямку і пушиться в репозиторій                                                                                                           | В github видно цей файл з токеном                                                                             | Бізнес, бо через витік токена зможуть провести атаку на продукт | Передавати токен через змінні оточення і вик його не напряму, а вик змінну оточення яка містить його                               |
| 2 | .gitignore:другий рядок    | Файл package-lock.json не індексується і не відправляється в репозиторій                                                                                       | В github цей файл відсутній                                                                                   | CI - при виконанні npm ci буде помилка                          | Потрібно прибрати файл з gitignore, проіндексувати його і відправити в репозиторій                                                 |
| 3 | package.json десятий рядок | Mac та linux по різному сприймають / в кінці site і на Linux сайт може розгогрнутись не в тій директорії і кидати 404 помилку                                  | ![img.png](img.png)                                                                                           | Постраждають клієнти одразу після деплою                        | завжди викорситовувати site/.                                                                                                      |
| 4 | scripts/ci.sh              | Тут пропускаються помилки і код буде виводити лише останній echo і це буде 0, тому сі завжди буде успішним                                                     | Вивід запуску цього скрипта, крок для  prettier, там має бути помилка, але скрипти продовжують своє виконання | CI та розробникик                                               | додати на початку скрипта set -e або обєднати всі команди за допомогою &&                                                          |
| 5 | scripts/ci.sh третій рядок | npm install же може тихо оновити залежності, які будуть вже іншими від тих, які ти тестував локально і деплой може не виконатись чи клієнти бачитимуть помилки | -                                                                                                             | СI та клієнти                                                   | замість npm install використовувати npm ci                                                                                         |
| 6 | package.json сьоми рядок   | тут у нас prettier виконається не для всіх файлів css, а лише для файлу main.css і пропустить tour.css                                                         | вивід команди cat site/css/pages/tour.css                                                                     | розробники, важко читабельний код                               | потрібно взяти в подвійні лапки шаблон для пошуку                                                                                  |
| 7 | package.json восьмий рядок | тут prettier перевірє чи залишились у нас не відформатовані файли, але echo перкриває відповідь своїм кодом 0. Помилка залишається упущеною                    | вивід команди npm run format                                                                                  | розробники                                                      | потрібно прибрати взагалі echo в цьому скрипті, prettier сам повідомляє що роботу завершено                                        |
| 8 | package.json 17 рядок      |  prettier в залежностях має * - що означає будь яка версія, навіть мажорна, а мажорні версії це сильні зміни функціоналу, що може зламати щось неочіувано       | важко доказати, без нових мажорних версій                                                                     | розробник                                                       | вказати замість * явну версію                                                                                                      |
| 9 | package.json               |   Скрипт використовує http-server, але він не оголошений в залежностях                                                                                          | В файлі  package.json залежності немає а в скрипті start пакет використовується                               | розробник                                                       | додати в devDep цей пакет, а не ставити його глобально як описанов файлі SETUP.md, і вик sudo є помилкою, на кроці 1 я описав чому |

### Не проблема
1. prettier має бути в devDep щоб не тягнути свій код в продакш, але це не ламає нічого зараз. Варто випарвити.
2. prettier обхожить не всі файли, а лише css (після виправлення). Дописати скрипт щоб він форматував і перевіряв також js та html.
3. В файлі .nvmrc версія ноди стоїть 18, а всюди в інших місяцх 22, це не помилка, але буде попередження і варто використовувати всюди однакову версію ноди.
4. В gitignore варто додати папку dist, щоб її код не потрапляв в github. Це зайве дублювання і джерело конфліктів.
5. SETUP.md - завантажує глобально пакет http-server та ще й через sudo. Краще перенести залежність в package.json і тоді не треба робити зайвих маніпуляцій з установкою пакеут, це зробить лише одна команда npm install. І останній крок не правильний, lock файл видаляти не можна, хіба що хтось вносив в нього зміни руками і він вже весь зіпсований.

## Крок 5. Після виправлень
Вивід:
```
mac@Macs-MacBook-Pro polonyna % rm -rf node_modules
npm ci; echo "код: $?"
sh scripts/ci.sh; echo "код: $?"
npm run format
sh scripts/ci.sh; echo "код: $?"
find dist
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'polonyna-landing@1.0.0',
npm warn EBADENGINE   required: { node: '22' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'echo@0.1.9',
npm warn EBADENGINE   required: { node: '0.2.6' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn deprecated whatwg-encoding@2.0.0: Use @exodus/bytes instead for a more spec-conformant and faster implementation

added 50 packages, and audited 51 packages in 732ms

16 packages are looking for funding
  run `npm fund` for details

found 0 vulnerabilities
код: 0
== 1. Залежності ==
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'polonyna-landing@1.0.0',
npm warn EBADENGINE   required: { node: '22' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'echo@0.1.9',
npm warn EBADENGINE   required: { node: '0.2.6' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn deprecated whatwg-encoding@2.0.0: Use @exodus/bytes instead for a more spec-conformant and faster implementation

added 50 packages, and audited 51 packages in 937ms

16 packages are looking for funding
  run `npm fund` for details

found 0 vulnerabilities
== 2. Перевірка форматування ==

> polonyna-landing@1.0.0 check
> prettier --check site/

Checking formatting...
[warn] site/css/pages/tour.css
[warn] site/index.html
[warn] Code style issues found in 2 files. Run Prettier with --write to fix.
код: 1

> polonyna-landing@1.0.0 format
> prettier --write "site/**/*.{css,js,html}"

site/css/main.css 27ms (unchanged)
site/css/pages/tour.css 2ms
site/index.html 35ms
== 1. Залежності ==
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'polonyna-landing@1.0.0',
npm warn EBADENGINE   required: { node: '22' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn EBADENGINE Unsupported engine {
npm warn EBADENGINE   package: 'echo@0.1.9',
npm warn EBADENGINE   required: { node: '0.2.6' },
npm warn EBADENGINE   current: { node: 'v20.19.2', npm: '10.8.2' }
npm warn EBADENGINE }
npm warn deprecated whatwg-encoding@2.0.0: Use @exodus/bytes instead for a more spec-conformant and faster implementation

added 50 packages, and audited 51 packages in 918ms

16 packages are looking for funding
  run `npm fund` for details

found 0 vulnerabilities
== 2. Перевірка форматування ==

> polonyna-landing@1.0.0 check
> prettier --check site/

Checking formatting...
All matched files use Prettier code style!
== 3. Збірка ==

> polonyna-landing@1.0.0 prebuild
> rm -rf dist


> polonyna-landing@1.0.0 build
> mkdir dist && cp -r site/. dist/

== 4. Деплой ==
Вміст dist/ завантажено на хостинг (імітація)
код: 0
dist
dist/index.html
dist/css
dist/css/main.css
dist/css/pages
dist/css/pages/tour.css
```
Все пройшло успішно  без помилок