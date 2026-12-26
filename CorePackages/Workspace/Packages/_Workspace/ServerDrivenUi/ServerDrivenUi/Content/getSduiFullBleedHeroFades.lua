local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local FFlagLuaAppSduiFullBleedHeroThemeBackground = require(parent.SharedFlags).FFlagLuaAppSduiFullBleedHeroThemeBackground
local v = if FFlagLuaAppSduiFullBleedHeroThemeBackground then 1 else nil

local function fadeOpacity(value: number, exponent: number): number -- 3 equivalent calls inferred from this helper
	return math.clamp(value, 0, 1) ^ exponent
end

local function buildTransparencySequence(callback): NumberSequence
	local numberSequenceKeypoints = {}
	for i = 0, 19 do
		local time = i / 19
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(time, 1 - callback(time)))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local function resolveExponent(p: number?, p2: number): number? -- 3 equivalent calls inferred from this helper
	if p == nil or p ~= p or p <= 0 or p == math.huge then
		return p2
	end
	return p
end

local function getSduiFullBleedHeroFades(p: number?, p2: number?, p3: number?)
	local exponent = resolveExponent(p, 2.5) -- inferred equivalent call
	local exponent2 = resolveExponent(p2, 1.5) -- inferred equivalent call
	local exponent3 = if FFlagLuaAppSduiFullBleedHeroThemeBackground then resolveExponent(p3, v) else nil -- inferred equivalent call
	return {
		bottomFadeTransparency = buildTransparencySequence(function(value: number)
			return fadeOpacity(value, exponent) -- inferred equivalent call
		end),

		cornerScrimTransparency = buildTransparencySequence(function(x: number)
			return fadeOpacity(1 - x, exponent2) -- inferred equivalent call
		end),
		themeFadeTransparency = if FFlagLuaAppSduiFullBleedHeroThemeBackground and exponent3
			then buildTransparencySequence(function(x: number)
				return fadeOpacity(1 - x, exponent3) -- inferred equivalent call
			end)
			else nil,
	}
end

return getSduiFullBleedHeroFades