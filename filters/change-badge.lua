--[[
change-badge.lua: render ::: {.change} blocks as "Updated in <version>" change notes.

  ::: {.change #C1226-04 type="data" from="0926" anchor="model-development"}
  One or two sentences: what changed and the effect on results.
  :::

  #C1226-04  change ID (must match the Annex B entry)
  type       method | data   (clarifications and editorial fixes get no badge)
  from       code of the previous version, e.g. 0926
  anchor     section ID in the previous version (defaults to the enclosing
             section's ID, which is stable because IDs are explicit)

HTML: expandable pill with the note and a link to the same section in the
previous version. Typst/PDF: a marked note. Other formats: the note as-is.

  ::: {.version-note}
  CLEER-Text-{version} updates [CLEER-Text-{previous}](/CLEER-Tech-Report/{previous}/) ({previous-date}). ...
  :::

The note at the top of the web version that explains the badges. {version} is
this version's code; {previous} and {previous-date} (e.g. "September 2026")
are the next-older entry in versions.json. HTML only, shown open; dropped in
other formats and when there is no earlier version.
]]

local current = "?"

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function typst_esc(s)
  return (s:gsub("([#%[%]\\])", "\\%1"))
end

local function badge(div, section_id)
  local id = div.identifier
  local kind = (div.attributes["type"] or "change"):lower()
  local from = div.attributes["from"] or ""
  local anchor = div.attributes["anchor"] or section_id or ""
  local KIND_LABELS = { data = "New data", method = "Method change",
                        clarification = "Clarification", editorial = "Editorial" }
  local kind_label = KIND_LABELS[kind] or (kind:sub(1, 1):upper() .. kind:sub(2))
  local record_anchor = "b.2-changes-in-cleer-text-" .. current

  if quarto.doc.is_format("html") then
    local prev = ""
    if from ~= "" then
      local href = "/CLEER-Tech-Report/" .. from .. "/" .. (anchor ~= "" and ("#" .. anchor) or "")
      prev = '<a class="saig-change-prev" href="' .. esc(href) .. '">See this section in CLEER-Text-'
        .. esc(from) .. '</a>'
    end
    local record = ""
    if id ~= "" then
      record = '<a class="saig-change-record" href="#' .. esc(record_anchor) .. '">Change record ' .. esc(id) .. ' in Annex B</a>'
    end
    local open = pandoc.RawBlock("html",
      '<div class="saig-change saig-change-' .. esc(kind) .. '"' ..
      (id ~= "" and (' id="' .. esc(id) .. '"') or "") .. '><details>' ..
      '<summary><span class="saig-change-pill">Updated in ' .. esc(current) .. '</span>' ..
      '<span class="saig-change-type">' .. esc(kind_label) .. '</span></summary>' ..
      '<div class="saig-change-body">')
    local close = pandoc.RawBlock("html",
      '<div class="saig-change-foot">' .. record .. prev .. '</div></div></details></div>')
    local out = pandoc.List({ open })
    out:extend(div.content)
    out:insert(close)
    return out
  elseif quarto.doc.is_format("typst") then
    local foot = {}
    if id ~= "" then table.insert(foot, "Change record " .. id .. " in Annex B") end
    if from ~= "" then table.insert(foot, "Previous version: CLEER-Text-" .. from) end
    local pill = function(txt, fill, ink, stroke)
      return '#box(fill: ' .. fill .. ', stroke: ' .. stroke .. ', radius: 8pt, inset: (x: 6pt, y: 2.5pt))[' ..
        '#text(font: "Inter", size: 6.8pt, weight: "bold", tracking: 0.4pt, fill: ' .. ink .. ')[' .. typst_esc(txt) .. ']]'
    end
    local open = pandoc.RawBlock("typst",
      '#block(width: 100%, breakable: false, radius: 6pt, inset: (x: 10pt, top: 7pt, bottom: 8pt), ' ..
      'stroke: 0.6pt + rgb("#E3C9B5"), fill: rgb("#FBF6F0"))[' ..
      pill(("Updated in " .. current):upper(), 'rgb("#B8663B")', 'white', 'none') .. ' ' ..
      pill(kind_label:upper(), 'white', 'rgb("#2B6572")', '0.6pt + rgb("#2B6572")') ..
      '\n#v(2pt)\n#set text(size: 9.5pt)\n')
    local out = pandoc.List({ open })
    out:extend(div.content)
    if #foot > 0 then
      out:insert(pandoc.RawBlock("typst",
        '#text(font: "Inter", size: 7pt, fill: rgb("#5D7076"))[' ..
        table.concat((function() local t = {} for _, f in ipairs(foot) do table.insert(t, typst_esc(f)) end return t end)(), ' #h(16pt) ') .. ']'))
    end
    out:insert(pandoc.RawBlock("typst", "]"))
    return out
  end
  return div.content
end

local MONTHS = { "January", "February", "March", "April", "May", "June", "July",
                 "August", "September", "October", "November", "December" }

-- The version listed after `code` in versions.json (newest first): code and "Month YYYY".
local function previous_version(code)
  local dir = (quarto.project and quarto.project.directory) or "."
  local fh = io.open(dir .. "/versions.json", "r")
  if not fh then return nil end
  local text = fh:read("a")
  fh:close()
  local list = text:match('"versions"%s*:%s*(%b[])') or ""
  local seen = false
  for entry in list:gmatch("%b{}") do
    local c = entry:match('"code"%s*:%s*"([^"]+)"')
    if c and seen then
      local y, m = entry:match('"date"%s*:%s*"(%d%d%d%d)%-(%d%d)')
      return c, (y and (MONTHS[tonumber(m)] .. " " .. y) or "")
    end
    if c == code then seen = true end
  end
  return nil
end

local function version_note(div)
  if not quarto.doc.is_format("html") then return {} end
  local prev, prev_date = previous_version(current)
  if not prev then return {} end
  local function fill(s)
    return (s:gsub("{version}", current):gsub("{previous%-date}", prev_date):gsub("{previous}", prev))
  end
  local content = pandoc.Div(div.content):walk({
    Str = function(s) s.text = fill(s.text); return s end,
    Link = function(l)
      local t = fill(l.target:gsub("%%7[Bb]", "{"):gsub("%%7[Dd]", "}"))
      if t:sub(1, 1) == "/" then
        -- Site path: emitted as raw HTML so Quarto does not rewrite it as a project file.
        return pandoc.RawInline("html", '<a href="' .. esc(t) .. '">' .. esc(pandoc.utils.stringify(l.content)) .. '</a>')
      end
      l.target = t
      return l
    end,
  }).content
  local out = pandoc.List({ pandoc.RawBlock("html",
    '<div class="saig-change saig-change-note"><details open>' ..
    '<summary><span class="saig-change-pill">Updated in ' .. esc(current) .. '</span>' ..
    '<span class="saig-change-type">About this version</span></summary>' ..
    '<div class="saig-change-body">') })
  out:extend(content)
  out:insert(pandoc.RawBlock("html", '</div></details></div>'))
  return out
end

function Pandoc(doc)
  local v = doc.meta.report and doc.meta.report.version
  if v then
    current = pandoc.utils.stringify(v):gsub("^CLEER%-Text%-", "")
  end

  -- Walk top-level blocks, remembering the most recent heading ID so that a
  -- badge without an explicit anchor links to its own section.
  local section_id = nil
  local function walk(blocks)
    local out = pandoc.List()
    for _, b in ipairs(blocks) do
      if b.t == "Header" then
        section_id = b.identifier
        out:insert(b)
      elseif b.t == "Div" and b.classes:includes("version-note") then
        out:extend(version_note(b))
      elseif b.t == "Div" and b.classes:includes("change") then
        out:extend(badge(b, section_id))
      elseif b.t == "Div" then
        b.content = walk(b.content)
        out:insert(b)
      else
        out:insert(b)
      end
    end
    return out
  end
  doc.blocks = walk(doc.blocks)
  return doc
end
