local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local IconSize = require(Foundation.Enums.IconSize)

local Flags = require(Foundation.Utility.Flags)
local devAssert = require(Foundation.Utility.devAssert)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function isNumber(value): boolean -- 2 equivalent calls inferred from this helper
	return typeof(value) == "number" or typeof(value) == "table" and typeof(value:getValue()) == "number"
end

local function useIconSize(key, flag: boolean, flag2: boolean?)
	local tokens = useTokens()
	local v

	if flag then
		v = {
			[IconSize.XSmall] = if flag2 then tokens.Size.Size_400 else tokens.Size.Size_300,
			[IconSize.Small] = if flag2 then tokens.Size.Size_500 else tokens.Size.Size_400,
			[IconSize.Medium] = if flag2 then tokens.Size.Size_600 else tokens.Size.Size_500,
			[IconSize.Large] = if flag2 then tokens.Size.Size_700 else tokens.Size.Size_600,
			[IconSize.XLarge] = if flag2 then tokens.Size.Size_800 else tokens.Size.Size_700,
			[IconSize.XXLarge] = if flag2 then tokens.Size.Size_900 else tokens.Size.Size_800,
		}
	else
		v = {
			[IconSize.XSmall] = tokens.Size.Size_200,
			[IconSize.Small] = tokens.Size.Size_400,
			[IconSize.Medium] = tokens.Size.Size_900,
			[IconSize.Large] = tokens.Size.Size_1200,
			[IconSize.XLarge] = tokens.Size.Size_2400,
			[IconSize.XXLarge] = 24 * tokens.Size.Size_200,
		}
	end
	local v2
	if flag and isNumber(key) then -- inferred equivalent call
		v2 = key
	elseif not isNumber(key) then -- inferred equivalent call
		v2 = v[key]
	end

	if v2 == nil then
		if Flags.FoundationDevOnlyPropAsserts then
			devAssert(false, "Invalid icon size: " .. tostring(key))
			v2 = v[IconSize.Medium]
		else
			error("Invalid icon size: " .. tostring(key))
		end
	end

	if typeof(v2) == "table" then
		return (v2:map(function(value)
			return UDim2.fromOffset(value, value)
		end))
	end
	return UDim2.fromOffset(v2, v2)
end

return useIconSize