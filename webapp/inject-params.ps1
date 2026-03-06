$base = 'C:\Users\Hybrid\Documents\Playground\webapp\public'

$pages = @(
    @{
        File='product-pumps.html';
        Pdf='docs/pinxin-catalog.pdf';
        Label='Скачать каталог насосов (PINXIN PDF)';
        Title='Параметры насосных серий (раскрыть)';
        Rows=@(
            @('A2F/A2FO/A2FM/A2FE','10-1000 см3/об','до 350 бар','Мобильная техника, гидроприводы'),
            @('A4VG','28-250 см3/об','до 400 бар','Закрытый контур хода'),
            @('A10VO/A11VO','18-260 см3/об','до 350 бар','Открытый контур'),
            @('HPV/HPR/K5V/NV','по серии','высокое','Экскаваторы и OEM замены')
        )
    },
    @{
        File='product-motors.html';
        Pdf='docs/hydraulic-brochure.pdf';
        Label='Скачать каталог моторов (Brochure PDF)';
        Title='Параметры моторов и сборок (раскрыть)';
        Rows=@(
            @('Travel Motor Assy','под модель техники','до 35 т и выше','Быстрая замена узла хода'),
            @('Rotary Motor Assy','под модель техники','высокий момент','Поворот платформы'),
            @('A6VM/A6VE','28-500','высокое давление','Компонентный ремонт'),
            @('M2X/MAG/GM','63-210 (серии)','по применению','Swing/Travel моторы')
        )
    },
    @{
        File='product-reducers.html';
        Pdf='docs/hydraulic-brochure.pdf';
        Label='Скачать каталог редукторов (Brochure PDF)';
        Title='Параметры редукторов (раскрыть)';
        Rows=@(
            @('Travel Reducer','планетарный','высокий момент','Ход гусеничных машин'),
            @('Rotary Reducer','планетарный','стабильный поворот','Поворот платформы'),
            @('GFT Series','GFT17-110','по серии','Приводы поворота/хода'),
            @('Reducer Parts','gear/carrier/shaft','ремонтный комплект','Сервис и восстановление')
        )
    },
    @{
        File='product-gearpumps.html';
        Pdf='docs/pinxin-catalog.pdf';
        Label='Скачать каталог шестеренных насосов (PINXIN PDF)';
        Title='Параметры шестеренных насосов (раскрыть)';
        Rows=@(
            @('AZPF','4-28 см3/об','до 280 бар','Мобильная гидравлика'),
            @('AZPB','1-7.1 см3/об','по серии','Компактные контуры'),
            @('AZPN/AZPG','20-100 см3/об','по серии','Промышленные линии'),
            @('PGH','внутреннее зацепление','до 350 бар','Низкий шум, стабильный поток')
        )
    },
    @{
        File='product-valves.html';
        Pdf='docs/pinxin-catalog.pdf';
        Label='Скачать каталог клапанов (PINXIN PDF)';
        Title='Параметры клапанных серий (раскрыть)';
        Rows=@(
            @('4WE / 4WEH','NG6/NG10/NG16+','до 350 бар','Направляющие функции'),
            @('DB/DBW/DBD','предохранительные','высокая точность','Защита от перегрузки'),
            @('DR/ZDR','редуцирующие','стабилизация давления','Контуры управления'),
            @('Z2FS/2FRM/S/Z2S','поток/обратка','по настройке','Дросселирование и удержание')
        )
    },
    @{
        File='product-parts.html';
        Pdf='docs/mks-manual-20220808.pdf';
        Label='Скачать каталог запчастей (MKS PDF)';
        Title='Параметры и состав ремкомплектов (раскрыть)';
        Rows=@(
            @('Rotary Group','cylinder block / piston / plate','ремонт насосов','Серии A10/A11/A4'),
            @('Motor Repair Kit','узлы уплотнений и трущихся пар','ремонт моторов','Travel/Swing'),
            @('Reducer Parts','gear, shaft, carrier','ремонт редукторов','Travel/Rotary'),
            @('Seal Kits','NBR/FKM по модели','герметичность узла','Плановый сервис')
        )
    }
)

foreach ($p in $pages) {
    $path = Join-Path $base $p.File
    $content = Get-Content $path -Raw
    if ($content -match 'param-accordion') { continue }

    $rowsHtml = ($p.Rows | ForEach-Object {
        "<tr><td>$($_[0])</td><td>$($_[1])</td><td>$($_[2])</td><td>$($_[3])</td></tr>"
    }) -join ''

    $insert = @"
<section class="py-4">
  <div class="container">
    <div class="pdf-actions mb-3">
      <a href="$($p.Pdf)" class="btn btn-outline-dark" download><i class="fas fa-file-pdf me-2"></i>$($p.Label)</a>
    </div>
    <div class="accordion param-accordion" id="param-$($p.File.Replace('.html',''))">
      <div class="accordion-item">
        <h2 class="accordion-header">
          <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#collapse-$($p.File.Replace('.html',''))">$($p.Title)</button>
        </h2>
        <div id="collapse-$($p.File.Replace('.html',''))" class="accordion-collapse collapse">
          <div class="accordion-body p-0">
            <div class="table-responsive">
              <table class="table table-striped table-hover align-middle">
                <thead class="table-light"><tr><th>Серия / категория</th><th>Диапазон / размер</th><th>Рабочие условия</th><th>Комментарий</th></tr></thead>
                <tbody>$rowsHtml</tbody>
              </table>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>
"@

    $updated = [regex]::Replace($content, '</section>\s*<footer', "</section>`r`n$insert`r`n<footer", 1)
    Set-Content -Path $path -Value $updated -Encoding UTF8
}
