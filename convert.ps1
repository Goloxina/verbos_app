$content = Get-Content 'C:\Users\Gorka\Desktop\proyectos\verbos_app\documentación\temas_de_gramatica.md'
$result = @()
foreach ($line in $content) {
    if ($line -match '^(\s{0,4})(\d+)\.\s+') {
        $result += '- [ ] ' + $line
    } elseif ($line -match '^(\s{4,})(-\s)') {
        $result += $line -replace '^(\s{4,})(-\s)', '$1- [ ] '
    } else {
        $result += $line
    }
}
$result | Set-Content 'C:\Users\Gorka\Desktop\proyectos\verbos_app\documentación\temas_de_gramatica.md' -Encoding UTF8
