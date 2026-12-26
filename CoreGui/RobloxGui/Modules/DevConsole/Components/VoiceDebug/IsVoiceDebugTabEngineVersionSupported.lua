local RunService = game:GetService("RunService")

local defineFastInt = game:DefineFastInt("VoiceDebugTabMinEngineVersion", 0)

local function isEngineVersionAtLeast(robloxVersion: string, defineFastInt: number): boolean -- 1 equivalent call inferred from this helper
	if defineFastInt <= 0 then
		return true
	end
	local number = tonumber(string.match(robloxVersion, "%.(%d+)%."))
	return number ~= nil and number >= defineFastInt
end

return {
	isEngineVersionAtLeast = isEngineVersionAtLeast,
	get = function()
		return isEngineVersionAtLeast(RunService:GetRobloxVersion(), defineFastInt) -- inferred equivalent call
	end,
}