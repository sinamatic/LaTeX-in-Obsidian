--[==[
obsidian.lua – Pandoc-Reader für Obsidian-Notizen (Pandoc-Ohm)

Aufruf:  pandoc -f obsidian.lua main.md -o main.pdf   (oder über build.sh)

Was er macht:
  * ![[Notiz]] / ![[Notiz#Abschnitt]]  → Inhalt wird eingebettet (rekursiv).
    Ebenso [[Notiz]], wenn der Link allein auf seiner Zeile steht.
  * "## Titel [[Notiz]]" in einer Überschrift → Überschrift (Titel + Ebene) aus
    der aktuellen Notiz, Inhalt aus [[Notiz]]; deren eigene "#"-Überschrift
    entfällt. "## [[Notiz]]" übernimmt den Titel aus der Notiz.
    Die Überschriften der eingebetteten Notiz werden relativ zur letzten
    Überschrift vor der Einbettung verschoben:
        ## Grundlagen          (Ebene 2)
        ![[Begriffe]]         → "# Begriffe" wird Ebene 3, "## …" Ebene 4
  * ![[bild.png|Beschriftung]] → Abbildung mit Label fig:bild
    ![[bild.png|300]]          → Bild mit 300px Breite, ohne Beschriftung
  * [[Notiz]] / [[Notiz#Überschrift]] → Querverweis (\cref) auf das Kapitel,
    [[Notiz|Text]] → klickbarer Link mit "Text"
  * [[Glossar#API]] / [[Glossar#API|APIs]] → \gls{api} (Glossar-Notiz aus YAML)
  * @fig:x, @tbl:x, @sec:x, @eq:x → \cref{…};  [@key] → Literatur (citeproc)
  * $$ … $$ {#eq:x}           → nummerierte Gleichung mit Label
  * > [!warning] Titel        → farbige Box;  > [!todo] / [!kommentar] → entfällt
  * %% Kommentar %%, #tags    → entfallen
  * <!-- anhang -->, <!-- seitenumbruch -->, <!-- literaturverzeichnis -->
  * YAML-Felder mit "[[Notiz]]" (z. B. kurzfassung) → Inhalt der Notiz
]==]

local path   = pandoc.path
local system = pandoc.system
local utils  = pandoc.utils
local List   = pandoc.List

local FORMAT = table.concat({
  'markdown',
  '+wikilinks_title_after_pipe',
  '+mark',
  '+lists_without_preceding_blankline',
  '-blank_before_header',
  '-blank_before_blockquote',
  '-auto_identifiers',
}, '')

local IMAGE_EXT = {
  png = true, jpg = true, jpeg = true, gif = true, svg = true, pdf = true,
  webp = true, bmp = true, tif = true, tiff = true, eps = true,
}

local CALLOUT_FAMILY = {
  note = 'blue', info = 'blue', abstract = 'blue', summary = 'blue', tldr = 'blue',
  tip = 'green', hint = 'green', important = 'green', success = 'green',
  check = 'green', done = 'green',
  question = 'orange', help = 'orange', faq = 'orange', warning = 'orange',
  caution = 'orange', attention = 'orange',
  failure = 'red', fail = 'red', missing = 'red', danger = 'red', error = 'red',
  bug = 'red',
  example = 'purple', quote = 'gray', cite = 'gray',
}
local CALLOUT_TITLE = {
  note = 'Hinweis', info = 'Info', abstract = 'Zusammenfassung',
  summary = 'Zusammenfassung', tldr = 'Kurz gesagt', tip = 'Tipp', hint = 'Tipp',
  important = 'Wichtig', success = 'Erfolg', check = 'Erledigt', done = 'Erledigt',
  question = 'Frage', help = 'Hilfe', faq = 'FAQ', warning = 'Warnung',
  caution = 'Vorsicht', attention = 'Achtung', failure = 'Fehlschlag',
  fail = 'Fehlschlag', missing = 'Fehlt', danger = 'Gefahr', error = 'Fehler',
  bug = 'Bug', example = 'Beispiel', quote = 'Zitat', cite = 'Zitat',
}
-- Callouts für eigene Notizen: tauchen im PDF nicht auf
local CALLOUT_HIDDEN = {
  todo = true, comment = true, kommentar = true, notiz = true, privat = true,
}

local CROSSREF_PREFIX = { fig = true, tbl = true, sec = true, eq = true, lst = true }
-- Steht eines dieser Wörter vor @fig:…, wird nur die Nummer gesetzt
local REF_WORDS = {}
for w in ([[Figure Figures Fig. Figs. Table Tables Tab. Section Sections Chapter Chapters
  Equation Equation Eq. Listing Listings Appendix Abbildung Abbildungen Abb. Tabelle
  Tabellen Tab. Abschnitt Abschnitte Kapitel Gleichung Gleichungen Anhang]]):gmatch('%S+') do
  REF_WORDS[w] = true
end

------------------------------------------------------------------------
-- Hilfsfunktionen
------------------------------------------------------------------------

local function warn(msg)
  io.stderr:write('[obsidian.lua] ' .. msg .. '\n')
end

local function file_exists(p)
  local f = io.open(p, 'r')
  if f then f:close() return true end
  return false
end

local function dir_exists(p)
  return pcall(system.list_directory, p)
end

local function read_file(p)
  local f = assert(io.open(p, 'r'))
  local s = f:read('a')
  f:close()
  return s
end

local UMLAUTE = { ['ä'] = 'ae', ['ö'] = 'oe', ['ü'] = 'ue', ['ß'] = 'ss',
                  ['Ä'] = 'ae', ['Ö'] = 'oe', ['Ü'] = 'ue' }

local function slug(s)
  s = s:gsub('[\195][\132\150\156\159\164\182\188]', UMLAUTE)
  s = s:lower():gsub('[^%w]+', '-'):gsub('^%-+', ''):gsub('%-+$', '')
  if s == '' then s = 'x' end
  return s
end

local function inlines_latex(inlines)
  return (pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), 'latex'):gsub('%s+$', ''))
end

local function raw(s) return pandoc.RawBlock('latex', s) end
local function rawi(s) return pandoc.RawInline('latex', s) end

------------------------------------------------------------------------
-- Vault-Index: Notizen und Anhänge per Namen finden (wie Obsidian)
------------------------------------------------------------------------

-- macOS speichert Umlaute in Dateinamen zerlegt (NFD: "a" + U+0308),
-- im Text stehen sie meist zusammengesetzt (NFC: "ä") → vereinheitlichen
local NFC = { a = 'ä', o = 'ö', u = 'ü', A = 'Ä', O = 'Ö', U = 'Ü' }
local function nfc(s)
  return (s:gsub('([aouAOU])\204\136', NFC))
end

local VAULT, MAINDIR, MAINNAME
local INDEX = {}      -- kleingeschriebener Dateiname → Liste voller Pfade

local function find_vault(start)
  local dir = start
  while true do
    if dir_exists(path.join({ dir, '.obsidian' })) then return dir end
    local parent = path.directory(dir)
    if parent == dir or parent == '' then return start end
    dir = parent
  end
end

local SKIP_DIRS = { ['node_modules'] = true, ['_pandoc'] = true }

local function index_dir(dir)
  local ok, entries = pcall(system.list_directory, dir)
  if not ok then return end
  for _, name in ipairs(entries) do
    if name:sub(1, 1) ~= '.' and not SKIP_DIRS[name] then
      local full = path.join({ dir, name })
      if dir_exists(full) then
        index_dir(full)
      else
        local key = nfc(name):lower()
        INDEX[key] = INDEX[key] or {}
        table.insert(INDEX[key], full)
      end
    end
  end
end

local function is_inside(p, dir)
  return p:sub(1, #dir + 1) == dir .. '/'
end

-- name: "Notiz", "Ordner/Notiz", "bild.png"; curdir: Ordner der verweisenden Notiz
local function resolve(name, curdir, as_note)
  name = name:gsub('\\', '/')
  if as_note and not name:lower():match('%.md$') then name = name .. '.md' end
  -- relativer Pfad, der direkt existiert
  local direct = path.normalize(path.join({ curdir, name }))
  if file_exists(direct) then return direct end
  name = nfc(name)
  local cands = INDEX[path.filename(name):lower()]
  if not cands then return nil end
  if name:find('/') then
    local filtered = {}
    for _, c in ipairs(cands) do
      if c:lower():sub(-#name - 1) == ('/' .. name):lower() then
        table.insert(filtered, c)
      end
    end
    cands = filtered
  end
  for _, c in ipairs(cands) do if path.directory(c) == curdir then return c end end
  for _, c in ipairs(cands) do if is_inside(c, curdir) then return c end end
  for _, c in ipairs(cands) do if is_inside(c, MAINDIR) then return c end end
  return cands[1]
end

------------------------------------------------------------------------
-- Vorverarbeitung des Rohtexts
------------------------------------------------------------------------

-- %% Kommentare %% entfernen, Codeblöcke dabei nicht anfassen
local function strip_comments(text)
  local out, chunk = {}, {}
  local fence = nil
  local function flush()
    if #chunk > 0 then
      local s = table.concat(chunk, '\n')
      s = s:gsub('%%%%.-%%%%', '')
      table.insert(out, s)
      chunk = {}
    end
  end
  for line in (text .. '\n'):gmatch('(.-)\n') do
    local f = line:match('^%s*(```+)') or line:match('^%s*(~~~+)')
    if fence then
      table.insert(out, line)
      if f and f:sub(1, 1) == fence:sub(1, 1) and #f >= #fence then fence = nil end
    elseif f then
      flush()
      table.insert(out, line)
      fence = f
    else
      table.insert(chunk, line)
    end
  end
  flush()
  return table.concat(out, '\n')
end

------------------------------------------------------------------------
-- Glossar
------------------------------------------------------------------------

local GLOSSARY = { note = nil, keys = {}, plural = {}, defs = {}, has_gls = false, has_acr = false }

local function load_glossary(file)
  local doc = pandoc.read(strip_comments(read_file(file)), FORMAT)
  local entries, cur = {}, nil
  for _, b in ipairs(doc.blocks) do
    if b.t == 'Header' then
      cur = { term = b.content, blocks = List() }
      table.insert(entries, cur)
    elseif cur then
      cur.blocks:insert(b)
    end
  end
  for _, e in ipairs(entries) do
    local term = utils.stringify(e.term)
    local short, long = term:match('^(.-)%s*%((.+)%)%s*$')
    local first = e.blocks[1]
    local desc_blocks = e.blocks
    -- Erste Zeile komplett kursiv → Abkürzung mit Langform
    if not short and first and first.t == 'Para' and #first.content == 1
       and first.content[1].t == 'Emph' then
      short, long = term, utils.stringify(first.content[1])
      desc_blocks = List({ table.unpack(e.blocks, 2) })
    end
    -- Optionale Felder als Liste direkt unter der Überschrift:
    --   - Name: Mixed Reality (MR)      (so steht es im Glossar)
    --   - First: mixed reality (MR)     (erstes Vorkommen im Text)
    --   - Plural: Time-of-Flight Sensors
    local fields = {}
    if desc_blocks[1] and desc_blocks[1].t == 'BulletList' then
      local all = true
      for _, item in ipairs(desc_blocks[1].content) do
        local txt = item[1] and utils.stringify(item[1]) or ''
        local k, v = txt:match('^%s*([%a ]-)%s*:%s*(.-)%s*$')
        if k and v ~= '' then fields[k:lower():gsub(' ', '')] = v else all = false end
      end
      if all then desc_blocks = List({ table.unpack(desc_blocks, 2) }) else fields = {} end
    end
    local key = slug(short or term)
    GLOSSARY.keys[term:lower()] = key
    if short then GLOSSARY.keys[short:lower()] = key end
    if fields.name then GLOSSARY.keys[fields.name:lower()] = key end
    GLOSSARY.plural[key] = (fields.plural or ((short or term) .. 's')):lower()
    local desc = ''
    if desc_blocks[1] and (desc_blocks[1].t == 'Para' or desc_blocks[1].t == 'Plain') then
      desc = inlines_latex(desc_blocks[1].content)
    end
    if next(fields) then
      GLOSSARY.has_gls = true
      local function tex(v) return inlines_latex({ pandoc.Str(v) }) end
      local opts = { 'name={' .. tex(fields.name or term) .. '}', 'text={' .. tex(term) .. '}' }
      if fields.first then table.insert(opts, 'first={' .. tex(fields.first) .. '}') end
      if fields.plural then table.insert(opts, 'plural={' .. tex(fields.plural) .. '}') end
      if fields.firstplural then table.insert(opts, 'firstplural={' .. tex(fields.firstplural) .. '}') end
      table.insert(opts, 'description={' .. (desc ~= '' and desc or '\\nopostdesc') .. '}')
      table.insert(GLOSSARY.defs, string.format('\\newglossaryentry{%s}{%s}', key, table.concat(opts, ',')))
    elseif short then
      GLOSSARY.has_acr = true
      local opt = desc ~= '' and ('[description={' .. desc .. '}]') or ''
      table.insert(GLOSSARY.defs, string.format('\\newacronym%s{%s}{%s}{%s}',
        opt, key, inlines_latex({ pandoc.Str(short) }), inlines_latex({ pandoc.Str(long) })))
    else
      GLOSSARY.has_gls = true
      table.insert(GLOSSARY.defs, string.format(
        '\\newglossaryentry{%s}{name={%s},description={%s}}',
        key, inlines_latex(e.term), desc ~= '' and desc or '\\nopostdesc'))
    end
  end
end

------------------------------------------------------------------------
-- Inline-Verarbeitung (Wikilinks, Querverweise, Tags, Gleichungen)
------------------------------------------------------------------------

local function wikilink_target(el)
  return el.classes:includes('wikilink') and el.target or nil
end

local inline_filter = {
  Image = function(el)
    -- [[bild.png\|Text]] in Obsidian-Tabellen: "\" am Ziel entfernen
    if el.classes:includes('wikilink') then el.src = el.src:gsub('\\+$', ''); return el end
  end,

  Link = function(el)
    local target = wikilink_target(el)
    if not target then return nil end
    -- [[Notiz\|Text]] in Obsidian-Tabellen: "\" am Ziel entfernen
    target = target:gsub('\\+$', '')
    el.target = target
    local note, heading = target:match('^(.-)#(.*)$')
    note = note or target
    -- Glossar
    if GLOSSARY.note and note:lower() == GLOSSARY.note and heading then
      local key = GLOSSARY.keys[heading:lower()]
      if not key then
        warn('Glossar-Eintrag nicht gefunden: ' .. heading)
        return el.content
      end
      local text = utils.stringify(el.content)
      local upper = text:sub(1, 1):match('%u') and not heading:sub(1, 1):match('%u')
      if text == target or text:lower() == heading:lower() then
        return rawi((upper and '\\Gls{' or '\\gls{') .. key .. '}')
      end
      if text:lower() == GLOSSARY.plural[key] then
        return rawi((upper and '\\Glspl{' or '\\glspl{') .. key .. '}')
      end
      return rawi('\\glslink{' .. key .. '}{' .. inlines_latex(el.content) .. '}')
    end
    -- normaler Wikilink: wird nach dem Zusammenbau aufgelöst
    el.attributes['wl-note'] = path.filename(note):gsub('%.md$', ''):lower()
    el.attributes['wl-heading'] = heading and heading:lower() or ''
    el.attributes['wl-alias'] = (utils.stringify(el.content) ~= target) and '1' or ''
    return el
  end,

  Cite = function(el)
    local ids = {}
    for _, c in ipairs(el.citations) do
      local prefix = c.id:match('^(%a+):')
      if not (prefix and CROSSREF_PREFIX[prefix]) then return nil end
      table.insert(ids, c.id)
    end
    local cmd = (el.citations[1].id:sub(1, 1):match('%u')) and '\\Cref' or '\\cref'
    return rawi(cmd .. '{' .. table.concat(ids, ',') .. '}')
  end,

  RawInline = function(el)
    if el.format == 'html' and el.text:match('^<br%s*/?>$') then return pandoc.LineBreak() end
  end,

  Str = function(el)
    -- Obsidian-Tags (#tag) entfernen
    if el.text:match('^#[%a_][%w_/%-]*$') then return {} end
  end,

  Inlines = function(inlines)
    -- "Figure @fig:x" → "Figure~\ref{fig:x}" (Wort steht schon da → nur Nummer)
    local function is_cref(x) return x and x.t == 'RawInline' and x.text:match('^\\[cC]ref{') end
    local function to_ref(x) x.text = x.text:gsub('^\\[cC]ref', '\\ref') end
    local k = 3
    while k <= #inlines do
      local r, sp, w = inlines[k], inlines[k - 1], inlines[k - 2]
      if is_cref(r) and sp.t == 'Space' and w.t == 'Str' and REF_WORDS[(w.text:gsub('^%(', ''))] then
        to_ref(r)
        inlines[k - 1] = rawi('~')
        -- Folgeverweise: "@a–@b", "@a, @b", "@a and @b" → ebenfalls nur Nummer
        local j = k + 1
        while true do
          local a1, a2, a3, a4 = inlines[j], inlines[j + 1], inlines[j + 2], inlines[j + 3]
          if a1 and a1.t == 'Str' and (a1.text == '–' or a1.text == '-' or a1.text == '—') and is_cref(a2) then
            to_ref(a2); j = j + 2
          elseif a1 and a1.t == 'Str' and a1.text == ',' and a2 and a2.t == 'Space' and is_cref(a3) then
            to_ref(a3); j = j + 3
          elseif a1 and a1.t == 'Space' and a2 and a2.t == 'Str' and (a2.text == 'and' or a2.text == 'und' or a2.text == 'or' or a2.text == 'oder')
              and a3 and a3.t == 'Space' and is_cref(a4) then
            to_ref(a4); j = j + 4
          else break end
        end
        k = j
      else
        k = k + 1
      end
    end
    -- $$ … $$ {#eq:label}
    local i = 1
    while i <= #inlines do
      local m = inlines[i]
      if m.t == 'Math' and m.mathtype == 'DisplayMath' then
        local j = i + 1
        if inlines[j] and (inlines[j].t == 'Space' or inlines[j].t == 'SoftBreak') then
          j = j + 1
        end
        local s = inlines[j] and inlines[j].t == 'Str' and inlines[j].text
        local label = s and s:match('^{#(eq:[^}]+)}$')
        if label then
          inlines[i] = rawi('\\begin{equation}' .. m.text .. '\\label{' .. label .. '}\\end{equation}')
          for _ = i + 1, j do inlines:remove(i + 1) end
        end
      end
      i = i + 1
    end
    return inlines
  end,
}

------------------------------------------------------------------------
-- Block-Verarbeitung
------------------------------------------------------------------------

local function is_image_target(t)
  local ext = t:gsub('#.*$', ''):match('%.(%w+)$')
  return ext ~= nil and IMAGE_EXT[ext:lower()] == true
end

-- Liefert die Einbettungen eines Absatzes, wenn er NUR daraus besteht:
--   ![[Notiz]] / ![[bild.png|…]]   (Obsidian-Einbettung)
--   [[Notiz]]                      (Link ohne Alias auf eigener Zeile – wird
--                                   ebenfalls eingebettet, damit main.md in
--                                   Obsidian wie ein Inhaltsverzeichnis aussieht)
-- Mehrere davon direkt untereinander sind erlaubt.
local function embeds_of(b)
  local inl
  if b.t == 'Figure' and #b.content == 1 and b.content[1].t == 'Plain' then
    inl = b.content[1].content
  elseif b.t == 'Para' or b.t == 'Plain' then
    inl = b.content
  end
  if not inl then return nil end
  local items = {}
  for _, x in ipairs(inl) do
    if x.t == 'Space' or x.t == 'SoftBreak' or x.t == 'LineBreak' then
      -- Trennzeichen ignorieren
    elseif x.t == 'Image' and x.classes:includes('wikilink') then
      table.insert(items, { target = x.src, caption = x.caption })
    elseif x.t == 'Link' and x.classes:includes('wikilink')
        and utils.stringify(x.content) == x.target and not is_image_target(x.target) then
      table.insert(items, { target = x.target, caption = {} })
    else
      return nil
    end
  end
  if #items == 0 then return nil end
  -- Ein einzelnes Bild mit Beschriftung bleibt Abbildung; Bilder zwischen
  -- mehreren Einbettungen werden ebenso behandelt
  return items
end


------------------------------------------------------------------------
-- Abbildungen: Größe, nebeneinander, Bild mit Text daneben
------------------------------------------------------------------------

-- "5cm", "60mm", "50%", "300" (px) → LaTeX-Breite
local function width_tex(w)
  local n, unit = w:match('^([%d.]+)(%a*%%?)$')
  if not n then return nil end
  if unit == '%' then return string.format('%.3f\\linewidth', tonumber(n) / 100) end
  if unit == '' or unit == 'px' then return string.format('%.2fin', tonumber(n) / 96) end
  return n .. unit
end

-- Beschriftung "Text|5cm" → Beschriftung ohne Größe + Breite
local function split_size(caption)
  local cap = List({ table.unpack(caption) })   -- Kopie, Original nicht verändern
  local last = cap[#cap]
  if last and last.t == 'Str' then
    local pre, w = last.text:match('^(.-)|([%d.]+%a*%%?)$')
    if w and width_tex(w) then
      if pre == '' then cap:remove(#cap) else cap[#cap] = pandoc.Str(pre) end
      while cap[#cap] and cap[#cap].t == 'Space' do cap:remove(#cap) end
      return cap, width_tex(w)
    end
  end
  return cap, nil
end

local function fig_id(name)
  return 'fig:' .. slug((path.split_extension(path.filename(name))))
end

-- Bild-Einbettung mit Beschriftung? (für Nebeneinander/Text daneben)
local function captioned_image(x)
  if x and x.t == 'Image' and x.classes:includes('wikilink') and is_image_target(x.src) then
    local cap = split_size(x.caption)
    local c = utils.stringify(cap)
    if c ~= '' and c ~= x.src then return true end
  end
  return false
end

-- "![[a.png|A]] ![[b.png|B]]" in EINER Zeile → Abbildungen nebeneinander
local function side_by_side(b)
  if b.t ~= 'Para' and b.t ~= 'Plain' then return nil end
  local imgs = {}
  for _, x in ipairs(b.content) do
    if x.t == 'Space' then
    elseif captioned_image(x) then table.insert(imgs, x)
    else return nil end
  end
  return #imgs >= 2 and imgs or nil
end

-- "![[bild.png|Beschriftung]] Text …" in einem Absatz → Bild links, Text rechts
local function image_with_text(b)
  if (b.t ~= 'Para' and b.t ~= 'Plain') or not captioned_image(b.content[1]) then return nil end
  local rest = List({ table.unpack(b.content, 2) })
  while rest[1] and (rest[1].t == 'Space' or rest[1].t == 'SoftBreak') do rest:remove(1) end
  if #rest == 0 then return nil end
  for _, x in ipairs(rest) do if captioned_image(x) then return nil end end
  return { img = b.content[1], text = rest }
end

local function minipage_figure(img, curdir, box, default_width, top)
  local name = img.src
  local p = resolve(name, curdir, false)
  if not p then warn('Bild nicht gefunden: ' .. name) end
  local cap, w = split_size(img.caption)
  -- nebeneinander: unten bündig wie im Original; neben Text: oben bündig (\vspace{0pt})
  local out = List({ rawi('\\begin{minipage}[t]{' .. box .. '\\linewidth}' .. (top and '\\vspace{0pt}' or '') .. '\\centering\n'
    .. '\\includegraphics[width=' .. (w or default_width) .. ']{' .. (p or name) .. '}\n\\caption{') })
  out:extend(cap)
  out:insert(rawi('}\\label{' .. fig_id(name) .. '}\n\\end{minipage}'))
  return out
end

local function figure_row(imgs, curdir)
  local box = string.format('%.2f', 0.94 / #imgs)
  local inl = List({ rawi('\\begin{figure}[ht]\n\\centering\n') })
  for i, img in ipairs(imgs) do
    if i > 1 then inl:insert(rawi('\\hfill\n')) end
    inl:extend(minipage_figure(img, curdir, box, '\\linewidth'))
  end
  inl:insert(rawi('\n\\end{figure}'))
  return pandoc.Plain(inl)
end

local function figure_with_text(img, text, curdir)
  -- Fußnoten im Text: \footnotemark im Float, \footnotetext danach
  local notes = List()
  text = pandoc.Inlines(text):walk({
    Note = function(n) notes:insert(n); return rawi('\\footnotemark') end,
  })
  local inl = List({ rawi('\\begin{figure}[H]\n') })
  inl:extend(minipage_figure(img, curdir, '0.40', '\\linewidth', true))
  inl:insert(rawi('\\hfill\n\\begin{minipage}[t]{0.51\\linewidth}\\vspace{0pt}'
    .. '\\normalfont\\normalsize\\ifdefined\\onehalfspacing\\onehalfspacing\\fi'
    .. '\\setlength{\\parskip}{0.5\\baselineskip}\\setlength{\\parindent}{0pt}\n'))
  inl:extend(text)
  inl:insert(rawi('\n\\end{minipage}\n\\end{figure}'))
  local blocks = List({ pandoc.Plain(inl) })
  if #notes > 0 then
    local t = List({ rawi('\\addtocounter{footnote}{-' .. (#notes - 1) .. '}') })
    for i, n in ipairs(notes) do
      t:insert(rawi('\\footnotetext{'))
      for _, nb in ipairs(n.content) do
        if nb.content then t:extend(nb.content) end
      end
      t:insert(rawi('}'))
      if i < #notes then t:insert(rawi('\\stepcounter{footnote}')) end
    end
    blocks:insert(pandoc.Plain(t))
  end
  return blocks
end


------------------------------------------------------------------------
-- Abbildungs-Tabellen: Bilder (und Text) nebeneinander
--
--   | ![[a.png|47%]] | ![[b.png|5cm]] | 30% |   ← Bild (Spaltenbreite %, Bildbreite cm/px) oder Textspalte (Breite/leer)
--   |----------------|----------------|-----|
--   | Beschriftung A | Beschriftung B | Text neben den Bildern |
------------------------------------------------------------------------

local function plain_inlines(cell)
  local inl = List()
  for _, blk in ipairs(cell.contents) do if blk.content then inl:extend(blk.content) end end
  return inl
end

local function trimmed(inl)
  local out = List()
  for _, x in ipairs(inl) do
    if x.t ~= 'Space' and x.t ~= 'SoftBreak' then out:insert(x) end
  end
  return out
end

-- Angaben am Bild: "47%" Spaltenbreite, "5cm"/"300" Bildbreite,
-- "trim=45 0 45 0,clip" weitere \includegraphics-Optionen; false, wenn kein Größen-Text
local function fig_specs(img)
  local colw, imgw, opts = nil, nil, {}
  for seg in utils.stringify(img.caption):gmatch('[^|]+') do
    seg = seg:gsub('^%s+', ''):gsub('%s+$', '')
    local pct = seg:match('^([%d.]+)%%$')
    if pct then colw = tonumber(pct) / 100
    elseif width_tex(seg) then imgw = width_tex(seg)
    elseif seg:find('=') or seg == 'clip' then table.insert(opts, seg)
    elseif seg ~= '' and seg ~= img.src then return false end
  end
  return true, colw, imgw, opts
end

local function figure_table_cols(tbl)
  if #tbl.head.rows ~= 1 then return nil end
  local cols, has_img = {}, false
  for i, cell in ipairs(tbl.head.rows[1].cells) do
    local inl = trimmed(plain_inlines(cell))
    local x = inl[1]
    if #inl == 1 and x.t == 'Image' and x.classes:includes('wikilink') and is_image_target(x.src) then
      local ok, colw, imgw, opts = fig_specs(x)
      if not ok then return nil end
      cols[i] = { img = x, colw = colw, imgw = imgw, opts = opts }
      has_img = true
    else
      local txt = utils.stringify(inl)
      if txt == '' then cols[i] = { text = true }
      elseif txt:match('^[%d.]+%%$') then cols[i] = { text = true, colw = tonumber(txt:match('[%d.]+')) / 100 }
      else return nil end
    end
  end
  return has_img and cols or nil
end

local function includegraphics(c, curdir, width)
  local p = resolve(c.img.src, curdir, false)
  if not p then warn('Bild nicht gefunden: ' .. c.img.src) end
  local o = {}
  local sized = false
  for _, x in ipairs(c.opts or {}) do
    if x:match('^scale=') or x:match('^height=') then sized = true end
  end
  if c.imgw or not sized then table.insert(o, 'width=' .. (c.imgw or width)) end
  for _, x in ipairs(c.opts or {}) do table.insert(o, x) end
  return '\\includegraphics[' .. table.concat(o, ',') .. ']{' .. (p or c.img.src) .. '}'
end

-- Beschriftung "[Text]" → nur Nummer im Text, "Text" im Abbildungsverzeichnis
local function caption_inlines(cap, label)
  local t = utils.stringify(cap):gsub('^%s+', ''):gsub('%s+$', '')
  local out = List()
  if t:match('^%[.*%]$') then
    local inner = List({ table.unpack(trimmed(cap) and cap) })
    while inner[1] and inner[1].t == 'Space' do inner:remove(1) end
    local f, l = inner[1], inner[#inner]
    if f.t == 'Str' then inner[1] = pandoc.Str(f.text:sub(2)) end
    l = inner[#inner]
    if l.t == 'Str' then inner[#inner] = pandoc.Str(l.text:sub(1, -2)) end
    out:insert(rawi('{\\captionsetup{labelsep=none}\\caption['))
    out:extend(inner)
    out:insert(rawi(']{}\\label{' .. label .. '}}'))
  else
    out:insert(rawi('\\caption{'))
    out:extend(cap)
    out:insert(rawi('}\\label{' .. label .. '}'))
  end
  return out
end

-- "Beschriftung {#fig:eigenes-label}" → Beschriftung ohne Attribut + Label
-- (nötig, wenn dasselbe Bild mehrmals vorkommt)
local function split_label(cap)
  local inl = List({ table.unpack(cap) })
  while inl[#inl] and (inl[#inl].t == 'Space' or inl[#inl].t == 'SoftBreak') do inl:remove(#inl) end
  local last = inl[#inl]
  local id = last and last.t == 'Str' and last.text:match('^{#([^}%s]+)}$')
  if not id then return cap, nil end
  inl:remove(#inl)
  while inl[#inl] and inl[#inl].t == 'Space' do inl:remove(#inl) end
  return inl, id
end

local table_tabularx -- weiter unten definiert

local function figure_table(tbl, curdir, nexttable)
  local cols = figure_table_cols(tbl)
  local body = tbl.bodies[1] and tbl.bodies[1].body or {}
  if #body > 1 then warn('Abbildungs-Tabelle: nur die erste Zeile unter den Bildern wird verwendet') end
  local second = body[1] and body[1].cells or {}
  local labels = {}
  local function below(i)
    if not second[i] then return List() end
    local cap, id = split_label(plain_inlines(second[i]))
    labels[i] = id
    return cap
  end
  local function empty(i) return #trimmed(below(i)) == 0 end
  local consumed = false

  -- Einzelbild: normale Abbildung
  if #cols == 1 then
    local c = cols[1]
    local p = resolve(c.img.src, curdir, false)
    if not p then warn('Bild nicht gefunden: ' .. c.img.src) end
    if #c.opts > 0 or utils.stringify(below(1)):match('^%s*%[.*%]%s*$') then
      local inl = List({ rawi('\\begin{figure}\n\\centering\n' .. includegraphics(c, curdir,
        c.colw and string.format('%.3f\\linewidth', c.colw) or '\\linewidth') .. '\n') })
      if not empty(1) then inl:extend(caption_inlines(below(1), labels[1] or fig_id(c.img.src))) end
      inl:insert(rawi('\n\\end{figure}'))
      return { pandoc.Plain(inl) }, false
    end
    local im = pandoc.Image({}, p or c.img.src)
    if c.imgw then im.attributes.width = c.imgw
    elseif c.colw then im.attributes.width = string.format('%d%%', math.floor(c.colw * 100 + 0.5)) end
    if empty(1) then return { pandoc.Para({ im }) }, false end
    local cap = below(1)
    return { pandoc.Figure({ pandoc.Plain({ im }) }, { pandoc.Plain(cap) }, pandoc.Attr(labels[1] or fig_id(c.img.src))) }, false
  end

  -- Spaltenbreiten: angegebene fest, Rest teilt sich 94 % der Textbreite
  local fixed, free = 0, 0
  for _, c in ipairs(cols) do if c.colw then fixed = fixed + c.colw else free = free + 1 end end
  local share = free > 0 and math.max((0.94 - fixed) / free, 0.1) or 0
  for _, c in ipairs(cols) do c.w = c.colw or share end

  -- Einheiten bilden: Bildgruppen (leere Beschriftung rechts neben einer
  -- Beschriftung = gemeinsame Beschriftung), Textspalten, eingebettete Tabelle
  local units, has_text, has_table = {}, false, false
  for i, c in ipairs(cols) do
    local last = units[#units]
    if c.img and empty(i) and last and last.kind == 'img' and last.caption then
      table.insert(last.imgs, c); last.w = last.w + c.w
    elseif c.img then
      table.insert(units, { kind = 'img', imgs = { c }, w = c.w, caption = not empty(i) and below(i) or nil,
        label = labels[i] })
    elseif empty(i) and nexttable and not consumed then
      consumed = true; has_table = true
      table.insert(units, { kind = 'table', w = c.w, tbl = nexttable })
    else
      has_text = true
      table.insert(units, { kind = 'text', w = c.w, text = below(i) })
    end
  end

  local notes = List()
  local function text_inlines(text)
    text = pandoc.Inlines(text):walk({
      Note = function(n) notes:insert(n); return rawi('\\footnotemark') end,
    })
    local t, k = List(), 1   -- <br><br> = Absatz, <br> = Zeilenumbruch
    while k <= #text do
      if text[k].t == 'LineBreak' and text[k + 1] and text[k + 1].t == 'LineBreak' then
        t:insert(rawi('\\par ')); k = k + 2
      elseif text[k].t == 'LineBreak' then t:insert(rawi('\\newline ')); k = k + 1
      else t:insert(text[k]); k = k + 1 end
    end
    return t
  end
  local function images(u)
    local k = #u.imgs
    if k == 1 then return includegraphics(u.imgs[1], curdir, '\\linewidth') .. '\n' end
    local parts = {}
    for _, c in ipairs(u.imgs) do
      table.insert(parts, includegraphics(c, curdir, string.format('%.3f\\linewidth', 0.97 / k)))
    end
    return table.concat(parts, '%\n\\hfill\n') .. '\n'
  end
  local function mp(w, top) return '\\begin{minipage}[t]{' .. string.format('%.3f', w) .. '\\linewidth}' .. (top and '\\vspace{0pt}' or '') end
  local TEXTSTYLE = '\\normalfont\\normalsize\\ifdefined\\onehalfspacing\\onehalfspacing\\fi'
    .. '\\setlength{\\parskip}{0.5\\baselineskip}\\setlength{\\parindent}{0pt}\n'

  local top = has_text or has_table
  local inl = List({ rawi('\\begin{figure}' .. (top and '[H]' or '[ht]') .. '\n\\centering\n') })
  local nrows = 0
  if has_table then
    -- Tabelle neben Bildern auf Bildhöhe strecken: Bilder und Tabelle messen,
    -- fehlende Höhe gleichmäßig auf die Tabellenzeilen verteilen
    for _, u in ipairs(units) do
      if u.kind == 'table' then for _, bd in ipairs(u.tbl.bodies) do nrows = nrows + #bd.body end end
    end
    inl:insert(rawi('\\ifdefined\\obsfigbox\\else\\newsavebox{\\obsfigbox}\\newsavebox{\\obstabbox}'
      .. '\\newlength{\\obspad}\\newlength{\\obsfigh}\\fi\n\\setlength{\\obsfigh}{0pt}\n'))
    for _, u in ipairs(units) do
      if u.kind == 'img' then
        inl:insert(rawi('\\begin{lrbox}{\\obsfigbox}' .. mp(u.w, true) .. '\n' .. images(u) .. '\\end{minipage}\\end{lrbox}'
          .. '\\ifdim\\dimexpr\\ht\\obsfigbox+\\dp\\obsfigbox\\relax>\\obsfigh'
          .. '\\setlength{\\obsfigh}{\\dimexpr\\ht\\obsfigbox+\\dp\\obsfigbox\\relax}\\fi\n'))
      elseif u.kind == 'table' then
        inl:insert(rawi('\\begin{lrbox}{\\obstabbox}' .. mp(u.w, true) .. '\n'))
        inl:insert(table_tabularx(u.tbl))
        inl:insert(rawi('\n\\end{minipage}\\end{lrbox}\n'))
      end
    end
    inl:insert(rawi('\\setlength{\\obspad}{\\dimexpr(\\obsfigh-\\ht\\obstabbox-\\dp\\obstabbox)/'
      .. math.max(nrows, 1) .. '\\relax}\\ifdim\\obspad<0pt\\setlength{\\obspad}{0pt}\\fi\n'))
  end
  for n, u in ipairs(units) do
    if n > 1 then inl:insert(rawi('\\hfill\n')) end
    if u.kind == 'img' then
      inl:insert(rawi(mp(u.w, top) .. (has_table and '' or '\\centering') .. '\n' .. images(u)))
      if u.caption and not has_table then
        inl:extend(caption_inlines(u.caption, u.label or fig_id(u.imgs[1].img.src)))
      end
      inl:insert(rawi('\n\\end{minipage}'))
    elseif u.kind == 'table' then
      inl:insert(rawi(mp(u.w, true) .. '\n'))
      inl:insert(table_tabularx(u.tbl, '\\obspad'))
      inl:insert(rawi('\n\\end{minipage}'))
    else
      inl:insert(rawi(mp(u.w, true) .. TEXTSTYLE))
      inl:extend(text_inlines(u.text))
      inl:insert(rawi('\n\\end{minipage}'))
    end
  end
  if has_table then
    -- zweite Zeile: Beschriftungen auf gleicher Höhe
    inl:insert(rawi('\n\n\\par\\noindent\n\\captionsetup{position=bottom,format=hang,justification=raggedright,'
      .. 'singlelinecheck=false,labelfont=it}\n'))
    for n, u in ipairs(units) do
      if n > 1 then inl:insert(rawi('\\hfill\n')) end
      inl:insert(rawi(mp(u.w, true)))
      if u.kind == 'img' and u.caption then
        inl:extend(caption_inlines(u.caption, u.label or fig_id(u.imgs[1].img.src)))
      elseif u.kind == 'table' then
        local cap = List()
        for _, cb in ipairs(u.tbl.caption.long) do if cb.content then cap:extend(cb.content) end end
        -- KOMA "captions=tableheading": Abstand steht sonst unter statt über der Beschriftung
        inl:insert(rawi('\\vspace{\\abovecaptionskip}\\captionof{table}{'))
        inl:extend(cap)
        inl:insert(rawi('}' .. (u.tbl.identifier ~= '' and ('\\label{' .. u.tbl.identifier .. '}') or '')))
      end
      inl:insert(rawi('\n\\end{minipage}'))
    end
  end
  inl:insert(rawi('\n\\end{figure}'))
  local blocks = List({ pandoc.Plain(inl) })
  if #notes > 0 then
    local t = List({ rawi('\\addtocounter{footnote}{-' .. (#notes - 1) .. '}') })
    for i, n in ipairs(notes) do
      t:insert(rawi('\\footnotetext{'))
      for _, nb in ipairs(n.content) do if nb.content then t:extend(nb.content) end end
      t:insert(rawi('}'))
      if i < #notes then t:insert(rawi('\\stepcounter{footnote}')) end
    end
    blocks:insert(pandoc.Plain(t))
  end
  return blocks, consumed
end

------------------------------------------------------------------------
-- Tabellen im Linien-Stil (xltabular), wenn "tabellenstil: linien"
------------------------------------------------------------------------

local function cell_inlines(cell)
  local inl = List()
  for i, blk in ipairs(cell.contents) do
    if i > 1 then inl:insert(rawi('\\newline ')) end
    if blk.content then inl:extend(blk.content) end
  end
  return pandoc.Inlines(inl):walk({
    LineBreak = function() return rawi('\\newline ') end,
  })
end

local function row_inlines(row, header, gap)
  local inl = List()
  for i, cell in ipairs(row.cells) do
    if i > 1 then inl:insert(rawi(' & ')) end
    if header then inl:insert(rawi(i == 1 and '\\normalfont\\bfseries ' or '\\bfseries ')) end
    inl:extend(cell_inlines(cell))
    -- zusätzlicher Abstand unter jeder Zelle (wirkt auch bei mehrzeiligen Zellen)
    -- (+ Zeilen-Strut, den die Zelle ohnehin schon hat)
    if gap then inl:insert(rawi('\\rule[-\\dimexpr' .. gap .. '+\\arraystretch\\dp\\strutbox\\relax]{0pt}{0pt}')) end
  end
  inl:insert(rawi(' \\\\\n\\hline\n'))
  return inl
end

local function table_spec(tbl, unit, first_default)
  local n = #tbl.colspecs
  local first = tbl.classes:includes('upright') and '\\obstabcol' or '\\obstabfirst'
  local spec = '@{}'
  for i = 1, n do
    local w = tbl.colspecs[i][2]
    if i > 1 then spec = spec .. '!{\\obstabrule}' end
    local style = i == 1 and first or '\\obstabcol'
    if i < n and (type(w) == 'number' or i == 1) then
      if type(w) ~= 'number' then w = first_default or (n == 2 and 0.29 or 0.22) end
      spec = spec .. '>{' .. style .. '}p{' .. string.format('%.2f', w) .. unit .. '}'
    else
      spec = spec .. '>{' .. style .. '}X'
    end
  end
  return spec .. '@{}'
end

local function table_lines(tbl)
  local spec = table_spec(tbl, '\\textwidth')
  local inl = List({ rawi('\\obstabstart\n\\begin{xltabular}{\\textwidth}{' .. spec .. '}\n') })
  local head = tbl.head.rows
  for _, which in ipairs({ '\\endfirsthead\n', '\\endhead\n' }) do
    for _, r in ipairs(head) do
      inl:insert(rawi('\\obstabhead\n'))
      inl:extend(row_inlines(r, true))
    end
    inl:insert(rawi(which))
  end
  for _, body in ipairs(tbl.bodies) do
    for _, r in ipairs(body.body) do inl:extend(row_inlines(r, false)) end
  end
  local cap = List()
  for _, cb in ipairs(tbl.caption.long) do if cb.content then cap:extend(cb.content) end end
  if #cap > 0 then
    inl:insert(rawi('\\caption{'))
    inl:extend(cap)
    inl:insert(rawi('}'))
    if tbl.identifier ~= '' then inl:insert(rawi('\\label{' .. tbl.identifier .. '}')) end
    inl:insert(rawi('\\\\\n'))
  end
  inl:insert(rawi('\\end{xltabular}\n\\obstabend'))
  return pandoc.Plain(inl)
end

-- Tabelle in einer Abbildungs-Spalte (ohne Beschriftung, die kommt per \captionof)
table_tabularx = function(tbl, gap)
  local inl = List({ rawi('\\obstabstart\n\\begin{tabularx}{\\linewidth}{' .. table_spec(tbl, '\\linewidth', 0.28) .. '}\n') })
  for _, r in ipairs(tbl.head.rows) do
    inl:insert(rawi('\\obstabhead\n'))
    inl:extend(row_inlines(r, true))
  end
  for _, body in ipairs(tbl.bodies) do
    for _, r in ipairs(body.body) do inl:extend(row_inlines(r, false, gap)) end
  end
  inl:insert(rawi('\\end{tabularx}\n\\obstabend'))
  return pandoc.Span(inl)
end


local function shift_headers(blocks, delta)
  if delta == 0 then return blocks end
  return pandoc.Blocks(blocks):walk({
    Header = function(h)
      h.level = math.max(1, h.level + delta)
      return h
    end,
  })
end

-- Überschriften vergleichen ohne Groß-/Kleinschreibung und Satzzeichen (auch ’ – …)
local function secnorm(s)
  return (nfc(s):lower():gsub('\226\128[\128-\191]', ''):gsub('\226\129[\128-\175]', ''):gsub('[%s%p]', ''))
end

-- Abschnitt "#Überschrift" aus einer Notiz herauslösen (inkl. Überschrift)
local function extract_section(blocks, heading)
  local out, level = List(), nil
  for _, b in ipairs(blocks) do
    if level then
      if b.t == 'Header' and b.level <= level then break end
      out:insert(b)
    elseif b.t == 'Header' and secnorm(utils.stringify(b.content)) == secnorm(heading) then
      level = b.level
      out:insert(b)
    end
  end
  if not level then return nil end
  return shift_headers(out, 1 - level)
end

local function callout(b)
  if b.t ~= 'BlockQuote' or not b.content[1] or b.content[1].t ~= 'Para' then return nil end
  local first = b.content[1].content
  local typ = first[1] and first[1].t == 'Str' and first[1].text:match('^%[!([%w%-]+)%][+-]?$')
  if not typ then return nil end
  typ = typ:lower()
  if CALLOUT_HIDDEN[typ] then return {} end
  -- Titel = Rest der ersten Zeile
  local title, body, i = List(), List(), 2
  while first[i] and first[i].t ~= 'SoftBreak' and first[i].t ~= 'LineBreak' do
    title:insert(first[i]); i = i + 1
  end
  while title[1] and title[1].t == 'Space' do title:remove(1) end
  for k = i + 1, #first do body:insert(first[k]) end
  local blocks = List()
  if #body > 0 then blocks:insert(pandoc.Para(body)) end
  blocks:extend({ table.unpack(b.content, 2) })
  local title_tex = #title > 0 and inlines_latex(title)
    or (CALLOUT_TITLE[typ] or (typ:sub(1, 1):upper() .. typ:sub(2)))
  local family = CALLOUT_FAMILY[typ] or 'blue'
  local out = List({ raw('\\begin{obscallout}{' .. family .. '}{' .. title_tex .. '}') })
  out:extend(blocks)
  out:insert(raw('\\end{obscallout}'))
  return out
end

local DIRECTIVES = {
  anhang = '\\appendix', appendix = '\\appendix',
  seitenumbruch = '\\clearpage', pagebreak = '\\clearpage', newpage = '\\clearpage',
  leerseite = '\\cleardoublepage',
  abbildungsverzeichnis = '\\listoffigures', tabellenverzeichnis = '\\listoftables',
  glossar = '\\printnoidxglossaries', backmatter = '\\backmatter',
  listingverzeichnis = '\\lstlistoflistings',
}

local REFS_PLACED = false
local function refs_block(meta)
  REFS_PLACED = true
  local title = meta['literatur-titel'] and utils.stringify(meta['literatur-titel'])
    or 'Literaturverzeichnis'
  -- \addchap: unnummeriert, aber mit Eintrag im Inhaltsverzeichnis und
  -- richtiger Kopfzeile (KOMA-Script)
  return {
    raw('\\addchap{' .. inlines_latex({ pandoc.Str(title) }) .. '}\\label{sec:literatur}'),
    pandoc.Div({}, pandoc.Attr('refs')),
  }
end


------------------------------------------------------------------------
-- Code-Listings: Codeblock + ": Beschriftung {#lst:name}"
------------------------------------------------------------------------

local LST_LANG = { bash = 'bash', sh = 'bash', python = 'Python', c = 'C', cpp = 'C++',
  ['c++'] = 'C++', java = 'Java', xml = 'XML', html = 'HTML', sql = 'SQL', tex = 'TeX',
  latex = 'TeX', matlab = 'Matlab', ruby = 'Ruby', perl = 'Perl', php = 'PHP' }

local function code_caption(b)
  if not b or b.t ~= 'Para' or not b.content[1] or b.content[1].t ~= 'Str' or b.content[1].text ~= ':' then
    return nil
  end
  local inl = List({ table.unpack(b.content, 2) })
  while inl[1] and inl[1].t == 'Space' do inl:remove(1) end
  -- Attribute am Ende: {#id .klasse …}
  local text = utils.stringify(inl)
  local id, classes = '', {}
  local attr = text:match('(%b{})%s*$')
  if attr and attr:match('^{[#.]') then
    for tok in attr:sub(2, -2):gmatch('%S+') do
      if tok:sub(1, 1) == '#' then id = tok:sub(2) elseif tok:sub(1, 1) == '.' then table.insert(classes, tok:sub(2)) end
    end
    -- Attribut-Tokens am Ende entfernen
    local depth = 0
    while #inl > 0 do
      local x = table.remove(inl)
      if x.t == 'Str' and x.text:find('{') then break end
    end
    while inl[#inl] and inl[#inl].t == 'Space' do inl:remove(#inl) end
  end
  return inl, id, classes
end

-- Pandoc hängt ": Beschriftung" auch an die FOLGENDE Tabelle. Steht eine
-- lst:-Beschriftung zwischen Codeblock und Tabelle, gehört sie zum Codeblock.
local function fix_captions(blocks)
  local out, i = List(), 1
  while i <= #blocks do
    local b, n = blocks[i], blocks[i + 1]
    if b.t == 'CodeBlock' and n and n.t == 'Table' and n.identifier:match('^lst:') then
      local cap = List()
      for _, cb in ipairs(n.caption.long) do if cb.content then cap:extend(cb.content) end end
      local para = List({ pandoc.Str(':'), pandoc.Space() })
      para:extend(cap)
      para:extend({ pandoc.Space(), pandoc.Str('{#' .. n.identifier .. '}') })
      out:insert(b)
      out:insert(pandoc.Para(para))
      local tcap, tid, tcls = code_caption(blocks[i + 2])
      n.caption.long = pandoc.Blocks({ pandoc.Plain(tcap or {}) })
      n.identifier = tid or ''
      n.classes = tcls or {}
      out:insert(n)
      i = i + (tcap and 3 or 2)
    else
      out:insert(b); i = i + 1
    end
  end
  return out
end

local function lstlisting(b, cap, id)
  local o = {}
  local lang = b.classes[1] and LST_LANG[b.classes[1]:lower()]
  if lang then table.insert(o, 'language=' .. lang) end
  if cap and #cap > 0 then table.insert(o, 'caption={' .. inlines_latex(cap) .. '}') end
  if id and id ~= '' then table.insert(o, 'label={' .. id .. '}') end
  local opt = #o > 0 and ('[' .. table.concat(o, ',') .. ']') or ''
  return raw('\\begin{lstlisting}' .. opt .. '\n' .. b.text .. '\n\\end{lstlisting}')
end

local load_note -- forward

-- Wikilink am Ende einer Überschrift: "# Einleitung [[Notiz]]"
local function header_link(h)
  local last = h.content[#h.content]
  if last and last.t == 'Link' and last.classes:includes('wikilink')
     and not is_image_target(last.target) then
    return last
  end
end

local function process_blocks(blocks, file, stack, meta)
  local curdir = path.directory(file)
  local notename = path.filename(file):gsub('%.md$', ''):lower()
  local out, level = List(), 0

  local function embed(item)
    local target = item.target
    local name, section = target:match('^(.-)#(.*)$')
    name = name or target
    if is_image_target(name) then
      -- eingebettetes Bild
      local p = resolve(name, curdir, false)
      if not p then warn('Bild nicht gefunden: ' .. name) end
      local cap, size = split_size(item.caption)
      local alias = utils.stringify(cap)
      local im = pandoc.Image({}, p or name)
      if size then im.attributes.width = size end
      local w = alias:match('^(%d+)x?%d*$')
      if w then
        im.attributes.width = w .. 'px'
        out:insert(pandoc.Para({ im }))
      elseif alias ~= '' and alias ~= target then
        out:insert(pandoc.Figure({ pandoc.Plain({ im }) },
          { pandoc.Plain(cap) }, pandoc.Attr(fig_id(name))))
      else
        out:insert(pandoc.Para({ im }))
      end
      return
    end
    -- eingebettete Notiz
    local p = resolve(name, curdir, true)
    if not p then
      warn('Notiz nicht gefunden: ' .. name)
      out:insert(pandoc.Para({ pandoc.Strong({ pandoc.Str('[Fehlt: ' .. target .. ']') }) }))
    elseif stack[p] then
      warn('Zirkuläre Einbettung übersprungen: ' .. name)
    else
      local child = load_note(p, stack, meta)
      if section and section ~= '' then
        child = extract_section(child, section)
        if not child then
          warn('Abschnitt nicht gefunden: ' .. target)
          child = List()
        end
      end
      out:extend(shift_headers(child, level))
    end
  end

  blocks = fix_captions(blocks)
  local skip = {}
  for i, b in ipairs(blocks) do
    if skip[i] then goto continue end
    local items = embeds_of(b)
    local nxt = blocks[i + 1] and embeds_of(blocks[i + 1])
    if b.t == 'HorizontalRule' and nxt and not is_image_target(nxt[1].target) then
      -- "---" direkt vor einer Notiz-Einbettung: Gruppierung beenden,
      -- die folgende Notiz steht wieder auf oberster Ebene
      level = 0

    elseif b.t == 'Header' and header_link(b) then
      -- "## Titel [[Notiz]]": Überschrift aus main, Inhalt aus der Notiz
      level = b.level
      local link = header_link(b)
      local title = List({ table.unpack(b.content, 1, #b.content - 1) })
      while title[#title] and title[#title].t == 'Space' do title:remove() end
      local name, section = link.target:match('^(.-)#(.*)$')
      name = name or link.target
      local p = resolve(name, curdir, true)
      local child = List()
      if not p then
        warn('Notiz nicht gefunden: ' .. name)
        child:insert(pandoc.Para({ pandoc.Strong({ pandoc.Str('[Fehlt: ' .. link.target .. ']') }) }))
      elseif stack[p] then
        warn('Zirkuläre Einbettung übersprungen: ' .. name)
      else
        child = load_note(p, stack, meta)
        if section and section ~= '' then
          child = extract_section(child, section) or List()
        end
      end
      local delta = b.level
      if child[1] and child[1].t == 'Header' and child[1].level == 1 then
        -- eigene #-Überschrift der Notiz wird durch die aus main ersetzt
        local h1 = child:remove(1)
        if #title == 0 then title = h1.content end
        if b.identifier == '' then b.identifier = h1.identifier end
        delta = b.level - 1
      end
      if #title == 0 then title = List({ pandoc.Str(path.filename(name)) }) end
      b.content = title
      b.attributes['wl-note'] = notename
      b.attributes['wl-embed'] = path.filename(name):gsub('%.md$', ''):lower()
      out:insert(b)
      out:extend(shift_headers(child, delta))

    elseif b.t == 'Header' then
      level = b.level
      b.attributes['wl-note'] = notename
      out:insert(b)

    elseif b.t == 'Table' and figure_table_cols(b) then
      local nt = blocks[i + 1] and blocks[i + 1].t == 'Table'
        and not figure_table_cols(blocks[i + 1]) and blocks[i + 1] or nil
      local res, consumed = figure_table(b, curdir, nt)
      out:extend(res)
      if consumed then skip[i + 1] = true end

    elseif b.t == 'CodeBlock' and code_caption(blocks[i + 1]) then
      -- Codeblock + Zeile ": Beschriftung {#lst:…}"
      local cap, id = code_caption(blocks[i + 1])
      skip[i + 1] = true
      if meta.codestil and utils.stringify(meta.codestil) == 'listings' then
        out:insert(lstlisting(b, cap, id))
      else
        b.identifier = id
        out:insert(b)
      end

    elseif b.t == 'CodeBlock' and meta.codestil and utils.stringify(meta.codestil) == 'listings' then
      out:insert(lstlisting(b))

    elseif side_by_side(b) then
      out:insert(figure_row(side_by_side(b), curdir))

    elseif image_with_text(b) then
      local it = image_with_text(b)
      out:extend(figure_with_text(it.img, it.text, curdir))

    elseif items then
      for _, item in ipairs(items) do embed(item) end

    elseif b.t == 'RawBlock' and b.format == 'html' then
      local d = b.text:match('^<!%-%-%s*([%w%-]+)%s*%-%->$')
      d = d and d:lower()
      if d and DIRECTIVES[d] then
        out:insert(raw(DIRECTIVES[d]))
        if DIRECTIVES[d] == '\\appendix' then level = 0 end
      elseif d == 'literaturverzeichnis' or d == 'literatur' or d == 'bibliography' then
        out:extend(refs_block(meta))
        level = 0
      end
      -- alle anderen HTML-Kommentare entfallen

    elseif b.t == 'BlockQuote' and callout(b) then
      out:extend(callout(b))

    else
      out:insert(b)
    end
    ::continue::
  end

  -- Bildpfade in normaler Markdown-Syntax relativ zur Notiz auflösen
  return pandoc.Blocks(out):walk({
    Image = function(im)
      if im.src:match('^%a+://') or path.is_absolute(im.src) then return nil end
      local p = resolve(im.src, curdir, false)
      if p then im.src = p else warn('Bild nicht gefunden: ' .. im.src) end
      return im
    end,
  })
end

load_note = function(file, stack, meta)
  stack[file] = true
  local doc = pandoc.read(strip_comments(read_file(file)), FORMAT)
  local blocks = pandoc.Blocks(doc.blocks):walk(inline_filter)
  blocks = process_blocks(blocks, file, stack, meta)
  stack[file] = nil
  return blocks
end

------------------------------------------------------------------------
-- IDs vergeben und Wikilinks auflösen
------------------------------------------------------------------------

-- Überschriften vergleichen ohne Groß-/Kleinschreibung und Satzzeichen
-- (Obsidian lässt z. B. ":" in Überschrift-Links weg)
local function hkey(s)
  -- auch typografische Zeichen (’ “ ” – — …, U+2010–U+206F) ignorieren
  return (nfc(s):lower():gsub('\226\128[\128-\191]', ''):gsub('\226\129[\128-\175]', ''):gsub('[%s%p]', ''))
end

local function finalize(blocks)
  local used, by_note, by_heading = {}, {}, {}
  blocks = blocks:walk({
    Header = function(h)
      if h.identifier == '' then
        local base = 'sec:' .. slug(utils.stringify(h.content))
        local id, n = base, 1
        while used[id] do n = n + 1; id = base .. '-' .. n end
        h.identifier = id
      end
      used[h.identifier] = true
      local embed = h.attributes['wl-embed']
      if embed then
        by_note[embed] = by_note[embed] or h.identifier
        h.attributes['wl-embed'] = nil
      end
      local note = h.attributes['wl-note']
      if note then
        by_note[note] = by_note[note] or h.identifier
        by_heading[note .. '#' .. hkey(utils.stringify(h.content))] = h.identifier
        h.attributes['wl-note'] = nil
      end
      return h
    end,
  })
  return blocks:walk({
    Link = function(el)
      local note = el.attributes['wl-note']
      if not note then return nil end
      local heading = el.attributes['wl-heading']
      local id
      if heading ~= '' then id = by_heading[note .. '#' .. hkey(heading)] else id = by_note[note] end
      if not id then -- nicht im Dokument: Alias als Text, sonst "??" wie in LaTeX
        warn('Verweisziel ist (noch) nicht im Dokument: ' .. el.target)
        if el.attributes['wl-alias'] == '1' then return el.content end
        return pandoc.Strong({ pandoc.Str('??') })
      end
      if el.attributes['wl-alias'] == '1' then
        return pandoc.Link(el.content, '#' .. id)
      end
      return rawi('\\cref{' .. id .. '}')
    end,
  })
end

------------------------------------------------------------------------
-- Metadaten: "[[Notiz]]" → Inhalt der Notiz
------------------------------------------------------------------------

local function meta_wikilink(v)
  if type(v) ~= 'table' then return nil end
  local t = utils.type(v)
  if t == 'Inlines' or t == 'MetaInlines' then
    local found, other = nil, false
    for _, x in ipairs(v) do
      if x.t == 'Link' and x.classes:includes('wikilink') then found = x.target
      elseif x.t ~= 'Space' then other = true end
    end
    if found and not other then return found end
  end
  return nil
end

local function resolve_meta(meta, file)
  local curdir = path.directory(file)
  -- Glossar
  local g = meta.glossar or meta.glossary
  if g then
    local target = meta_wikilink(g) or utils.stringify(g)
    local p = resolve(target, curdir, true)
    if p then
      GLOSSARY.note = path.filename(p):gsub('%.md$', ''):lower()
      load_glossary(p)
      meta['glossar-definitionen'] = pandoc.MetaBlocks({ raw(table.concat(GLOSSARY.defs, '\n')) })
      meta['hat-glossar'] = GLOSSARY.has_gls
      meta['hat-akronyme'] = GLOSSARY.has_acr
    else
      warn('Glossar-Notiz nicht gefunden: ' .. target)
    end
    meta.glossar, meta.glossary = nil, nil
  end
  -- andere Felder mit [[Notiz]]
  for k, v in pairs(meta) do
    local target = k ~= 'vorlage' and meta_wikilink(v)
    if target and is_image_target(target) then
      -- Bild (z. B. logo: "[[ohm-eduArt-logo.png]]") → Pfad für das Template
      local p = resolve(target, curdir, false)
      if p then
        meta[k] = pandoc.MetaInlines({ rawi(p) })
      else
        warn('Bild für Feld "' .. k .. '" nicht gefunden: ' .. target)
        meta[k] = nil
      end
    elseif target then
      local p = resolve(target, curdir, true)
      if p then
        local blocks = load_note(p, { [file] = true }, meta)
        if blocks[1] and blocks[1].t == 'Header' and blocks[1].level == 1 then
          blocks:remove(1)
        end
        meta[k] = pandoc.MetaBlocks(finalize(blocks))
      else
        warn('Notiz für Feld "' .. k .. '" nicht gefunden: ' .. target)
      end
    end
  end
  -- Pfad zu den Vorlagen-Dateien (Logo usw.) für das LaTeX-Template
  local here = path.directory(PANDOC_SCRIPT_FILE)
  meta['vorlagen-pfad'] = pandoc.MetaInlines({ rawi(here) })
end

------------------------------------------------------------------------
-- Standardwerte (gelten, wenn in main.md nichts anderes steht)
------------------------------------------------------------------------

local function apply_defaults(meta)
  local function default(k, v) if meta[k] == nil then meta[k] = v end end
  default('lang', 'de-DE')
  default('toc', true)
  default('toc-depth', '2')
  default('link-citations', true)
  -- Zitierstil: "ieee", "din-1505-2", "apa" oder eigener Pfad
  local csldir = path.join({ path.directory(PANDOC_SCRIPT_FILE), 'csl' })
  local csl = meta.csl and utils.stringify(meta.csl) or 'ieee'
  if not file_exists(path.join({ MAINDIR, csl })) then
    local name = csl:gsub('^csl/', ''):gsub('%.csl$', '')
    local p = path.join({ csldir, name .. '.csl' })
    if file_exists(p) then csl = p else warn('Zitierstil nicht gefunden: ' .. csl) end
  end
  meta.csl = csl
end

------------------------------------------------------------------------
-- Einstieg
------------------------------------------------------------------------

function Reader(input, opts)
  local src = input[1]
  local file = src.name
  if not path.is_absolute(file) then
    file = path.normalize(path.join({ system.get_working_directory(), file }))
  end
  MAINDIR = path.directory(file)
  MAINNAME = path.filename(file)
  VAULT = find_vault(MAINDIR)
  index_dir(VAULT)

  local text = strip_comments(tostring(input))
  local doc = pandoc.read(text, FORMAT, opts)
  resolve_meta(doc.meta, file)
  apply_defaults(doc.meta)

  local blocks = pandoc.Blocks(doc.blocks):walk(inline_filter)
  blocks = process_blocks(blocks, file, { [file] = true }, doc.meta)
  if not REFS_PLACED and doc.meta.bibliography then
    blocks:extend(refs_block(doc.meta))
  end
  doc.blocks = finalize(blocks)
  if doc.meta.tabellenstil and utils.stringify(doc.meta.tabellenstil) == 'linien' then
    doc.blocks = doc.blocks:walk({ Table = table_lines })
  end
  return doc
end
