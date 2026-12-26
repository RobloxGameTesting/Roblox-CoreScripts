local Foundation = script:FindFirstAncestor("Foundation")
local Logger = require(Foundation.Utility.Logger)
local Types = require(Foundation.Components.Types)

local function isColorStyle(p): boolean -- 4 equivalent calls inferred from this helper
	return type(p) == "table"
		and p.Color3 ~= nil
		and typeof(p.Color3) == "Color3"
		and p.Transparency ~= nil
		and typeof(p.Transparency) == "number"
end

local function getRoundedNumber(value: number): number -- 3 equivalent calls inferred from this helper
	return math.round(value * 1000) / 1000
end

local function getRGBAValues(color: Color3, p: number?) -- 5 equivalent calls inferred from this helper
	local rounded = math.round(color.R * 255)
	local rounded2 = math.round(color.G * 255)
	local rounded3 = math.round(color.B * 255)
	if p then
		return rounded, rounded2, rounded3, getRoundedNumber(1 - p) -- inferred equivalent call
	end
	return rounded, rounded2, rounded3
end

local function formatColorPreviewHTML(color: Color3, p: number?): string -- 2 equivalent calls inferred from this helper
	local rgbaValues, v, v2, v3 = getRGBAValues(color, p) -- inferred equivalent call
	return `<span class="color-preview" style="background-color: rgba({rgbaValues},{v},{v2},{v3 or 1});"></span>`
end

local function formatTokenValue(value): string
	if typeof(value) == "Color3" then
		local rgbaValues, v, v2 = getRGBAValues(value) -- inferred equivalent call
		return `rgb({rgbaValues}, {v}, {v2})`
	elseif typeof(value) == "number" then
		return tostring(getRoundedNumber(value)) -- inferred equivalent call
	elseif isColorStyle(value) then -- inferred equivalent call
		local rgbaValues, v, v2, v3 = getRGBAValues(value.Color3, value.Transparency) -- inferred equivalent call
		return `rgba({rgbaValues}, {v}, {v2}, {v3})`
	end
	return tostring(value)
end

local function formatTokenValueHTML(value): string
	if typeof(value) == "Color3" then
		local rgbaValues, v, v2 = getRGBAValues(value) -- inferred equivalent call
		local formatted = formatColorPreviewHTML(value) -- inferred equivalent call
		return `<span class="color">{formatted} rgb({rgbaValues}, {v}, {v2})</span>`
	elseif typeof(value) == "number" then
		return tostring(getRoundedNumber(value)) -- inferred equivalent call
	elseif isColorStyle(value) then -- inferred equivalent call
		local rgbaValues, v, v2, v3 = getRGBAValues(value.Color3, value.Transparency) -- inferred equivalent call
		local formatted = formatColorPreviewHTML(value.Color3, value.Transparency) -- inferred equivalent call
		return `<span class="color">{formatted} rgba({rgbaValues}, {v}, {v2}, {v3})</span>`
	end
	return tostring(value)
end

local function collectTokens(items, category: string, p: string?, flag: boolean?)
	local tokens = {}

	for key, item in items do
		local fullPath = if p then `{p}.{key}` else key

		if type(item) == "table" and not (getmetatable(item) or flag and isColorStyle(item)) then -- inferred equivalent call
			local tokens2 = collectTokens(item, category, fullPath, flag)
			for _, token in tokens2 do
				table.insert(tokens, token)
			end
		else
			table.insert(tokens, {
				key = key,
				value = item,
				category = category,
				fullPath = fullPath,
			})
		end
	end

	return tokens
end

local function collectTokensWithSubcategories(items, category: string, text: string?, flag: boolean?)
	local tokensWithSubcategories = {}

	for key, item in items do
		local fullPath = if text then `{text}.{key}` else key

		if type(item) == "table" then
			if flag and isColorStyle(item) then -- inferred equivalent call
				local key2 = if text then text:split(".")[1] else "Default"
				if not tokensWithSubcategories[key2] then
					tokensWithSubcategories[key2] = {}
				end
				table.insert(tokensWithSubcategories[key2], {
					key = key,
					value = item,
					category = category,
					fullPath = fullPath,
				})
			elseif text then
				local tokens = collectTokens(item, category, fullPath, flag)
				local key2 = text:split(".")[1]
				if not tokensWithSubcategories[key2] then
					tokensWithSubcategories[key2] = {}
				end
				for _, token in tokens do
					table.insert(tokensWithSubcategories[key2], token)
				end
			else
				local tokens = collectTokens(item, category, key, flag)
				if #tokens > 0 then
					tokensWithSubcategories[key] = tokens
				end
			end
		else
			local key2 = if text then text:split(".")[1] else "Default"
			if not tokensWithSubcategories[key2] then
				tokensWithSubcategories[key2] = {}
			end
			table.insert(tokensWithSubcategories[key2], {
				key = key,
				value = item,
				category = category,
				fullPath = fullPath,
			})
		end
	end

	return tokensWithSubcategories
