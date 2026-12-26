local dependencies = require(script.dependencies)
local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local GetTokenGenerators = dependencies.GetTokenGenerators
local GetFoundationTokens = dependencies.GetFoundationTokens

local UIBloxConfig = require(parent3.UIBloxConfig)
local Types = require(script.Types)
local Constants = require(script.Parent.Constants)

local dict = {}

local function getPlatformScale(p, value: number?) -- 2 equivalent calls inferred from this helper
	if UIBloxConfig.disableTokenScaling then
		return 1
	end

	if value == nil then value = 1 end
	value = math.clamp(value, 0, math.huge)

	local v = 1

	if p == Constants.DeviceType.Console then
		v = 1.5
	end

	return v * value
end

local Tokens = {}

function Tokens.getTokens(p, p2, value: number?)
	local tokenGenerators = GetTokenGenerators(p2) or GetTokenGenerators(Constants.DefaultThemeName)
	local platformScale = getPlatformScale(p, value) -- inferred equivalent call

	return {
		Global = tokenGenerators.Global(platformScale),
		Semantic = tokenGenerators.Semantic(platformScale),
		Component = tokenGenerators.Component(platformScale),
	}
end
Tokens.Types = Types
function Tokens.getFoundationTokens(p, p2, value: number?)
	local platformScale = getPlatformScale(p, value) -- inferred equivalent call
	if UIBloxConfig.shareDerivedStyleTokens then
		local text = `{p2}|{platformScale}`
		local v = dict[text]
		if v == nil then
			local foundationTokens = GetFoundationTokens(p2) or GetFoundationTokens(Constants.DefaultThemeName)
			v = foundationTokens(platformScale)
			dict[text] = v
		end
		return v
	end

	local foundationTokens = GetFoundationTokens(p2) or GetFoundationTokens(Constants.DefaultThemeName)

	return foundationTokens(platformScale)
end
function Tokens.getFoundationTokensDefaultScale(p)
	local foundationTokens = GetFoundationTokens(p) or GetFoundationTokens(Constants.DefaultThemeName)
	return foundationTokens(1)
end
Tokens.Mappers = require(script.mappers)
return Tokens