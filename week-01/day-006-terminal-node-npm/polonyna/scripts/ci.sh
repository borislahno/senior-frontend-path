#!/bin/sh
echo "== 1. Залежності =="
npm install
echo "== 2. Перевірка форматування =="
npm run check
echo "== 3. Збірка =="
npm run build
echo "== 4. Деплой =="
echo "Вміст dist/ завантажено на хостинг (імітація)"