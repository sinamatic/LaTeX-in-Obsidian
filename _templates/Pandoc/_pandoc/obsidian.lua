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
        local key = name:lower()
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

local GLOSSARY = { note = nil, keys = {}, defs = {}, has_gls = false, has_acr = false }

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
    local key = slug(short or term)
    GLOSSARY.keys[term:lower()] = key
    if short then GLOSSARY.keys[short:lower()] = key end
    local desc = ''
    if desc_blocks[1] and (desc_blocks[1].t == 'Para' or desc_blocks[1].t == 'Plain') then
      desc = inlines_latex(desc_blocks[1].content)
    end
    if short then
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
  Link = function(el)
    local target = wikilink_target(el)
    if not target then return nil end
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
      if text == target or text:lower() == heading:lower() then
        return rawi('\\gls{' .. key .. '}')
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

  Str = function(el)
    -- Obsidian-Tags (#tag) entfernen
    if el.text:match('^#[%a_][%w_/%-]*$') then return {} end
  end,

  Inlines = function(inlines)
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

local function shift_headers(blocks, delta)
  if delta == 0 then return blocks end
  return pandoc.Blocks(blocks):walk({
    Header = function(h)
      h.level = math.max(1, h.level + delta)
      return h
    end,
  })
end

-- Abschnitt "#Überschrift" aus einer Notiz herauslösen (inkl. Überschrift)
local function extract_section(blocks, heading)
  local out, level = List(), nil
  for _, b in ipairs(blocks) do
    if level then
      if b.t == 'Header' and b.level <= level then break end
      out:insert(b)
    elseif b.t == 'Header' and utils.stringify(b.content):lower() == heading:lower() then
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
}

local REFS_PLACED = false
local function refs_block(meta)
  REFS_PLACED = true
  local title = meta['literatur-titel'] and utils.stringify(meta['literatur-titel'])
    or 'Literaturverzeichnis'
  return {
    pandoc.Header(1, title, pandoc.Attr('sec:literatur', { 'unnumbered' })),
    pandoc.Div({}, pandoc.Attr('refs')),
  }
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
      local alias = utils.stringify(item.caption)
      local im = pandoc.Image({}, p or name)
      local w = alias:match('^(%d+)x?%d*$')
      if w then
        im.attributes.width = w .. 'px'
        out:insert(pandoc.Para({ im }))
      elseif alias ~= '' and alias ~= target then
        local id = 'fig:' .. slug(path.split_extension(path.filename(name)))
        out:insert(pandoc.Figure({ pandoc.Plain({ im }) },
          { pandoc.Plain(item.caption) }, pandoc.Attr(id)))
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

  for i, b in ipairs(blocks) do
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
        by_heading[note .. '#' .. utils.stringify(h.content):lower()] = h.identifier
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
      local id = heading ~= '' and by_heading[note .. '#' .. heading] or by_note[note]
      if not id then return el.content end -- nicht im Dokument → nur Text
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
  return doc
end
