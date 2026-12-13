-- Local Quarto shortcode extension compatible with `glossary:` in _quarto.yml
-- and `{{< glossary "term" >}}` / `{{< glossary "term" display="Label" >}}`.

local cache = nil

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function html_escape(s)
  s = s:gsub("&", "&amp;")
  s = s:gsub("<", "&lt;")
  s = s:gsub(">", "&gt;")
  s = s:gsub('"', "&quot;")
  return s
end

local function unquote(s)
  s = trim(s)
  if (#s >= 2 and s:sub(1, 1) == '"' and s:sub(-1) == '"') then
    s = s:sub(2, -2):gsub('\\"', '"'):gsub("\\\\", "\\")
  elseif (#s >= 2 and s:sub(1, 1) == "'" and s:sub(-1) == "'") then
    s = s:sub(2, -2):gsub("''", "'")
  end
  return s
end

local function open_glossary(path)
  local candidates = {}
  if quarto and quarto.project and quarto.project.directory then
    table.insert(candidates, quarto.project.directory .. "/" .. path)
  end
  table.insert(candidates, path)
  table.insert(candidates, "../" .. path)
  table.insert(candidates, "../../" .. path)
  table.insert(candidates, "../../../" .. path)
  for _, p in ipairs(candidates) do
    local f = io.open(p, "r")
    if f then
      return f
    end
  end
  return nil
end

local function load_glossary(path)
  if cache ~= nil then
    return cache
  end
  cache = {}
  local file = open_glossary(path)
  if not file then
    return cache
  end
  for line in file:lines() do
    local clean = trim(line)
    if clean ~= "" and clean:sub(1, 1) ~= "#" then
      local key, val = line:match("^([^:]+):%s*(.+)$")
      if key and val then
        key = unquote(key)
        val = unquote(val)
        cache[key:lower()] = { term = key, def = val }
      end
    end
  end
  file:close()
  return cache
end

local function meta_string(val, default)
  if val == nil then
    return default
  end
  local s = pandoc.utils.stringify(val)
  if s == "" then
    return default
  end
  return s
end

return {
  ["glossary"] = function(args, kwargs, meta)
    local term = ""
    if #args >= 1 then
      term = pandoc.utils.stringify(args[1])
    elseif kwargs["term"] then
      term = pandoc.utils.stringify(kwargs["term"])
    end
    if term == "" then
      return pandoc.Null()
    end

    local display = term
    if kwargs["display"] then
      local d = pandoc.utils.stringify(kwargs["display"])
      if d ~= "" then
        display = d
      end
    end

    local path = "glossary.yml"
    if meta and meta["glossary"] and meta["glossary"]["path"] then
      path = meta_string(meta["glossary"]["path"], "glossary.yml")
    end

    local entries = load_glossary(path)
    local entry = entries[term:lower()]
    local def = nil
    if kwargs["def"] then
      local custom_def = pandoc.utils.stringify(kwargs["def"])
      if custom_def ~= "" then
        def = custom_def
      end
    end
    if def == nil and entry ~= nil then
      def = entry.def
    end

    if def == nil then
      return pandoc.Span(pandoc.Str(display), pandoc.Attr("", { "glossary", "glossary-missing" }))
    end

    local html = string.format(
      '<button type="button" class="glossary" aria-expanded="false" data-glossary-term="%s">%s<span class="def" role="note" hidden>%s</span></button>',
      html_escape(entry and entry.term or term),
      html_escape(display),
      html_escape(def)
    )
    return pandoc.RawInline("html", html)
  end
}