end

local function hasSubcategories(items): boolean
	for _, item in items do
		if type(item) == "table" then
			local found = false

			for _, value in item do
				if type(value) == "table" or typeof(value) == "Color3" or typeof(value) == "number" then
					found = true
					break
				end
			end
			if found then
				return true
			end
		end
	end
	return false
end

local function sortTokens(text: string, text2: string, flag: boolean?): boolean
	if text:find("(%u%a+)_(%d+)%.?(%u?%w*)") and text2:find("(%u%a+)_(%d+)%.?(%u?%w*)") then
		local match, match2, match3 = text:match("(%u%a+)_(%d+)%.?(%u?%w*)")
		local match4, match5, match6 = text2:match("(%u%a+)_(%d+)%.?(%u?%w*)")
		if match == match4 then
			if match2 == match5 then
				return match3 < match6
			end
			return tonumber(match2) < tonumber(match5)
		end
		return text < text2
	end

	if flag then
		local match = text:match("| (%-?[%d.]+) |$")
		local match2 = text2:match("| (%-?[%d.]+) |$")
		return tonumber(match) < tonumber(match2)
	end

	return text < text2
end

local orderedTokenCategories = {
	"Color",
	"Stroke",
	"Size",
	"Radius",
	"Padding",
	"Margin",
	"Gap",
	"Typography",
	"FontSize",
	"FontWeight",
	"LineHeight",
	"Ease",
	"Time",
	"Inverse",
	"DarkMode",
	"LightMode",
	"Config",
}

local function getTokenValue(p, text: string)
	local v = p
	for _, key in string.split(text, ".") do
		if v == nil or type(v) ~= "table" then
			return nil
		end
		v = v[key]
	end
	return v
end

local function setTokenValue(p, text: string, value)
	local parts = string.split(text, ".")
	local v = p
	for i = 1, #parts - 1 do
		local part = parts[i]
		if v[part] == nil then
			return
		end
		v = v[part]
	end

	local part = parts[#parts]
	if v and part then
		v[part] = value
	end
end

local function tokenOverrideValuesCompatible(tokenValue, tokenOverrideSource): boolean
	if tokenValue == nil or tokenOverrideSource == nil then
		return false
	end
	if type(tokenValue) ~= "table" or type(tokenOverrideSource) ~= "table" then
		return typeof(tokenValue) == typeof(tokenOverrideSource)
	end
	for k, tokenValue2 in tokenValue do
		if not tokenOverrideValuesCompatible(tokenValue2, tokenOverrideSource[k]) then
			return false
		end
	end
	for k in tokenOverrideSource do
		if tokenValue[k] == nil then
			return false
		end
	end
	return true
end

local function resolveTokenOverrideSource(p, value) -- 1 equivalent call inferred from this helper
	if type(value) == "string" then
		local tokenValue = getTokenValue(p, value)
		if tokenValue == nil then
			Logger:warning(`Token override skipped: unknown source token path "{value}"`)
			return nil
		end
		return tokenValue
	end
	return value
end

local function resolveTokenOverride(p, text: string, value)
	local tokenOverrideSource = resolveTokenOverrideSource(p, value) -- inferred equivalent call
	if tokenOverrideSource == nil then
		return nil
	end
	local tokenValue = getTokenValue(p, text)
	if tokenValue == nil then
		Logger:warning(`Token override skipped: unknown target token path "{text}"`)
		return nil
	end
	if not tokenOverrideValuesCompatible(tokenValue, tokenOverrideSource) then
		Logger:warning(`Token override skipped: type or shape mismatch for "{text}"`)
		return nil
	end
	return tokenOverrideSource
end

return {
	isColorStyle = isColorStyle,
	formatColorPreviewHTML = formatColorPreviewHTML,
	formatTokenValue = formatTokenValue,
	formatTokenValueHTML = formatTokenValueHTML,
	collectTokens = collectTokens,
	collectTokensWithSubcategories = collectTokensWithSubcategories,
	hasSubcategories = hasSubcategories,
	sortTokens = sortTokens,
	orderedTokenCategories = orderedTokenCategories,
	getTokenValue = getTokenValue,
	setTokenValue = setTokenValue,
	resolveTokenOverride = resolveTokenOverride,
	_resolveTokenOverrideSource = resolveTokenOverrideSource,
}