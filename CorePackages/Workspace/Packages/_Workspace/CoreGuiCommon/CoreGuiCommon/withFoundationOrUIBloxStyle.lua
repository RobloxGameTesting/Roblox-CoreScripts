local parent = script.Parent
local parent2 = parent.Parent

local Roact = require(parent2.Roact)
local Foundation = require(parent2.Foundation)
local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences
local UIBlox = require(parent2.UIBlox)
local withStyle = UIBlox.Style.withStyle

local SharedFlags = require(parent2.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local function FoundationStyleAdapter(p)
	local tokens = useTokens()
	local preferences = usePreferences()
	local tokenMapper = p.tokenMapper(tokens, preferences)
	return p.renderContent(tokenMapper)
end

local function withFoundationOrUIBloxStyle(tokenMapper, renderContent)
	if FFlagCoreUiMigrateUIBloxToFoundation then
		return Roact.createElement(FoundationStyleAdapter, {
			tokenMapper = tokenMapper,
			renderContent = renderContent,
		})
	end
	return withStyle(function(p)
		return renderContent(p)
	end)
end

return withFoundationOrUIBloxStyle