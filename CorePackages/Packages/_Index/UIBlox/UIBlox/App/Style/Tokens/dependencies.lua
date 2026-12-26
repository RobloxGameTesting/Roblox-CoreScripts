local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local Foundation = require(parent5.Foundation)
local RbxDesignFoundationsV1 = require(parent5.RbxDesignFoundationsV1)
local Constants = require(parent2.Constants)

local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device

local function createFoundationTokens(p) -- 2 equivalent calls inferred from this helper
	return function(p2: number)
		return Foundation.Utility.getTokens(p, Device.Desktop, p2)
	end
end

local Dependencies = {}

function Dependencies.GetTokenGenerators(text)
	local text2 = text:lower()
	if text2 == Constants.ThemeName.Dark:lower() then
		return RbxDesignFoundationsV1.tokens.Common.Builder.Dark
	elseif text2 == Constants.ThemeName.Light:lower() then
		return RbxDesignFoundationsV1.tokens.Common.Builder.Light
	end
	return nil
end

function Dependencies.GetFoundationTokens(text)
	local text2 = text:lower()

	if text2 == Constants.ThemeName.Dark:lower() then
		return createFoundationTokens(ColorMode.Dark) -- inferred equivalent call
	elseif text2 == Constants.ThemeName.Light:lower() then
		return createFoundationTokens(ColorMode.Light) -- inferred equivalent call
	end
	return nil
end

return Dependencies