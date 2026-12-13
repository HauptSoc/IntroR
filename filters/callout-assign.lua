-- Custom callout ::: {.callout-assign} for student assignments (Aufgaben).
-- Renders as a Quarto note callout; the :notebook: emoji is placed at the
-- start of the header (top-left corner). An optional leading header in the
-- div becomes the title, otherwise "Aufgabe" is used.

function Div(el)
  if not el.classes:includes("callout-assign") then
    return nil
  end

  local content = el.content
  local title = pandoc.Inlines({ pandoc.Str("Aufgabe") })

  if content[1] and content[1].t == "Header" then
    title = content[1].content
    content:remove(1)
  end

  local emoji = pandoc.Span({ pandoc.Str("\u{1F4D3}") }, pandoc.Attr("", {"emoji"}, {{"data-emoji", "notebook"}}))
  local header = pandoc.Inlines({ emoji, pandoc.Space() })
  header:extend(title)

  return quarto.Callout({
    type = "note",
    title = header,
    icon = false,
    content = content,
  })
end
