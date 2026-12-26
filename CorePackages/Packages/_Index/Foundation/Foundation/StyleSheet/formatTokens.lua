local Foundation = script:FindFirstAncestor("Foundation")

local colorScopeKeepPrefix = require(script.Parent.colorScopeKeepPrefix)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(script.Parent.Rules.Types)

local function pascalToKebab(text: string)
	text = text:gsub("_", "-")

	local text2 = string.gsub(text, "(%u)", function(text)
		return "-" .. text:lower()
	end)

	if text2:sub(1, 1) == "-" then
		text2 = text2:sub(2, #text2)
	end

	return text2
end

local function formatTokens(p)
	local colors = {}
	local variants = {}
	local strokes = {}
	local gaps = {}
	local radii = {}
	local sizes = {}
	local typography = {}
	local paddings = {}
	local margins = {}
	local gutters = {}
	local v = {
		colors = colors,
		variants = variants,
		strokes = strokes,
		gaps = gaps,
		radii = radii,
		sizes = sizes,
		typography = typography,
		paddings = paddings,
		margins = margins,
		gutters = gutters,
	}

	if p == nil or next(p) == nil then
		return v
	end

	for k, variant in pairs(p.Color) do
		if variant.Background then
			variants[pascalToKebab(k)] = variant
		else
			colors[k] = {}
			for k2, v2 in variant do
				local text = if colorScopeKeepPrefix[k] then k .. k2 else k2
				colors[k][pascalToKebab(text)] = v2
			end
		end
	end

	for k, v2 in pairs(p.Inverse) do
		if k == "Content" then
			for k2, v3 in v2 do
				local text = if colorScopeKeepPrefix[k] then k .. k2 else k2
				colors[k][`inverse-{pascalToKebab(text)}`] = v3
			end
		end
	end

	for k, size in pairs(p.Stroke) do
		table.insert(strokes, { name = pascalToKebab(k), size = size })
	end

	table.insert(strokes, { name = "none", size = 0 })

	table.sort(strokes, function(a, b)
		return a.size < b.size
	end)

	for text, offset in pairs(p.Gap) do
		table.insert(gaps, { name = string.lower(text), size = UDim.new(0, offset) })
	end

	table.sort(gaps, function(a, b)
		return a.size.Offset < b.size.Offset
	end)

	for text, offset in pairs(p.Radius) do
		table.insert(radii, { name = string.lower(text), size = UDim.new(0, offset) })
	end

	table.sort(radii, function(a, b)
		return a.size.Offset < b.size.Offset
	end)

	for text, offset in pairs(p.Size) do
		local text2 = string.split(text, "_")[2]
		table.insert(sizes, { name = pascalToKebab(text2), size = UDim.new(0, offset) })
	end

	table.insert(sizes, { name = "full", size = UDim.new(1, 0) })

	table.sort(sizes, function(a, b)
		return a.size.Offset < b.size.Offset
	end)

	for k, v2 in pairs(p.Typography) do
		typography[pascalToKebab(k)] = {
			Font = v2.Font,
			TextSize = v2.FontSize,
			LineHeight = v2.LineHeight,
		}
	end

	for text, offset in pairs(p.Padding) do
		table.insert(paddings, { name = string.lower(text), size = UDim.new(0, offset) })
	end

	table.sort(paddings, function(a, b)
		return a.size.Offset < b.size.Offset
	end)

	for text, offset in pairs(p.Margin) do
		table.insert(margins, { name = string.lower(text), size = UDim.new(0, offset) })
	end

	table.sort(margins, function(a, b)
		return a.size.Offset < b.size.Offset
	end)

	for text, offset in pairs(p.Gutter) do
		table.insert(gutters, { name = string.lower(text), size = UDim.new(0, offset) })
	end

	table.sort(gutters, function(a, b)
		return a.size.Offset < b.size.Offset
	end)

	return v
end

return formatTokens