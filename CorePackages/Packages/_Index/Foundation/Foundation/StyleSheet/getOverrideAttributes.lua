local Foundation = script:FindFirstAncestor("Foundation")
local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local ThemeName = require(Foundation.Enums.ThemeName)
local TokenProcessingUtilities = require(Foundation.Providers.Style.Tokens.TokenProcessingUtilities)
local Tokens = require(Foundation.Providers.Style.Tokens)

local function tokenPathToAttributeBase(text: string): (string, number) -- 1 equivalent call inferred from this helper
	return text:gsub("%.", ""):gsub("_", "")
end

local function emitLeafAttributes(overrideAttributes, key: string, tokenOverride)
	if type(tokenOverride) == "table" then
		for k, item in tokenOverride do
			emitLeafAttributes(overrideAttributes, key .. tostring(k), item)
		end
	else
		overrideAttributes[key] = tokenOverride
	end
end

local function getOverrideAttributes(p, p2, p3, items)
	local overrideAttributes = {}

	if not items or not next(items) then
		return overrideAttributes
	end

	local tokens = Tokens.getTokens(p2, p3, 1, nil, p)

	for k, item in items do
		local tokenOverride = TokenProcessingUtilities.resolveTokenOverride(tokens, k, item)
		if tokenOverride ~= nil then
			emitLeafAttributes(overrideAttributes, tokenPathToAttributeBase(k), tokenOverride) -- inferred equivalent call
		end
	end

	return overrideAttributes
end

return getOverrideAttributes