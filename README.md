# Сравнение kernelcache в iOS 27.1–27.3 beta 1

Отчёт сравнивает размер и SHA-256 28 файлов `kernelcache.release.*`, извлечённых из удалённых IPSW через `ipsw download appledb --kernel`. Диапазон охватывает публичные выпуски, бета-версии и RC. AppleDB называет первую бету 27.3 `27.3 beta`; её BuildID — `24C5037i`.

| Модель | Идентификатор | Файлов |
| --- | --- | ---: |
| iPhone 17 Pro Max | `iPhone18,2` | 8 |
| iPhone 18 Pro Max (US) | `iPhone19,3` | 8 |
| iPhone 18 Pro Max (Global) | `iPhone19,7` | 8 |
| iPhone Duo | `iPhone19,4` | 4 |

Выборка основана на [снимке AppleDB](https://github.com/littlebyteorg/appledb/commit/a25e59c7c653e5048648adf814ca5edef9b37587). Для iPhone Duo у сборок `24A94229` и `24A94232` нет источников в AppleDB, а для `24B91016` указан только OTA. Эти сборки отсутствуют в отчёте.

## Данные

- [coverage.csv](coverage.csv) перечисляет включённые сочетания BuildID и модели.
- [manifest.csv](manifest.csv) хранит по одной строке на файл. Поля `bytes` и `sha256` относятся ко всему извлечённому файлу.
- [pairs.csv](pairs.csv) содержит все 378 неупорядоченных пар. Стороны пары идентифицируются по BuildID и модели. `delta_bytes` равен размеру правого файла минус размер левого. `same_size` и `same_sha256` показывают совпадение размера и SHA-256 соответственно.

У одной пары совпали размер и SHA-256. У 17 пар совпал размер, а SHA-256 различается. У остальных 360 пар различаются оба поля.

## Воспроизведение

Нужны PowerShell и [ipsw](https://github.com/blacktop/ipsw). В корне репозитория выполни:

```powershell
$root = Join-Path (Get-Location) 'firmware'
foreach ($row in (Import-Csv .\coverage.csv)) {
    $out = Join-Path $root "$($row.build)/$($row.device)"
    ipsw download appledb --os iOS --type ipsw --build $row.build `
        --device $row.device --kernel --confirm --output $out
    if ($LASTEXITCODE -ne 0) {
        throw "Ошибка извлечения: $($row.build) $($row.device)"
    }
}
.\Compare-Kernelcache.ps1 -InputRoot $root
```

Скрипт ищет по одному непустому `kernelcache.release.<идентификатор>` на строку охвата и пересоздаёт оба отчёта. Папка `firmware/` исключена из Git. Доступность старых URL при повторном запуске зависит от CDN Apple и текущих данных AppleDB.
