# Kopieert de NL- en FR-handleiding naar de site en voegt de taalknop toe naast "Afdrukken"/"Imprimer".
# Gebruik: voer dit script uit na elke aanpassing van een bron-HTML, daarna commit + push.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

$pages = @(
    @{ Src = Join-Path $root 'Handleiding_borstelbak_pastaniveau_HA480.html'
       Dst = Join-Path $root 'index.html'
       Print = '<button onclick="window.print()">Afdrukken</button>'
       Href = 'fr/'; Lang = 'fr'; Label = 'FR'; Title = 'Version fran&ccedil;aise' },
    @{ Src = "C:\Users\jmt\Downloads\Manuel machine $([char]0xE0) teinter\Guide_bac_a_brosse_niveau_de_colorant_HA480.html"
       Dst = Join-Path $root 'fr\index.html'
       Print = '<button onclick="window.print()">Imprimer</button>'
       Href = '../'; Lang = 'nl'; Label = 'NL'; Title = 'Nederlandse versie' }
)

$css = '<style>.top a.lang{border:1px solid rgba(255,255,255,.35);color:#fff;border-radius:var(--r);padding:7px 13px;font-size:.85rem;font-weight:600;text-decoration:none;letter-spacing:.04em}.top a.lang:hover{background:rgba(255,255,255,.12)}@media(max-width:560px){.top .t{display:none}}</style>'

# Na het laden van de afbeeldingen opnieuw naar de sectie uit de link scrollen (de afbeeldingen verschuiven de layout).
$js = '<script>addEventListener("load",function(){var e=location.hash&&document.getElementById(location.hash.slice(1));if(e)e.scrollIntoView()})</script>'
# Bezoekersteller (GoatCounter, zonder cookies). Dashboard: https://jellemaertens.goatcounter.com
$js += "`n" + '<script data-goatcounter="https://jellemaertens.goatcounter.com/count" async src="https://gc.zgo.at/count.js"></script>'

foreach ($p in $pages) {
    $html = [System.IO.File]::ReadAllText($p.Src, $utf8)
    if (-not $html.Contains($p.Print)) { throw "Afdrukknop niet gevonden in $($p.Src)" }
    $link = "<a class=""lang"" href=""$($p.Href)"" hreflang=""$($p.Lang)"" lang=""$($p.Lang)"" title=""$($p.Title)"" data-href=""$($p.Href)"" onclick=""this.href=this.dataset.href+location.hash"">$($p.Label)</a>"
    $html = $html.Replace($p.Print, "$($p.Print)`n  $link")
    $html = $html.Replace('</head>', "$css`n</head>")
    $html = $html.Replace('</body>', "$js`n</body>")
    New-Item -ItemType Directory -Force (Split-Path $p.Dst) | Out-Null
    [System.IO.File]::WriteAllText($p.Dst, $html, $utf8)
    Write-Output "Bijgewerkt: $($p.Dst)"
}
